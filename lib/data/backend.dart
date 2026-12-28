// The server side of synchronisation. An interface, so the sync rules can be
// tested without Supabase.
import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_store.dart';
import 'tables.dart';

abstract class Backend {
  Future<void> upsert(String table, List<Rec> rows);

  /// The user's rows that reached the server after [since], oldest first.
  Future<List<Rec>> changedSince(String table, String? since);
  Future<List<Rec>> catalog(String table);
}

class SupabaseBackend implements Backend {
  SupabaseBackend([SupabaseClient? client]) : _client = client;
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;

  static const _page = 1000;

  @override
  Future<void> upsert(String table, List<Rec> rows) => _db
      .from(table)
      .upsert(rows, onConflict: conflictColumns(table), defaultToNull: false)
      .timeout(const Duration(seconds: 20));

  @override
  Future<List<Rec>> changedSince(String table, String? since) async {
    final all = <Rec>[];
    while (true) {
      var q = _db.from(table).select();
      if (since != null) q = q.gte('server_updated_at', since);
      final rows = await q
          .order('server_updated_at')
          .order(table == T.recommendations ? 'exercise_id' : 'id')
          .range(all.length, all.length + _page - 1)
          .timeout(const Duration(seconds: 20));
      all.addAll(rows);
      if (rows.length < _page) return all;
    }
  }

  @override
  Future<List<Rec>> catalog(String table) =>
      _db.from(table).select().timeout(const Duration(seconds: 20));
}

/// The server answered and refused the data (broken constraint, no rights),
/// as opposed to no connection. Sending the same row again won't help.
bool isRejection(Object e) =>
    e is PostgrestException && RegExp(r'^(22|23|42|P0)').hasMatch(e.code ?? '');
