import 'package:flutter/foundation.dart';

import 'profile.dart';
import 'profile_repository.dart';

/// Holds the signed-in user's profile so every screen shows the same data.
class ProfileController extends ChangeNotifier {
  ProfileController(this.repository);

  final ProfileRepository repository;

  ProfileData? data;
  Object? error;
  bool loading = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await repository.load();
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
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
    return updated;
  }
}
