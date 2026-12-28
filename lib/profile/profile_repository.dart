// Supabase access for the signed-in user's account and profile
// (FP-01, FP-05, FP-10, FP-11, FP-13, FP-14, FP-15).
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'nutrition_calculator.dart';
import 'profile.dart';

class ProfileRepository {
  ProfileRepository([SupabaseClient? client]) : _client = client;

  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;

  GoTrueClient get auth => _db.auth;
  User? get currentUser => _db.auth.currentUser;

  // ------------------------------------------------------------------ auth

  Future<AuthResponse> signIn(String email, String password) =>
      _db.auth.signInWithPassword(email: email.trim(), password: password);

  /// FP-01. The database trigger creates the profile row with this username.
  Future<AuthResponse> signUp(String email, String password, String username) =>
      _db.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'username': username.trim()},
      );

  /// FP-03: username_available() also works before signing in.
  Future<bool> usernameAvailable(String username) async =>
      await _db.rpc('username_available', params: {'p_username': username.trim()})
          as bool;

  /// FP-10. Supabase answers the same way whether or not the address exists.
  Future<void> sendPasswordReset(String email) =>
      _db.auth.resetPasswordForEmail(email.trim());

  /// FP-11: checks the current password by signing in with it, then sets the
  /// new one. Throws [AuthException] with code invalid_credentials when the
  /// current password is wrong.
  Future<void> changePassword(String currentPassword, String newPassword) async {
    final email = currentUser!.email!;
    await _db.auth.signInWithPassword(email: email, password: currentPassword);
    await _db.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// FP-13.
  Future<void> signOut() => _db.auth.signOut();

  /// FP-14: delete_my_account() removes the user and, by cascade, all data.
  Future<void> deleteAccount() async {
    await _db.rpc('delete_my_account');
    await _db.auth.signOut(scope: SignOutScope.local);
  }

  // --------------------------------------------------------------- profile

  Future<ProfileData> load() async {
    final user = currentUser!;
    final results = await Future.wait([
      _db.from('profiles').select().eq('id', user.id).single(),
      _db
          .from('weight_measurements')
          .select('weight_kg')
          .isFilter('deleted_at', null)
          .order('measured_on', ascending: false)
          .limit(1)
          .maybeSingle(),
      _db
          .from('nutrition_goals')
          .select()
          .isFilter('deleted_at', null)
          .order('valid_from', ascending: false)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle(),
    ]);
    final profileRow = results[0]!;
    final weightRow = results[1];
    final goalsRow = results[2];
    final saved = {
      'profile': profileRow,
      'weight': weightRow,
      'goals': goalsRow,
      'email': user.email ?? '',
    };
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_${user.id}', jsonEncode(saved));
    return _fromSaved(saved);
  }

  /// The profile as last seen, for starting without internet (FP-55).
  Future<ProfileData?> loadSaved() async {
    final id = currentUser?.id;
    if (id == null) return null;
    final text = (await SharedPreferences.getInstance()).getString('profile_$id');
    return text == null ? null : _fromSaved(jsonDecode(text) as Map<String, dynamic>);
  }

  ProfileData _fromSaved(Map<String, dynamic> s) {
    final weightRow = s['weight'] as Map<String, dynamic>?;
    final goalsRow = s['goals'] as Map<String, dynamic>?;
    return ProfileData(
      profile: Profile.fromRow(s['profile'] as Map<String, dynamic>),
      email: s['email'] as String,
      weightKg: (weightRow?['weight_kg'] as num?)?.toDouble(),
      goals: goalsRow == null ? null : NutritionGoals.fromRow(goalsRow),
    );
  }

  Future<void> setRestSeconds(int seconds) =>
      _db.from('profiles').update({'rest_seconds': seconds}).eq('id', currentUser!.id);

  /// FP-50: joining or leaving the leaderboard takes effect at once.
  Future<void> setLeaderboardConsent(bool consent) => _db
      .from('profiles')
      .update({'leaderboard_consent': consent}).eq('id', currentUser!.id);

  /// Saves the profile form. Writes today's weight when it changed, and
  /// (FP-15) recalculates the nutrition goals when there are none yet or a
  /// value they depend on changed. Returns true when the goals were updated.
  Future<bool> save({
    required ProfileData before,
    required Profile profile,
    required double weightKg,
  }) async {
    final today = DateTime.now();
    final userId = profile.id;

    await _db.from('profiles').update(profile.toUpdateRow()).eq('id', userId);

    if (before.weightKg != weightKg) {
      await _db.from('weight_measurements').upsert({
        'user_id': userId,
        'measured_on': dbDate(today),
        'weight_kg': weightKg,
        'deleted_at': null,
      }, onConflict: 'user_id,measured_on');
    }

    final old = before.profile;
    final inputsChanged = before.goals == null ||
        before.weightKg != weightKg ||
        old.gender != profile.gender ||
        old.birthDate != profile.birthDate ||
        old.heightCm != profile.heightCm ||
        old.activityLevel != profile.activityLevel ||
        old.weightGoal != profile.weightGoal;
    if (!inputsChanged) return false;

    final calculated = calculateNutritionGoals(
      gender: profile.gender!,
      weightKg: weightKg,
      heightCm: profile.heightCm!,
      age: ageOn(profile.birthDate!, today),
      activity: profile.activityLevel!,
      goal: profile.weightGoal!,
    );
    // Keep the user's water goal; it does not depend on the profile.
    final goals = NutritionGoals(
      kcal: calculated.kcal,
      proteinG: calculated.proteinG,
      carbsG: calculated.carbsG,
      fatG: calculated.fatG,
      waterMl: before.goals?.waterMl ?? calculated.waterMl,
    );
    if (goals == before.goals) return false;

    // Earlier goals stay for the discipline index; one row per day.
    final todayRow = await _db
        .from('nutrition_goals')
        .select('id')
        .eq('valid_from', dbDate(today))
        .isFilter('deleted_at', null)
        .limit(1)
        .maybeSingle();
    if (todayRow != null) {
      await _db.from('nutrition_goals').update(goals.toRow()).eq('id', todayRow['id']);
    } else {
      await _db
          .from('nutrition_goals')
          .insert({...goals.toRow(), 'valid_from': dbDate(today)});
    }
    return true;
  }
}
