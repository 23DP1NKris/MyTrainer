// The signed-in user's data. Screens read it from memory, every change is
// written to the device first and then sent to the server (FP-55 – FP-57).
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'backend.dart';
import 'local_store.dart';
import 'tables.dart';

enum SyncState { idle, syncing, offline }

class AppData extends ChangeNotifier {
  AppData({required this.userId, required this.store, this.backend, DateTime Function()? clock})
      : now = clock ?? DateTime.now;

  final String userId;
  final LocalStore store;
  final Backend? backend;
  final DateTime Function() now;

  static const _uuid = Uuid();
  final Map<String, Map<String, Rec>> _tables = {};
  final Map<String, Set<String>> _dirty = {};
  final Map<String, String> _meta = {};

  SyncState syncState = SyncState.idle;
  Timer? _retry;
  bool _again = false;
  bool _disposed = false;

  /// Called after each successful sync, e.g. to refresh the account status.
  Future<void> Function()? onSynced;

  String newId() => _uuid.v4();

  Future<void> open() async {
    for (final r in await store.loadAll()) {
      (_tables[r.table] ??= {})[r.key] = r.data;
      if (r.dirty) (_dirty[r.table] ??= {}).add(r.key);
    }
    _meta.addAll(await store.loadMeta());
    _changed();
  }

  // ---------------------------------------------------------------- reading

  /// Rows of [table] that are not deleted.
  Iterable<Rec> rows(String table) =>
      (_tables[table] ?? const {}).values.where((r) => r['deleted_at'] == null);

  Rec? row(String table, String? key) {
    final r = _tables[table]?[key];
    return r == null || r['deleted_at'] != null ? null : r;
  }

  Rec? rowIncludingDeleted(String table, String key) => _tables[table]?[key];

  bool get hasUnsent => _dirty.values.any((s) => s.isNotEmpty);

  // ---------------------------------------------------------------- writing

  /// Saves rows of the user's own tables and schedules a sync.
  Future<void> put(String table, List<Rec> rows) async {
    final stamp = now().toUtc().toIso8601String();
    final stored = <StoredRow>[];
    for (final row in rows) {
      final key = keyOf(table, row);
      final full = {
        'created_at': stamp,
        'deleted_at': null,
        ...?_tables[table]?[key],
        ...row,
        'user_id': userId,
        'updated_at': stamp,
      };
      if (!row.containsKey('deleted_at')) full['deleted_at'] = null;
      (_tables[table] ??= {})[key] = full;
      (_dirty[table] ??= {}).add(key);
      stored.add(StoredRow(table, key, full, dirty: true));
    }
    await store.putAll(stored);
    _changed();
    unawaited(sync());
  }

  /// Marks the row as deleted, so the deletion reaches the server too.
  Future<void> delete(String table, String key) async {
    final r = _tables[table]?[key];
    if (r == null) return;
    await put(table, [
      {...r, 'deleted_at': now().toUtc().toIso8601String()}
    ]);
  }

  /// Keeps server rows (catalogue, used products) on the device.
  Future<void> cache(String table, List<Rec> rows) async {
    final stored = [for (final r in rows) StoredRow(table, keyOf(table, r), r)];
    for (final s in stored) {
      (_tables[table] ??= {})[s.key] = s.data;
    }
    await store.putAll(stored);
    _changed();
  }

  // ------------------------------------------------------- unfinished workout

  Map<String, dynamic>? get activeWorkout =>
      _meta['active_workout'] == null ? null : jsonDecode(_meta['active_workout']!) as Rec;

  Future<void> setActiveWorkout(Rec? value) async {
    await setSetting('active_workout', value == null ? null : jsonEncode(value));
  }

  /// Small values that stay on this phone.
  String? setting(String name) => _meta[name];

  Future<void> setSetting(String name, String? value) async {
    value == null ? _meta.remove(name) : _meta[name] = value;
    _changed();
    await store.writeMeta(name, value);
  }

