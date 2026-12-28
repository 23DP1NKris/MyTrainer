import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../profile/profile_controller.dart';

/// Gives every screen the user's data and rebuilds it when the data changes.
/// It sits above the navigator, so pages and sheets opened on top see it too;
/// it is empty while nobody is signed in.
class AppScope extends InheritedNotifier<AppData> {
  const AppScope({super.key, required AppData? data, required this.profile, required super.child})
      : super(notifier: data);
  final ProfileController? profile;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      super.updateShouldNotify(oldWidget) || oldWidget.profile != profile;
}

/// The signed-in user's objects, set by the auth gate.
class Session extends ChangeNotifier {
  AppData? data;
  ProfileController? profile;

  void set(AppData? data, ProfileController? profile) {
    this.data = data;
    this.profile = profile;
    notifyListeners();
  }
}

final session = Session();

extension AppScopeContext on BuildContext {
  /// The user's data; the calling widget rebuilds when it changes.
  AppData get data => AppScope.of(this).notifier!;

  /// The user's data for use in callbacks.
  AppData get dataNow => getInheritedWidgetOfExactType<AppScope>()!.notifier!;
  ProfileController get profileNow => getInheritedWidgetOfExactType<AppScope>()!.profile!;
}
