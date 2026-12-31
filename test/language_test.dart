// Every screen is opened in English and Russian: no text may be left in
// another language, and nothing may overflow on a small phone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/admin/user_page.dart';
import 'package:mytrainer/l10n/app_localizations.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/product_search_page.dart';
import 'package:mytrainer/profile/notifications_page.dart';
import 'package:mytrainer/training/exercise_picker.dart';
import 'package:mytrainer/training/training_page.dart';

import 'account_screens_test.dart' show FakeAdmin;
import 'progress_test.dart' show addBoard, progressData;
import 'support/render.dart';
import 'support/sample.dart';
import 'support/screens.dart';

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
  'Rimi', 'Barbora', 'Xiaomi', 'Redmi', 'POCO', 'Google ML Kit', 'FoodData Central', 'CC0', 'speech_to_text', 'BSD 3-Clause', 'Claude', 'Anthropic', 'Supabase', 'privacy@mytrainerapp.club', 'Premium', //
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

  for (final lang in ['en', 'ru']) {
    for (final MapEntry(key: name, value: page) in screens.entries) {
      testWidgets('$name in $lang', (tester) async {
        final d = name == 'progress' || name == 'leaderboard' ? await progressData() : await screenData();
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
        final d = name == 'progress' || name == 'leaderboard' ? await progressData() : await screenData();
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
      final d = await screenData();
      await show(tester, 'search_empty',
          app(ProductSearchPage(day: d.today, meal: Meal.lunch, repository: FakeSearch()), d, lang: lang));
      await tester.enterText(find.byType(TextField).first, 'auzu');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text(lang == 'en' ? 'Oat flakes' : 'Овсяные хлопья'), findsOneWidget);
      expect(_foreign(tester, lang), isEmpty);
      final repo = FakeAdmin();
      final user = (await repo.users(''))[1];
      await show(tester, 'admin_user_$lang', app(UserPage(user: user, repository: repo), d, lang: lang));
      expect(_foreign(tester, lang), isEmpty);
    });
  }

  testWidgets('the check itself notices Latvian text', (tester) async {
    final d = await screenData();
    await show(tester, 'check_lv', app(const Scaffold(body: TrainingPage()), d));
    expect(_foreign(tester, 'ru'), isNotEmpty);
    expect(_foreign(tester, 'en'), isNotEmpty);
  });

  testWidgets('exercises are found by their Russian and Latvian names', (tester) async {
    final d = await screenData();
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
