// On-device storage (FP-55, NFP-06). Every server table is kept as rows of
// JSON in one SQLite table, so an entry survives a forced close of the app
// and the same code stores and syncs every kind of data.
import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

typedef Rec = Map<String, dynamic>;

class StoredRow {
  const StoredRow(this.table, this.key, this.data, {this.dirty = false});
  final String table;
  final String key;
  final Rec data;

  /// Changed on this device and not yet sent to the server.
  final bool dirty;
}

abstract class LocalStore {
  Future<List<StoredRow>> loadAll();
  Future<void> putAll(List<StoredRow> rows);
  Future<void> remove(String table, Iterable<String> keys);
  Future<String?> readMeta(String name);
  Future<void> writeMeta(String name, String? value);
  Future<void> destroy();
  Future<void> close();
}

class SqliteStore implements LocalStore {
  SqliteStore._(this._db);
  final Database _db;

  /// Each user has a separate file, so accounts on one phone never mix.
  static Future<SqliteStore> open(String userId, {DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final file = path ?? p.join(await f.getDatabasesPath(), 'mytrainer_$userId.db');
    final db = await f.openDatabase(
      file,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('create table records (tbl text not null, key text not null, '
              'data text not null, dirty integer not null default 0, primary key (tbl, key))');
          await db.execute('create table meta (name text primary key, value text not null)');
        },
      ),
    );
    return SqliteStore._(db);
  }

  @override
  Future<List<StoredRow>> loadAll() async => [
        for (final r in await _db.query('records'))
          StoredRow(r['tbl'] as String, r['key'] as String,
              jsonDecode(r['data'] as String) as Rec,
              dirty: r['dirty'] == 1),
      ];

  @override
  Future<void> putAll(List<StoredRow> rows) async {
    if (rows.isEmpty) return;
    final batch = _db.batch();
    for (final r in rows) {
      batch.insert(
        'records',
        {'tbl': r.table, 'key': r.key, 'data': jsonEncode(r.data), 'dirty': r.dirty ? 1 : 0},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> remove(String table, Iterable<String> keys) async {
    final batch = _db.batch();
    for (final k in keys) {
      batch.delete('records', where: 'tbl = ? and key = ?', whereArgs: [table, k]);
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<String?> readMeta(String name) async {
    final rows = await _db.query('meta', where: 'name = ?', whereArgs: [name]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  @override
  Future<void> writeMeta(String name, String? value) async {
    if (value == null) {
      await _db.delete('meta', where: 'name = ?', whereArgs: [name]);
    } else {
      await _db.insert('meta', {'name': name, 'value': value},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  @override
  Future<void> destroy() async {
    await _db.delete('records');
    await _db.delete('meta');
  }

  @override
  Future<void> close() => _db.close();
}

/// Keeps everything in memory; used by tests.
class MemoryStore implements LocalStore {
  final Map<(String, String), StoredRow> rows = {};
  final Map<String, String> meta = {};

  @override
  Future<List<StoredRow>> loadAll() async => rows.values.toList();
  @override
  Future<void> putAll(List<StoredRow> list) async {
    for (final r in list) {
      rows[(r.table, r.key)] = r;
    }
  }

  @override
  Future<void> remove(String table, Iterable<String> keys) async {
    for (final k in keys) {
      rows.remove((table, k));
    }
  }

  @override
  Future<String?> readMeta(String name) async => meta[name];
  @override
  Future<void> writeMeta(String name, String? value) async =>
      value == null ? meta.remove(name) : meta[name] = value;
  @override
  Future<void> destroy() async {
    rows.clear();
    meta.clear();
  }

  @override
  Future<void> close() async {}
}
