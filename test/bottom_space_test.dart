// Every screen is scrolled to its end on a phone with system buttons: the last
// button or text must stay above the app's own bar and the system's.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/shell/app_shell.dart';

import 'progress_test.dart' show progressData;
import 'support/render.dart';
import 'support/sample.dart';
import 'support/screens.dart';

/// Scrolls the longest vertical list to its end and gives the lowest point of
/// its content.
Future<double?> lowestAfterScrolling(WidgetTester tester) async {
  double? lowest;
  final count = find.byType(Scrollable).evaluate().length;
  for (var n = 0; n < count; n++) {
    // Scrolling builds and removes parts of the page.
    final e = find.byType(Scrollable).evaluate().elementAtOrNull(n);
    if (e == null) break;
    final state = (e as StatefulElement).state as ScrollableState;
    if (state.axisDirection != AxisDirection.down) continue;
    // Text fields scroll inside themselves.
    if (e.findAncestorWidgetOfExactType<EditableText>() != null) continue;
    for (var i = 0; i < 20 && state.position.pixels < state.position.maxScrollExtent; i++) {
      state.position.jumpTo(state.position.maxScrollExtent);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    if (!state.mounted) continue;
    final content = find.descendant(
        of: find.byElementPredicate((x) => x == e),
        matching: find.byWidgetPredicate(
            (w) => w is RichText || w is ButtonStyleButton || w is Switch || w is TextField));
    for (final box in content.evaluate().map((x) => x.renderObject).whereType<RenderBox>()
        .where((b) => b.hasSize)) {
      final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
      if (lowest == null || bottom > lowest) lowest = bottom;
    }
  }
  return lowest;
}

void main() {
  setUpAll(loadFonts);

  // The size of a Xiaomi 13T-class phone with three system buttons, and a
  // small phone with large text.
  for (final (label, size, bar, scale) in [
    ('phone', const Size(407, 904), 47.0, 1.0),
    ('small', const Size(360, 640), 48.0, 1.3),
  ]) {
    Future<void> check(WidgetTester tester, String name, Widget page, Future<void> Function()? then) async {
      const ratio = 2.0;
      tester.view.padding =
          tester.view.viewPadding = FakeViewPadding(top: 40 * ratio, bottom: bar * ratio);
      final d = name.startsWith('progress') || name == 'leaderboard'
          ? await progressData()
          : await screenData();
      await show(tester, 'start_$name', app(page, d, lang: 'ru'), size: size, textScale: scale);
      await then?.call();
      final lowest = await lowestAfterScrolling(tester);
      var limit = size.height - bar;
      for (final s in tester.widgetList<Scaffold>(find.byType(Scaffold).hitTestable())) {
        if (s.bottomNavigationBar case final bottom?) {
          limit = tester.getTopLeft(find.byWidget(bottom)).dy;
        }
      }
      if (lowest != null) {
        expect(lowest, lessThanOrEqualTo(limit + 0.5), reason: '$name ends under the bar');
      }
      expect(tester.takeException(), isNull);
    }

    for (final (i, tab) in ['nutrition', 'training', 'progress', 'profile'].indexed) {
      testWidgets('tab $tab, $label', (tester) => check(tester, '${tab}_tab', AppShell(initialTab: i), null));
    }
    for (final MapEntry(key: name, value: page) in screens.entries) {
      testWidgets('$name, $label', (tester) async {
        final d = await screenData();
        await check(tester, name, page(d), null);
      });
    }
  }
}
