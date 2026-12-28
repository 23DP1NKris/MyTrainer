import 'package:flutter/widgets.dart';

/// The app's root navigator, so the auth gate can close open screens when
/// the signed-in user changes (sign-out, account deletion, sign-up).
final appNavigatorKey = GlobalKey<NavigatorState>();
