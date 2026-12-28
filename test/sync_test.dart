import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/backend.dart';
import 'package:mytrainer/data/local_store.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Behaves like the tables with the sync_stamp() trigger.
class FakeServer implements Backend {
  final Map<String, Map<String, Rec>> tables = {};
  bool online = true;
  int _clock = 0;
  final Set<String> refuse = {};

  String _stamp() => DateTime.utc(2027).add(Duration(seconds: _clock++)).toIso8601String();

  @override
  Future<void> upsert(String table, List<Rec> rows) async {
    if (!online) throw const SocketException('offline');
    if (rows.any((r) => refuse.contains(r['id']))) {
      throw const PostgrestException(message: 'check', code: '23514');
    }
    for (final r in rows) {
      final t = tables[table] ??= {};
      final old = t[keyOf(table, r)];
      if (old != null && (r['updated_at'] as String).compareTo(old['updated_at'] as String) < 0) {
        continue;
      }
      t[keyOf(table, r)] = {...r, 'server_updated_at': _stamp()};
    }
  }

  @override
  Future<List<Rec>> changedSince(String table, String? since) async {
    if (!online) throw const SocketException('offline');
    return [...?tables[table]?.values]
        .where((r) => since == null || (r['server_updated_at'] as String).compareTo(since) >= 0)
        .toList()
      ..sort((a, b) =>
          (a['server_updated_at'] as String).compareTo(b['server_updated_at'] as String));
  }

  @override
  Future<List<Rec>> catalog(String table) async => [...?tables[table]?.values];
}

void main() {
  late FakeServer server;
  var now = DateTime.utc(2026, 12, 17, 12);
  setUp(() => server = FakeServer());

  Future<AppData> device([LocalStore? store]) async {
    final d = AppData(
        userId: 'u1', store: store ?? MemoryStore(), backend: server, clock: () => now);
    await d.open();
    addTearDown(d.dispose);
    return d;
  }

  Rec water(String id, int ml) =>
      {'id': id, 'amount_ml': ml, 'consumed_at': now.toIso8601String()};

  test('offline entries are kept and sent when the connection returns (FP-56)', () async {
    final a = await device();
    server.online = false;
    await a.put(T.water, [water('w1', 250)]);
    await pumpEventQueue();
    expect(a.syncState, SyncState.offline);
    expect(a.hasUnsent, isTrue);
    server.online = true;
    await a.sync();
    expect(a.hasUnsent, isFalse);
    expect(server.tables[T.water]!['w1']!['amount_ml'], 250);
  });

  test('the later edit wins on both devices (FP-57)', () async {
    final a = await device();
    final b = await device();
    await a.put(T.water, [water('w1', 250)]);
    await pumpEventQueue();
    await b.sync();
    server.online = false;
    now = now.add(const Duration(minutes: 1));
    await a.put(T.water, [water('w1', 300)]);
    now = now.add(const Duration(minutes: 1));
    await b.put(T.water, [water('w1', 500)]);
    await pumpEventQueue();
    server.online = true;
    await b.sync();
    await a.sync();
    expect(a.row(T.water, 'w1')!['amount_ml'], 500);
    expect(server.tables[T.water]!['w1']!['amount_ml'], 500);
  });

  test('a deletion reaches the other device', () async {
    final a = await device();
    final b = await device();
    await a.put(T.water, [water('w1', 250)]);
    await pumpEventQueue();
    await b.sync();
    expect(b.rows(T.water), hasLength(1));
    now = now.add(const Duration(minutes: 1));
    await a.delete(T.water, 'w1');
    await pumpEventQueue();
    await b.sync();
    expect(b.rows(T.water), isEmpty);
  });

  test('one refused row does not hold back the others', () async {
    final a = await device();
    server.refuse.add('bad');
    await a.put(T.water, [water('bad', 1), water('ok', 250)]);
    await pumpEventQueue();
    expect(server.tables[T.water]!.keys, ['ok']);
  });

  test('weight has one value a day (FP-46)', () async {
    final a = await device();
    await a.put(T.weight, [
      {'id': 'x', 'measured_on': '2026-12-17', 'weight_kg': 82.4}
    ]);
    await a.put(T.weight, [
      {'id': 'y', 'measured_on': '2026-12-17', 'weight_kg': 82.0}
    ]);
    expect(a.rows(T.weight).single['weight_kg'], 82.0);
  });

  test('50 entries survive closing the app (NFP-06)', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('mytrainer');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/t.db';
    server.online = false;
    final a = await device(await SqliteStore.open('u1', factory: databaseFactoryFfi, path: path));
    for (var i = 0; i < 50; i++) {
      await a.put(T.water, [water('w$i', 250)]);
    }
    await a.setActiveWorkout({'note': 'x'});
    await a.store.close();
    final b = await device(await SqliteStore.open('u1', factory: databaseFactoryFfi, path: path));
    expect(b.rows(T.water), hasLength(50));
    expect(b.hasUnsent, isTrue);
    expect(b.activeWorkout!['note'], 'x');
    await b.store.close();
  }, timeout: const Timeout(Duration(minutes: 1)));
}