  // ------------------------------------------------------------------- sync

  Future<void> sync() async {
    final server = backend;
    if (server == null || _disposed) return;
    if (syncState == SyncState.syncing) {
      _again = true;
      return;
    }
    _setSync(SyncState.syncing);
    _retry?.cancel();
    var ok = false;
    try {
      await _push(server);
      await _pull(server);
      ok = true;
      await onSynced?.call();
    } catch (e) {
      debugPrint('Sync failed: $e');
    }
    if (_disposed) return;
    _setSync(ok ? SyncState.idle : SyncState.offline);
    if (_again) {
      _again = false;
      unawaited(sync());
      return;
    }
    // Unsent data is retried often (NFP-07); otherwise look for changes made
    // on other devices and for a blocked account (FP-61) every four minutes.
    _retry = Timer(ok ? const Duration(minutes: 4) : const Duration(seconds: 20), sync);
  }

  Future<void> _push(Backend server) async {
    for (final table in T.synced) {
      final keys = [...?_dirty[table]];
      if (keys.isEmpty) continue;
      final sent = {for (final k in keys) k: _tables[table]![k]!};
      Rec clean(Rec r) => {...r}..remove('server_updated_at');
      final accepted = <String>[];
      for (var i = 0; i < keys.length; i += 200) {
        final part = keys.sublist(i, (i + 200).clamp(0, keys.length));
        try {
          await server.upsert(table, [for (final k in part) clean(sent[k]!)]);
          accepted.addAll(part);
        } catch (e) {
          if (!isRejection(e)) rethrow;
          // One bad row must not hold back the others.
          for (final k in part) {
            try {
              await server.upsert(table, [clean(sent[k]!)]);
              accepted.add(k);
            } catch (e) {
              if (!isRejection(e)) rethrow;
              debugPrint('$table/$k rejected: $e');
            }
          }
        }
      }
      final clear = <StoredRow>[];
      for (final k in accepted) {
        // Edited again while it was being sent: stays unsent.
        if (!identical(_tables[table]![k], sent[k])) continue;
        _dirty[table]!.remove(k);
        clear.add(StoredRow(table, k, sent[k]!));
      }
      await store.putAll(clear);
    }
  }

  Future<void> _pull(Backend server) async {
    final marks = _meta['pulled'] == null
        ? <String, dynamic>{}
        : jsonDecode(_meta['pulled']!) as Map<String, dynamic>;
    for (final table in T.synced) {
      final rows = await server.changedSince(table, marks[table] as String?);
      final stored = <StoredRow>[];
      for (final r in rows) {
        marks[table] = r['server_updated_at'];
        final key = keyOf(table, r);
        final local = _tables[table]?[key];
        final unsent = _dirty[table]?.contains(key) ?? false;
        // FP-57: the later edit wins.
        if (unsent && local != null && _time(local).isAfter(_time(r))) continue;
        _dirty[table]?.remove(key);
        (_tables[table] ??= {})[key] = r;
        stored.add(StoredRow(table, key, r));
      }
      await store.putAll(stored);
    }
    for (final table in T.catalog) {
      final rows = await server.catalog(table);
      final keys = {for (final r in rows) keyOf(table, r)};
      final gone = [...?_tables[table]?.keys.where((k) => !keys.contains(k))];
      for (final k in gone) {
        _tables[table]!.remove(k);
      }
      await store.remove(table, gone);
      final stored = [for (final r in rows) StoredRow(table, keyOf(table, r), r)];
      for (final s in stored) {
        (_tables[table] ??= {})[s.key] = s.data;
      }
      await store.putAll(stored);
    }
    _meta['pulled'] = jsonEncode(marks);
    await store.writeMeta('pulled', _meta['pulled']);
    _changed();
  }

  static DateTime _time(Rec r) => DateTime.parse(r['updated_at'] as String);

  void _setSync(SyncState s) {
    syncState = s;
    _changed();
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    store.close();
    super.dispose();
  }
}
