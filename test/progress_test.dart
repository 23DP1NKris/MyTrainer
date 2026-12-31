import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/progress/analysis.dart';
import 'package:mytrainer/progress/analysis_page.dart';
import 'package:mytrainer/progress/leaderboard.dart';
import 'package:mytrainer/progress/overload_page.dart';
import 'package:mytrainer/progress/progress.dart';
import 'package:mytrainer/progress/progress_page.dart';
import 'package:mytrainer/progress/trend_chart.dart';
import 'package:mytrainer/training/overload.dart';
import 'package:mytrainer/training/training.dart';

import 'support/render.dart';
import 'support/sample.dart';

class _Offline extends LeaderboardRepository {
  @override
  Future<void> refresh(AppData data, int days) => throw Exception('offline');
}

class _Online extends LeaderboardRepository {
  @override
  Future<void> refresh(AppData data, int days) async {}
}

Future<void> addBoard(AppData d) => d.setSetting(
    'leaderboard_7',
    jsonEncode({
      'date': '2026-12-17',
      'own': {'nutrition_pct': 71.4, 'training_pct': 75, 'water_pct': 57.1},
      'rows': [
        for (final (i, (n, v, c)) in const [
          ('janis_sporto', 94, 3),
          ('ligita.k', 91, 0),
          ('ROBERTS_90', 88, -2),
          ('kaspars.fit', 80, 5),
          ('marta', 76, null),
          ('anna.b', 70, 4),
          ('edgars', 61, -1)
        ].indexed)
          {'rank': i + 1, 'username': n, 'value': v, 'change': c, 'is_me': n == 'anna.b'}
      ],
    }));

/// Thirteen weeks of workouts and weights on top of the nutrition sample.
Future<AppData> progressData() async {
  final d = await sampleData();
  await addCatalog(d);
  for (var i = 88; i >= 0; i -= 4) {
    await d.saveWeight(82.4 + i * 0.03 + (i % 3) * 0.2, addDays(d.today, -i));
  }
  var n = 0;
  for (var i = 86; i >= 1; i -= 3) {
    final at = addDays(d.today, -i).add(const Duration(hours: 18)).toUtc();
    final id = 'w$i';
    await d.put(T.workouts, [
      {
        'id': id,
        'program_id': 'p1',
        'started_at': at.toIso8601String(),
        'ended_at': at.add(const Duration(hours: 1)).toIso8601String(),
        'notes': null,
      }
    ]);
    await d.put(T.sets, [
      for (var s = 1; s <= 6; s++)
        {
          'id': '$id-$s',
          'workout_id': id,
          'exercise_id': s <= 3 ? 'bench' : 'row',
          'set_number': s,
          'weight_kg': 50 + (n ~/ 4) * 2.5,
          'reps': 8 + n % 3,
          'rpe': 8,
          'completed': true,
        }
    ]);
    n++;
  }
  await addBoard(d);
  return d;
}

