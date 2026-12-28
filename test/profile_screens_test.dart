import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/l10n/app_localizations.dart';
import 'package:mytrainer/profile/profile.dart';
import 'package:mytrainer/profile/profile_controller.dart';
import 'package:mytrainer/profile/profile_form_page.dart';
import 'package:mytrainer/profile/profile_page.dart';
import 'package:mytrainer/profile/profile_repository.dart';

// The screens are only rendered here; no call reaches Supabase.
ProfileController _controller(ProfileData data) =>
    ProfileController(ProfileRepository())..data = data;

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 8000);
  addTearDown(tester.view.reset);
}

Widget _app(Widget child, String lang) => MaterialApp(
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

final _complete = ProfileData(
  email: 'anna@example.com',
  weightKg: 62.5,
  goals: const NutritionGoals(kcal: 1800, proteinG: 125, carbsG: 191, fatG: 50),
  profile: Profile(
    id: 'u1',
    username: 'anna.b',
    gender: Gender.female,
    birthDate: DateTime(2001, 2, 18),
    heightCm: 168,
    activityLevel: ActivityLevel.moderate,
    weightGoal: WeightGoal.lose,
    workoutsPerWeek: 4,
    leaderboardConsent: true,
  ),
);

void main() {
  testWidgets('profile page shows the data in Latvian', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(ProfilePage(controller: _controller(_complete)), 'lv'));
    await tester.pumpAndSettle();
    expect(find.text('anna.b'), findsOneWidget);
    expect(find.text('Sieviete'), findsOneWidget);
    expect(find.text('62,5 kg'), findsOneWidget);
    expect(find.text('Samazināt svaru'), findsOneWidget);
    expect(find.text('1800 kcal'), findsOneWidget);
  });

  testWidgets('profile page shows the data in English', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(ProfilePage(controller: _controller(_complete)), 'en'));
    await tester.pumpAndSettle();
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('62.5 kg'), findsOneWidget);
    expect(find.text('Lose weight'), findsOneWidget);
  });

  testWidgets('empty onboarding form shows KĻ-01 for required fields', (tester) async {
    _tallScreen(tester);
    final empty = ProfileData(email: 'new@example.com', profile: const Profile(id: 'u2'));
    await tester.pumpWidget(
        _app(ProfileFormPage(controller: _controller(empty), onboarding: true), 'lv'));
    await tester.pumpAndSettle();
    expect(find.text('Aizpildi profilu'), findsOneWidget);

    await tester.tap(find.text('Saglabāt'));
    await tester.pumpAndSettle();
    expect(find.text('Lauks “Lietotājvārds” aizpildīts nepareizi: obligāts lauks.'), findsOneWidget);
    expect(find.text('Lauks “Dzimums” aizpildīts nepareizi: obligāts lauks.'), findsOneWidget);
    expect(find.text('Lauks “Dzimšanas datums” aizpildīts nepareizi: obligāts lauks.'), findsOneWidget);
    expect(find.text('Lauks “Ķermeņa svars” aizpildīts nepareizi: obligāts lauks.'), findsOneWidget);
  });

  testWidgets('edit form is prefilled', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(ProfileFormPage(controller: _controller(_complete)), 'lv'));
    await tester.pumpAndSettle();
    expect(find.text('Labot profilu'), findsOneWidget);
    expect(find.text('anna.b'), findsOneWidget);
    expect(find.text('18.02.2001'), findsOneWidget);
    expect(find.text('62,5'), findsOneWidget);
  });
}
