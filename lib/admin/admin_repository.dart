// Server calls of an administrator (FP-59 – FP-65). The server checks the role
// on every request.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local_store.dart';
import '../profile/profile.dart';

class UserSummary {
  UserSummary(Rec r)
      : id = r['id'] as String,
        username = r['username'] as String?,
        email = r['email'] as String,
        role = UserRole.values.byName(r['role'] as String),
        blocked = r['status'] == 'blocked',
        createdAt = DateTime.parse(r['created_at'] as String).toLocal();
  final String id;
  final String? username;
  final String email;
  final UserRole role;
  final bool blocked;
  final DateTime createdAt;
}

class AdminRepository {
  AdminRepository([this._client]);
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;
  static const _limit = Duration(seconds: 15);
  static const _denied = PostgrestException(message: '', code: '42501');

  String? get myId => _db.auth.currentUser?.id;

  Future<List<UserSummary>> users(String search) async {
    final s = search.trim();
    final rows = await _db
        .rpc('admin_list_users', params: {'p_search': s.isEmpty ? null : s}).timeout(_limit);
    return [for (final r in rows as List) UserSummary(r as Rec)];
  }

  Future<Profile> profile(String id) async =>
      Profile.fromRow(await _db.from('profiles').select().eq('id', id).single().timeout(_limit));

  Future<void> updateProfile(String id, Rec fields) async {
    final r =
        await _db.from('profiles').update(fields).eq('id', id).select('id').timeout(_limit);
    if (r.isEmpty) throw _denied;
  }

  Future<void> deleteUser(String id) =>
      _db.rpc('admin_delete_user', params: {'p_user_id': id}).timeout(_limit);

  /// Writes the program first and its exercises after it; rows left over from
  /// a longer earlier list are removed last, so the program is never empty.
  Future<void> saveProgram(Rec program, List<Rec> exercises) async {
    final id = program['id'] as String;
    await _db.from('workout_programs').upsert(program).timeout(_limit);
    await _db.from('program_exercises').upsert([
      for (final (i, e) in exercises.indexed) {...e, 'program_id': id, 'position': i + 1}
    ]).timeout(_limit);
    await _db
        .from('program_exercises')
        .delete()
        .eq('program_id', id)
        .gt('position', exercises.length)
        .timeout(_limit);
  }

  Future<void> saveExercise(Rec exercise) =>
      _db.from('exercises').upsert(exercise).timeout(_limit);

  Future<void> delete(String table, String id) async {
    final r = await _db.from(table).delete().eq('id', id).select('id').timeout(_limit);
    if (r.isEmpty) throw _denied;
  }

  Future<int> aiLimit() async {
    final r = await _db
        .from('system_settings')
        .select('value')
        .eq('name', 'ai_daily_limit')
        .single()
        .timeout(_limit);
    return int.parse(r['value'] as String);
  }

  Future<void> setAiLimit(int limit) async {
    final r = await _db
        .from('system_settings')
        .update({'value': '$limit', 'updated_at': DateTime.now().toUtc().toIso8601String()})
        .eq('name', 'ai_daily_limit')
        .select('name')
        .timeout(_limit);
    if (r.isEmpty) throw _denied;
  }
}