void main() {
  setUpAll(loadFonts);

  test('nice steps', () {
    expect(niceStep(3), 1);
    expect(niceStep(7000), 2500);
    expect(niceStep(1.5), 0.5);
  });

  test('a second weight on the same day replaces the first (FP-46)', () async {
    final d = await emptyData();
    await d.saveWeight(84.1, d.today);
    final id = d.rows(T.weight).single['id'];
    await d.saveWeight(83.9, d.today);
    expect(d.allWeights().single.$2, 83.9);
    await d.delete(T.weight, d.rows(T.weight).single['measured_on'] as String);
    await d.saveWeight(83.5, d.today);
    expect(d.rows(T.weight).single['id'], id);
  });

  test('average and days on target (IZ-04)', () async {
    final d = await emptyData();
    await d.put(T.goals, [
      {'id': 'g', 'valid_from': '2026-01-01', 'kcal': 2000, 'protein_g': 1, 'carbs_g': 1, 'fat_g': 1, 'water_ml': 2000}
    ]);
    Future<void> eat(double kcal, int daysAgo) => d.saveEstimate(
        name: 'x',
        grams: 100,
        nutrients: Nutrients(kcal, 0, 0, 0),
        meal: Meal.lunch,
        day: addDays(d.today, -daysAgo));
    await eat(1000, 0);
    await eat(800, 0); // 1800 is exactly −10 %
    await eat(2200, 1); // +10 %
    await eat(2201, 2);
    await eat(5000, 7); // outside 7 days
    final s = d.nutritionStats(StatPeriod.week);
    expect(s.loggedDays, 3);
    expect(s.onTarget, 2);
    expect(s.average.kcal, closeTo(2067, 0.1));
  });

  test('weekly volume and 1RM by day', () async {
    final d = await progressData();
    final v = d.weeklyVolume(StatPeriod.month);
    expect(v.length, anyOf(5, 6));
    expect(v.every((w) => w.$1.weekday == 1), isTrue);
    final m = d.oneRepMaxes('bench', StatPeriod.quarter);
    expect(m.first.$2, closeTo(50 * (1 + 8 / 30), 0.01));
    expect(m.length, 29);
    expect(d.trainedExercises().map((e) => e.id), ['bench', 'row']);
  });

  testWidgets('statistics screen', (tester) async {
    final d = await progressData();
    await show(tester, 'progress_lv',
        app(Scaffold(body: ProgressPage(repository: _Online())), d),
        size: const Size(392, 1900));
    expect(find.byType(TrendChart), findsNWidgets(3));
    await tester.tapAt(tester.getCenter(find.byType(TrendChart).first));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistics fit 360 dp with a 130 % font, dark', (tester) async {
    final d = await progressData();
    await show(tester, 'progress_360_130_dark',
        app(Scaffold(body: ProgressPage(repository: _Online())), d, brightness: Brightness.dark),
        size: const Size(360, 2300), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no data: explains instead of drawing', (tester) async {
    final d = await emptyData();
    await d.saveEstimate(
        name: 'Zupa',
        grams: 300,
        nutrients: const Nutrients(150, 6, 20, 5),
        meal: Meal.lunch,
        day: d.today);
    await show(tester, 'progress_empty',
        app(Scaffold(body: ProgressPage(repository: _Online())), d),
        size: const Size(392, 1300));
    expect(find.text('Nepietiek datu diagrammas attēlošanai'), findsNWidgets(3));
  });

  testWidgets('offline leaderboard shows the saved table and its date', (tester) async {
    final d = await progressData();
    await show(tester, 'leaderboard_lv',
        app(Scaffold(body: ProgressPage(repository: _Offline(), table: true)), d),
        size: const Size(392, 1100));
    expect(find.textContaining('interneta savienojums'), findsOneWidget);
    expect(find.textContaining('17.12.2026'), findsOneWidget);
  });

  test('the training analysis counts sets by muscle, gains and best sets', () async {
    final d = await emptyData();
    await addCatalog(d);
    Future<void> workout(int daysAgo, Map<String, List<(double, int)>> sets) async {
      final at = addDays(d.today, -daysAgo).add(const Duration(hours: 12));
      await d.finishWorkout(
          ActiveWorkout(id: d.newId(), startedAt: at, exercises: [
            for (final e in sets.entries)
              ActiveExercise(e.key, [
                for (final (w, r) in e.value) ActiveSet(id: d.newId(), weight: w, reps: r, done: true)
              ])
          ]),
          endedAt: at.add(const Duration(hours: 1)));
    }

    await workout(100, {'bench': [(200, 1)]});
    await workout(40, {'bench': [(60, 10), (60, 10)], 'squat': [(100, 5)]});
    // The first and the last day of the four weeks.
    await workout(27, {'bench': [(62.5, 10)]});
    await workout(28, {'squat': [(100, 5)]});
    await workout(0, {'bench': [(70, 10), (65, 10), (60, 10)], 'pullup': [(0, 8)]});

    final loads = {for (final m in d.muscleLoads()) m.muscle: (m.now, m.before)};
    expect(loads[MuscleGroup.chest], (1.0, 0.5));
    expect(loads[MuscleGroup.legs], (0.0, 0.5));
    expect(loads[MuscleGroup.back], (0.25, 0.0));
    expect(loads[MuscleGroup.core], (0.0, 0.0));
    expect(loads.containsKey(MuscleGroup.fullBody), isFalse);

    // 200 kg was more than 90 days ago; body weight has no 1RM.
    final gains = d.gains();
    expect([for (final g in gains) g.exercise], ['Spiešana guļus', 'Pietupieni']);
    expect(gains.first.from, closeTo(80, 0.01));
    expect(gains.first.to, closeTo(93.33, 0.01));
    expect(gains.last.to - gains.last.from, 0);
    final best = d.bestSets();
    expect((best.first.exercise, best.first.set.weight, best.first.set.reps), ('Spiešana guļus', 200.0, 1));
  });

  for (final (name, lang, brightness, size, scale) in [
    ('analysis_lv', 'lv', Brightness.light, const Size(392, 1500), 1.0),
    ('analysis_ru_dark', 'ru', Brightness.dark, const Size(360, 760), 1.3),
  ]) {
    testWidgets('training analysis: $name', (tester) async {
      final d = await progressData();
      await show(tester, name,
          app(const AnalysisPage(), d, lang: lang, brightness: brightness),
          size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(find.byType(MuscleBars), findsOneWidget);
    });
  }

  testWidgets('the analysis without workouts says what it needs', (tester) async {
    await show(tester, 'analysis_none', app(const AnalysisPage(), await emptyData()));
    expect(find.byType(MuscleBars), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('strength stalls after three workouts without a better one', () {
    expect(isStalled([90, 90, 90]), isFalse);
    expect(isStalled([90, 90, 90, 90]), isTrue);
    expect(isStalled([90, 91, 90, 90]), isFalse);
    expect(isStalled([80, 85, 88, 90, 70]), isTrue);
  });

  test('the overload plan goes on from the suggestion for the next workout', () async {
    /// Bench workouts without a program, the oldest first: 8–12 repetitions.
    Future<OverloadPlan> after(List<List<(double, int)>> workouts) async {
      final d = await emptyData();
      await addCatalog(d);
      for (final (i, sets) in workouts.indexed) {
        final at = addDays(d.today, i - workouts.length).add(const Duration(hours: 12));
        await d.finishWorkout(
            ActiveWorkout(id: d.newId(), startedAt: at, exercises: [
              ActiveExercise('bench', [
                for (final (w, r) in sets) ActiveSet(id: d.newId(), weight: w, reps: r, done: true)
              ])
            ]),
            endedAt: at.add(const Duration(hours: 1)));
      }
      final plan = d.overloadPlans().single;
      final rec = d.recommendation('bench')!;
      expect((plan.steps.first.weight, plan.steps.first.reps),
          (rec['recommended_weight'], rec['recommended_reps']));
      return plan;
    }

    String text(OverloadPlan p) =>
        '${p.advice.name} ${p.sets}: ${p.steps.map((s) => '${s.weight}x${s.reps}').join(' ')}';
    List<(double, int)> sets(double w, int r, [int n = 3]) => List.filled(n, (w, r));

    expect(text(await after([sets(80, 10)])), 'grow 3: 80.0x11 80.0x12 82.5x8 82.5x9');
    expect(text(await after([sets(80, 12)])), 'up 3: 82.5x8 82.5x9 82.5x10 82.5x11');
    expect(text(await after([sets(80, 7), sets(80, 6)])), 'lighter 3: 72.0x8 72.0x9 72.0x10 72.0x11');
    expect(text(await after(List.filled(4, sets(80, 9)))), 'stalled 4: 80.0x10 80.0x11 80.0x12 82.5x8');
    expect(text(await after(List.filled(4, sets(80, 9, 5)))),
        'stalledKeep 5: 80.0x10 80.0x11 80.0x12 82.5x8');
  });

  for (final (name, lang, brightness, size, scale) in [
    ('overload_lv', 'lv', Brightness.light, const Size(392, 850), 1.0),
    ('overload_ru_dark', 'ru', Brightness.dark, const Size(360, 760), 1.3),
  ]) {
    testWidgets('overload plan: $name', (tester) async {
      final d = await progressData();
      await show(tester, name, app(const OverloadPage(), d, lang: lang, brightness: brightness),
          size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(find.byType(OverloadLadder), findsWidgets);
    });
  }
}
