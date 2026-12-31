import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_gate.dart';
import 'auth/intro_page.dart';
import 'common/app_scope.dart';
import 'common/locale_controller.dart';
import 'common/navigation.dart';
import 'l10n/app_localizations.dart';
import 'supabase_config.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        const ['Sofia Sans'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  await appLocale.restore();
  await introSeen.restore();
  runApp(const MyApp());
}

SupabaseClient get supabase => Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'MyTrainer',
        navigatorKey: appNavigatorKey,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        builder: (context, child) => ListenableBuilder(
          listenable: session,
          builder: (context, _) =>
              AppScope(data: session.data, profile: session.profile, child: child!),
        ),
        home: const AuthGate(),
      ),
    );
  }
}
