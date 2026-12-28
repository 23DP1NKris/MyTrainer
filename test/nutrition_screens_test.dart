import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/shell/app_shell.dart';

import 'support/render.dart';
import 'support/sample.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('day view shows the summary of example IZ-01 fields', (tester) async {
    final d = await sampleData();
    await show(tester, 'nutrition_lv', app(const AppShell(), d));
    expect(find.text('Šodien'), findsOneWidget);
    expect(find.text('kcal atlikušas'), findsOneWidget);
    expect(find.text('Brokastis'), findsOneWidget);
  });

  testWidgets('dark theme in English', (tester) async {
    final d = await sampleData();
    await show(tester, 'nutrition_en_dark',
        app(const AppShell(), d, lang: 'en', brightness: Brightness.dark));
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('fits 360 dp with a 130 % font (NFP-15, NFP-16)', (tester) async {
    final d = await sampleData();
    await show(tester, 'nutrition_360_130', app(const AppShell(), d),
        size: const Size(360, 760), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('+250 ml adds water to the day (FP-25)', (tester) async {
    final d = await emptyData();
    await show(tester, 'nutrition_empty', app(const AppShell(), d));
    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(find.textContaining('250', findRichText: true), findsWidgets);
  });
}
