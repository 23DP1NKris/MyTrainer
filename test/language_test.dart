// Every screen is opened in English and Russian: no text may be left in
// another language, and nothing may overflow on a small phone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/admin/admin_page.dart';
import 'package:mytrainer/admin/catalog_forms.dart';
import 'package:mytrainer/admin/user_page.dart';
import 'package:mytrainer/auth/login_page.dart';
import 'package:mytrainer/auth/new_password_page.dart';
import 'package:mytrainer/auth/register_page.dart';
import 'package:mytrainer/l10n/app_localizations.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/shell/app_shell.dart';
import 'package:mytrainer/data/local_store.dart';
import 'package:mytrainer/moderation/moderation_page.dart';
import 'package:mytrainer/moderation/moderation_repository.dart';
import 'package:mytrainer/nutrition/entry_page.dart';
import 'package:mytrainer/nutrition/estimate_page.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/product_form_page.dart';
import 'package:mytrainer/nutrition/product_repository.dart';
import 'package:mytrainer/nutrition/product_search_page.dart';
import 'package:mytrainer/nutrition/scan_page.dart';
import 'package:mytrainer/profile/change_password_page.dart';
import 'package:mytrainer/profile/goals_page.dart';
import 'package:mytrainer/profile/notifications_page.dart';
import 'package:mytrainer/profile/privacy_page.dart';
import 'package:mytrainer/profile/profile_controller.dart';
import 'package:mytrainer/profile/profile_form_page.dart';
import 'package:mytrainer/profile/profile_page.dart';
import 'package:mytrainer/profile/profile_repository.dart';
import 'package:mytrainer/profile/sources_page.dart';
import 'package:mytrainer/progress/leaderboard.dart';
import 'package:mytrainer/progress/progress_page.dart';
import 'package:mytrainer/reminders/reminders_page.dart';
import 'package:mytrainer/training/exercise_picker.dart';
import 'package:mytrainer/training/history_page.dart';
import 'package:mytrainer/training/program_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/training/training_page.dart';
import 'package:mytrainer/training/workout_page.dart';

import 'account_screens_test.dart' show FakeAdmin, FakeModeration, pendingProduct;
import 'progress_test.dart' show addBoard, progressData;
import 'support/render.dart';
import 'support/sample.dart';

final _latvian = RegExp('[āčēģīķļņšūž]', caseSensitive: false);
final _latinWord = RegExp('[A-Za-z]{2,}');

/// Names people or companies chose, and the languages' own names.
const _names = {
  'Auzu pārslas', 'Banāns', 'Vistas fileja ar rīsiem', 'Kefīrs 2,5 %', 'Kefīrs 2.5 %',
  'Herkuless', 'Lauku piens', 'Latviešu', 'English', 'MyTrainer', 'RPE', 'LV', 'EN', 'RU',
  'anna.b', 'anna@example.com', 'Google', 'janis_sporto', 'marta', 'viltus_dati', '@example.com',
  'ligita.k', 'ROBERTS_90', 'kaspars.fit', 'edgars', //
};
const _licences = [
  'Sofia Sans', 'SIL Open Font License', 'Material Icons', 'Apache License', 'Open Food Facts',
  'openfoodfacts.org', 'Open Database License', 'ODbL', 'Database Contents License',
  'Rimi', 'Barbora', 'Google ML Kit', 'Claude', 'Anthropic', 'Supabase', 'privacy@mytrainerapp.club', //
];

List<String> _foreign(WidgetTester tester, String lang) {
  final bad = <String>{};
  for (final e in find.byType(RichText, skipOffstage: false).evaluate()) {
    var text = (e.widget as RichText).text.toPlainText(includePlaceholders: false);
    for (final n in [..._names, ..._licences]) {
      text = text.replaceAll(n, '');
    }
    // Icons are drawn with a font of private characters.
    text = text.replaceAll(RegExp('[\uE000-\uF8FF]|[\u{F0000}-\u{FFFFF}]', unicode: true), '');
    if (_latvian.hasMatch(text) || (lang == 'ru' && _latinWord.hasMatch(text))) bad.add(text);
  }
  return bad.toList();
}

