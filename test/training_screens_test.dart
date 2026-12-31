import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/training/history_page.dart';
import 'package:mytrainer/training/summary_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/training/training_page.dart';
import 'package:mytrainer/training/workout_page.dart';

import 'support/render.dart';
import 'support/sample.dart';

/// Two finished workouts and the current catalogue.
Future<AppData> trained() async {
  final d = await emptyData();
  await addCatalog(d);
  for (final reps in [9, 10]) {
    final w = await d.startWorkout(d.program('p1'));
    for (final e in w.exercises) {
      for (final s in e.sets) {
        s
          ..weight = e.exerciseId == 'pullup' ? 0 : (e.exerciseId == 'press' ? 18 : 60)
          ..reps = reps
          ..rpe = 8
          ..done = true;
      }
    }
    await d.finishWorkout(w);
  }
  return d;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('training page shows programs and history', (tester) async {
    final d = await trained();
    await show(tester, 'training_lv', app(const Scaffold(body: TrainingPage()), d));
    expect(find.text('Augšējā ķermeņa daļa'), findsWidgets);
    await tester.tap(find.text('Programmas'));
    await tester.pumpAndSettle();
    expect(find.text('Viss ķermenis iesācējiem'), findsOneWidget);
    await tester.tap(find.text('Iesācējs'));
    await tester.pumpAndSettle();
    expect(find.text('Viss ķermenis iesācējiem'), findsOneWidget);
  });

  testWidgets('a set is marked done with one tap and starts the rest timer (FP-39, FP-40)',
      (tester) async {
    final d = await trained();
    await d.startWorkout(d.program('p1'));
    await show(tester, 'workout_lv', app(const WorkoutPage(), d));
    final box = find.bySemanticsLabel(RegExp(r'Nr\.? 1$')).last;
    await tester.tap(box);
    await tester.pump(const Duration(milliseconds: 300));
    expect(d.active!.exercises.first.doneCount, 1);
    expect(d.active!.restUntil, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (name, lang, brightness, size, scale) in [
    ('workout_en_dark', 'en', Brightness.dark, const Size(392, 850), 1.0),
    ('workout_360_130', 'lv', Brightness.light, const Size(360, 760), 1.3),
  ]) {
    testWidgets('workout during rest: $name', (tester) async {
      final d = await trained();
      final w = await d.startWorkout(d.program('p1'));
      w.exercises.first.sets.first
        ..weight = 62.5
        ..reps = 8
        ..rpe = 8
        ..done = true;
      w.restUntil = d.now().add(const Duration(seconds: 60));
      await d.saveActive(w);
      await show(tester, name, app(const WorkoutPage(), d, lang: lang, brightness: brightness),
          size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('an empty workout is not saved (KĻ-09)', (tester) async {
    final d = await trained();
    await d.startWorkout(null);
    await show(tester, 'workout_empty', app(const WorkoutPage(), d));
    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(d.workoutHistory(), hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('summary shows volume, records and next weights (FP-44)', (tester) async {
    final d = await trained();
    final w = await d.startWorkout(d.program('p1'));
    for (final e in w.exercises) {
      for (final s in e.sets) {
        s
          ..weight = (s.weight ?? 0) + (e.exerciseId == 'pullup' ? 0 : 5)
          ..reps = 10
          ..rpe = 7
          ..done = true;
      }
    }
    final summary = await d.finishWorkout(w);
    await show(tester, 'summary_lv', app(SummaryPage(summary: summary), d));
    expect(summary.records, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a set can be corrected from history (FP-41)', (tester) async {
    final d = await trained();
    final id = d.workoutHistory().first['id'] as String;
    await show(tester, 'workout_detail', app(WorkoutDetailPage(id: id), d));
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '65,5');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(d.setsOf(id).map((s) => s['weight_kg']), contains(65.5));
  });
}
