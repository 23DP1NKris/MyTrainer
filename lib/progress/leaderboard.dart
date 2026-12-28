// The discipline index and the leaderboard (IZ-05). The server works them out
// every night; the last table stays on the phone for offline use.
import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/app_data.dart';
import '../data/local_store.dart';

int? _int(Object? v) => (v as num?)?.toInt();

class LeaderRow {
  const LeaderRow(this.rank, this.username, this.value, this.change, this.isMe);

  /// Null for a user who isn't shown to others.
  final int? rank;
  final String username;
  final int value;
  final int? change;
  final bool isMe;
}

class Leaderboard {
  Leaderboard(this.json);

  /// rows, own (index components), date.
  final Rec json;

  List<LeaderRow> get rows => [
        for (final r in json['rows'] as List)
          LeaderRow(_int(r['rank']), r['username'] as String? ?? '', _int(r['value'])!,
              _int(r['change']), r['is_me'] == true)
      ];

  LeaderRow? get me => rows.where((r) => r.isMe).firstOrNull;
  Iterable<LeaderRow> get listed => rows.where((r) => r.rank != null && r.rank! <= 50);

  double _part(String k) => ((json['own'] as Map?)?[k] as num?)?.toDouble() ?? 0;
  double get nutrition => _part('nutrition_pct');
  double get training => _part('training_pct');
  double get water => _part('water_pct');

  DateTime get date => DateTime.parse(json['date'] as String);
}

class LeaderboardRepository {
  LeaderboardRepository([this._client]);
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;

  static Leaderboard? saved(AppData data, int days) {
    final s = data.setting('leaderboard_$days');
    return s == null ? null : Leaderboard(jsonDecode(s) as Rec);
  }

  Future<void> refresh(AppData data, int days) async {
    const limit = Duration(seconds: 15);
    final (rows, own) = await (
      _db.rpc('get_leaderboard', params: {'p_period_days': days}).timeout(limit),
      _db
          .from('discipline_index')
          .select('calculated_on,nutrition_pct,training_pct,water_pct')
          .eq('user_id', data.userId)
          .eq('period_days', days)
          .order('calculated_on', ascending: false)
          .limit(1)
          .maybeSingle()
          .timeout(limit),
    ).wait;
    await data.setSetting(
        'leaderboard_$days',
        jsonEncode({
          'rows': rows,
          'own': own,
          'date': own?['calculated_on'] ?? data.now().toIso8601String().substring(0, 10),
        }));
  }
}