class _Board extends LeaderboardRepository {
  @override
  Future<void> refresh(AppData data, int days) async {}
}

class _Search extends ProductRepository {
  @override
  Future<List<Product>> search(List<List<String>> words, ProductCategory? category) async => [oats, kefir];
}

class _Messages extends NotificationsRepository {
  @override
  Future<List<Rec>> load() async => [
        {
          'id': 'n',
          'text': 'Jūsu pievienotais produkts "Kefīrs 2,5 %" ir apstiprināts.',
          'is_read': true,
          'created_at': '2026-12-16T10:00:00Z',
        }
      ];
}

Future<AppData> _data() async {
  final d = await sampleData();
  await addCatalog(d);
  final w = await d.startWorkout(d.program('p1'));
  for (final s in w.exercises.expand((e) => e.sets)) {
    s
      ..weight ??= 20
      ..reps = 10
      ..rpe = 8
      ..done = true;
  }
  await d.finishWorkout(w);
  await d.startWorkout(d.program('p1'));
  return d;
}

void main() {
  setUpAll(loadFonts);

  test('all languages have the same texts', () {
    Set<String> keys(String lang) =>
        (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>)
            .keys
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('en'), keys('lv'));
    expect(keys('ru'), keys('lv'));
  });

  test('messages from the server follow the language', () {
    final ru = lookupAppLocalizations(const Locale('ru'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(notificationText(ru, 'Jūsu pievienotais produkts "Kefīrs" ir apstiprināts.'),
        'Ваш продукт «Kefīrs» одобрен.');
    expect(notificationText(en, 'Jūsu pievienotais produkts "X" ir noraidīts. Iemesls: Dubults'),
        'Your product "X" was rejected. Reason: Dubults');
    expect(notificationText(en, 'Cits teksts'), 'Cits teksts');
  });

  test('Russian plurals', () {
    final l = lookupAppLocalizations(const Locale('ru'));
    expect([1, 2, 5, 11, 21].map(l.setCount),
        ['1 подход', '2 подхода', '5 подходов', '11 подходов', '21 подход']);
  });

  final profile = ProfileController(ProfileRepository())..data = sampleProfile;
  final screens = <String, Widget Function(AppData)>{
    'nutrition': (_) => const AppShell(),
    'entry': (d) => EntryPage(product: oats, day: d.today, meal: Meal.breakfast),
    'product_form': (d) => ProductFormPage(day: d.today, meal: Meal.lunch),
    'training': (_) => const Scaffold(body: TrainingPage()),
    'program': (_) => const ProgramPage(programId: 'p1'),
    'workout': (_) => const WorkoutPage(),
    'picker': (_) => const ExercisePicker(),
    'history': (_) => const HistoryPage(),
    'history_detail': (d) => WorkoutDetailPage(id: d.workoutHistory().first['id'] as String),
    'profile': (_) => Scaffold(body: ProfilePage(controller: profile)),
    'profile_form': (_) => ProfileFormPage(controller: profile),
    'goals': (_) => const GoalsPage(),
    'reminders': (_) => const RemindersPage(),
    'reminder_form': (_) => const ReminderFormPage(),
    'privacy': (_) => const PrivacyPage(),
    'sources': (_) => const SourcesPage(),
    'estimate': (d) => EstimatePage(
        estimate: const FoodEstimate('Banāns', 120, Nutrients(107, 1, 24, 0), 0.8),
        photo: null,
        day: d.today,
        meal: Meal.lunch),
    'search': (d) => ProductSearchPage(day: d.today, meal: Meal.lunch, repository: _Search()),
    'camera': (d) => ScanPage(day: d.today, meal: Meal.lunch),
    'notifications': (_) => NotificationsPage(repository: _Messages()),
    'progress': (_) => Scaffold(body: ProgressPage(repository: _Board())),
    'leaderboard': (_) => Scaffold(body: ProgressPage(repository: _Board(), table: true)),
    'moderation': (_) => ModerationPage(repository: FakeModeration()),
    'review': (_) => ReviewPage(
        item: PendingProduct(pendingProduct(51), submitter: 'marta', barcodeExists: true),
        repository: FakeModeration(),
        approved: false),
    'admin': (_) => AdminPage(repository: FakeAdmin()),
    'admin_program': (d) => ProgramFormPage(repository: FakeAdmin(), program: d.program('p1')),
    'admin_exercise': (d) =>
        ExerciseFormPage(repository: FakeAdmin(), exercise: d.exercise('bench')),
    'change_password': (_) => ChangePasswordPage(repository: ProfileRepository()),
    'new_password': (_) => NewPasswordPage(repository: ProfileRepository()),
    'login': (_) => LoginPage(repository: ProfileRepository()),
    'register': (_) => RegisterPage(repository: ProfileRepository()),
  };
  for (final lang in ['en', 'ru']) {
    for (final MapEntry(key: name, value: page) in screens.entries) {
      testWidgets('$name in $lang', (tester) async {
        final d = name == 'progress' || name == 'leaderboard' ? await progressData() : await _data();
        await addBoard(d);
        await show(tester, '${name}_$lang', app(page(d), d, lang: lang),
            size: Size(360, name == 'progress' ? 2400 : 1700), textScale: 1.3);
        expect(tester.takeException(), isNull);
        expect(_foreign(tester, lang), isEmpty);
      });
    }
  }

  // Small phone, phone with a system bar, landscape with a cutout and a tablet.
  for (final (label, size, insets) in [
    ('small', const Size(320, 568), EdgeInsets.zero),
    ('phone', const Size(412, 915), const EdgeInsets.only(top: 32, bottom: 48)),
    ('landscape', const Size(780, 360), const EdgeInsets.only(left: 44, bottom: 24)),
    ('tablet', const Size(1024, 1366), const EdgeInsets.only(top: 24, bottom: 20)),
  ]) {
    for (final MapEntry(key: name, value: page) in screens.entries) {
      testWidgets('$name fits $label', (tester) async {
        final d = name == 'progress' || name == 'leaderboard' ? await progressData() : await _data();
        await addBoard(d);
        const ratio = 2.0; // what show() uses
        tester.view.padding = tester.view.viewPadding = FakeViewPadding(
            left: insets.left * ratio, top: insets.top * ratio, bottom: insets.bottom * ratio);
        addTearDown(tester.view.reset);
        await show(tester, 'fit_${label}_$name', app(page(d), d, lang: 'lv'), size: size);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final lang in ['en', 'ru']) {
    testWidgets('search results and a user in $lang', (tester) async {
      final d = await _data();
      await show(tester, 'search_empty',
          app(ProductSearchPage(day: d.today, meal: Meal.lunch, repository: _Search()), d, lang: lang));
      await tester.enterText(find.byType(TextField).first, 'auzu');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Auzu pārslas'), findsOneWidget);
      expect(_foreign(tester, lang), isEmpty);
      final repo = FakeAdmin();
      final user = (await repo.users(''))[1];
      await show(tester, 'admin_user_$lang', app(UserPage(user: user, repository: repo), d, lang: lang));
      expect(_foreign(tester, lang), isEmpty);
    });
  }

  testWidgets('the check itself notices Latvian text', (tester) async {
    final d = await _data();
    await show(tester, 'check_lv', app(const Scaffold(body: TrainingPage()), d));
    expect(_foreign(tester, 'ru'), isNotEmpty);
    expect(_foreign(tester, 'en'), isNotEmpty);
  });

  testWidgets('exercises are found by their Russian and Latvian names', (tester) async {
    final d = await _data();
    await show(tester, 'picker_search_ru', app(const ExercisePicker(), d, lang: 'ru'));
    await tester.enterText(find.byType(TextField), 'жим лёжа');
    await tester.pumpAndSettle();
    expect(find.text('Жим лёжа'), findsOneWidget);
    expect(find.text('Приседания'), findsNothing);
    await tester.enterText(find.byType(TextField), 'pietup');
    await tester.pumpAndSettle();
    expect(find.text('Приседания'), findsOneWidget);
  });
}
