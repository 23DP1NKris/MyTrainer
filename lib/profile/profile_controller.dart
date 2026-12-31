import 'package:flutter/foundation.dart';

import '../data/app_data.dart';
import '../data/tables.dart';
import '../nutrition/nutrition.dart';
import 'profile.dart';
import 'profile_repository.dart';

/// Holds the signed-in user's profile so every screen shows the same data.
class ProfileController extends ChangeNotifier {
  ProfileController(this.repository);

  final ProfileRepository repository;

  ProfileData? data;
  Object? error;
  bool loading = false;
  AppData? _app;
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await repository.load();
    } catch (e) {
      // Without internet the app opens with the profile saved on the phone.
      data ??= await repository.loadSaved();
      if (data == null) error = e;
    } finally {
      loading = false;
      if (!_disposed) {
        _takeFromApp();
        notifyListeners();
      }
    }
  }

  /// Quietly re-reads the profile, e.g. to notice a blocked account (FP-61).
  Future<void> refresh() async {
    final fresh = await repository.load();
    if (_disposed) return;
    data = fresh;
    _takeFromApp();
    notifyListeners();
  }

  /// Weight and goals can also change elsewhere in the app.
  void follow(AppData app) {
    _app = app..addListener(_onAppChange);
    _onAppChange();
  }

  void _onAppChange() {
    if (_takeFromApp()) notifyListeners();
  }

  bool _takeFromApp() {
    final app = _app;
    final d = data;
    if (app == null || d == null) return false;
    final goals = app.goalsOn(app.today) ?? d.goals;
    final weights = app.rows(T.weight).toList()
      ..sort((a, b) => (a['measured_on'] as String).compareTo(b['measured_on'] as String));
    final weight = weights.isEmpty ? d.weightKg : (weights.last['weight_kg'] as num).toDouble();
    if (goals == d.goals && weight == d.weightKg) return false;
    data = ProfileData(
        profile: d.profile,
        email: d.email,
        weightKg: weight,
        goals: goals,
        premiumSince: d.premiumSince,
        premiumUntil: d.premiumUntil);
    return true;
  }

  /// Returns true when the nutrition goals were recalculated.
  Future<bool> save(Profile profile, double weightKg) async {
    final updated = await repository.save(
      before: data!,
      profile: profile,
      weightKg: weightKg,
    );
    data = await repository.load();
    notifyListeners();
    await _app?.sync();
    return updated;
  }

  Future<void> setDemoPremium(bool on) async {
    await repository.setDemoPremium(on);
    await refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    _app?.removeListener(_onAppChange);
    super.dispose();
  }
}
