import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app language. Follows an English or Russian phone, otherwise
/// Latvian; the choice made in the app is remembered on the device.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController() : super(const Locale('lv'));

  static const _key = 'language';

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    value = Locale(prefs.getString(_key) ?? (device == 'en' || device == 'ru' ? device : 'lv'));
  }

  Future<void> set(Locale locale) async {
    value = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}

final appLocale = LocaleController();
