// Quick logging, undo, the weekly recap, first steps and the introduction.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/auth/intro_page.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/profile/profile.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/product_search_page.dart';
import 'package:mytrainer/nutrition/quick.dart';
import 'package:mytrainer/progress/progress_page.dart';
import 'package:mytrainer/progress/recap.dart';
import 'package:mytrainer/shell/app_shell.dart';
import 'package:mytrainer/theme/widgets.dart';
import 'package:mytrainer/training/history_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/training/training_page.dart';

import 'support/render.dart';
import 'support/sample.dart';
import 'support/screens.dart';

Future<void> bench(AppData d, DateTime day, List<(double, int)> sets, [String id = 'bench']) async {
  final at = day.add(const Duration(hours: 12));
  await d.finishWorkout(
      ActiveWorkout(id: d.newId(), startedAt: at, exercises: [
        ActiveExercise(id, [
          for (final (w, r) in sets) ActiveSet(id: d.newId(), weight: w, reps: r, done: true)
        ])
      ]),
      endedAt: at.add(const Duration(hours: 1)));
}

void main() {
  setUpAll(loadFonts);

  test('quick foods: the most used at the meal, then the latest, each once', () async {
    final d = await sampleData();
    final q = d.quickFoods(Meal.breakfast);
    expect([for (final e in q.often) e['name']], [oats.name]);
    // The latest breakfast had 60 g instead of a portion.
    expect((q.often.single['amount'], q.often.single['unit']), (60, 'g'));
    expect([for (final e in q.recent) e['name']], [kefir.name, chicken.name, banana.name]);
    expect(d.quickFoods(Meal.dinner).often, isEmpty);
  });

  test('logging again copies the values, not the times', () async {
    final d = await sampleData();
    final yesterday = addDays(d.today, -1);
    final before = d.mealOn(yesterday, Meal.lunch);
    final ids = await d.logAgain(before, day: d.today, meal: Meal.dinner);
    final copy = d.row(T.food, ids.single)!;
    expect(copy['kcal'], before.single['kcal']);
    expect(copy['product_id'], before.single['product_id']);
    expect((copy['entry_date'], copy['meal']), (dbDate(d.today), 'dinner'));
    expect(copy['created_at'], isNot(before.single['created_at']));
    expect(d.mealOn(yesterday, Meal.lunch), hasLength(1));
  });

  testWidgets('one tap logs a food again and can be undone', (tester) async {
    final d = await sampleData();
    await show(tester, 'quick_foods',
        app(ProductSearchPage(day: d.today, meal: Meal.breakfast, repository: FakeSearch()), d));
    expect(find.text('Brokastis: biežāk lietotie'), findsOneWidget);
    await tester.tap(find.byTooltip('Pievienot vēlreiz: ${oats.name}'));
    await tester.pumpAndSettle();
    await capture(tester, 'quick_added');
    expect(d.mealOn(d.today, Meal.breakfast), hasLength(3));
    await tester.tap(find.text('Atsaukt'));
    await tester.pumpAndSettle();
    expect(d.mealOn(d.today, Meal.breakfast), hasLength(2));
    // A tap on the row opens it with the last amount.
    await tester.tap(find.text(oats.name));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '60'), findsOneWidget);
  });

  testWidgets('an empty meal offers the one of the day before', (tester) async {
    final d = await sampleData();
    for (final e in d.mealOn(d.today, Meal.breakfast)) {
      await d.delete(T.food, e['id'] as String);
    }
    await show(tester, 'copy_meal', app(const AppShell(), d), size: const Size(392, 1100));
    await tester.tap(find.text('Tāpat kā vakar'));
    await tester.pumpAndSettle();
    expect(d.mealOn(d.today, Meal.breakfast).single['name'], oats.name);
    // The message goes away by itself.
    expect(find.text('Atsaukt'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Atsaukt'), findsNothing);
  });

  testWidgets('sets, exercises and the whole workout come back', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await d.startWorkout(d.program('p1'));
    await show(tester, 'undo_start', app(const Scaffold(body: TrainingPage()), d));
    await tester.tap(find.text('Turpināt treniņu'));
    await tester.pumpAndSettle();
    final ids = [for (final s in d.active!.exercises.first.sets) s.id];
    await tester.tap(find.text('Noņemt').first);
    await tester.pumpAndSettle();
    await capture(tester, 'undo_set');
    expect(d.active!.exercises.first.sets, hasLength(2));
    await tester.tap(find.text('Atsaukt'));
    await tester.pumpAndSettle();
    expect([for (final s in d.active!.exercises.first.sets) s.id], ids);

    await tester.tap(find.text('Noņemt vingrinājumu').first);
    await tester.pumpAndSettle();
    expect(d.active!.exercises, hasLength(2));
    await tester.tap(find.text('Atsaukt'));
    await tester.pumpAndSettle();
    expect(d.active!.exercises.first.exerciseId, 'bench');

    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuItem<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Dzēst'));
    await tester.pumpAndSettle();
    expect(d.active, isNull);
    await tester.tap(find.text('Atsaukt'));
    await tester.pumpAndSettle();
    expect(d.active!.exercises, hasLength(3));
  });

  testWidgets('a finished workout is deleted with its sets and restored', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await bench(d, addDays(d.today, -4), [(80, 10), (80, 10)]);
    await bench(d, addDays(d.today, -2), [(90, 10), (90, 9)]);
    final next = d.recommendation('bench')!['recommended_weight'];
    await show(tester, 'history_undo', app(const HistoryPage(), d));
    await tester.tap(find.byType(InkWell).hitTestable().first);
    await tester.pumpAndSettle();
    await capture(tester, 'history_delete');
    await tester.tap(find.byTooltip('Dzēst treniņu'));
    await tester.pumpAndSettle();
    expect(d.workoutHistory(), hasLength(1));
    expect(d.rows(T.sets), hasLength(2));
    expect(d.recommendation('bench')!['recommended_weight'], isNot(next));
    await tester.tap(find.text('Atsaukt'));
    await tester.pumpAndSettle();
    expect(d.workoutHistory(), hasLength(2));
    expect(d.rows(T.sets), hasLength(4));
    expect(d.recommendation('bench')!['recommended_weight'], next);
  });

  test('the last set takes the workout with it, and both come back', () async {
    final d = await sampleData();
    await addCatalog(d);
    await bench(d, addDays(d.today, -2), [(80, 10)]);
    final w = d.workoutHistory().single;
    final s = d.setsOf(w['id'] as String).single;
    await d.deleteSet(s);
    expect(d.workoutHistory(), isEmpty);
    await d.restoreWorkout(w, [s]);
    expect(d.setsOf(d.workoutHistory().single['id'] as String), hasLength(1));
  });

  test('weekly recap: last week with its best lift', () async {
    final d = await sampleData(); // Thursday
    await addCatalog(d);
    await bench(d, addDays(d.today, -20), [(80, 8)]);
    await bench(d, addDays(d.today, -8), [(82.5, 8), (80, 8)]);
    await bench(d, addDays(d.today, -7), [(140, 5)], 'squat');
    await bench(d, addDays(d.today, -1), [(100, 8)]); // this week
    final r = d.weekRecap()!;
    expect(r.monday, addDays(d.today, -10));
    expect((r.workouts, r.food.loggedDays), (2, 6));
    // A record in the bench press counts more than the first, heavier squat.
    expect((r.lift!.id, r.best!.weight, r.record), ('bench', 82.5, true));

    final fresh = await emptyData();
    expect(fresh.weekRecap(), isNull);
    await addCatalog(fresh);
    await bench(fresh, fresh.today, [(60, 8)]);
    expect(fresh.weekRecap()!.monday, addDays(fresh.today, -3));
    expect(fresh.weekRecap()!.record, isFalse);
  });

  for (final (name, lang, brightness, size, scale) in [
    ('lv', 'lv', Brightness.light, const Size(392, 850), 1.0),
    ('ru_dark', 'ru', Brightness.dark, const Size(360, 700), 1.3),
  ]) {
    testWidgets('recap card: $name', (tester) async {
      final d = await sampleData();
      await addCatalog(d);
      await bench(d, addDays(d.today, -20), [(80, 8)]);
      await bench(d, addDays(d.today, -8), [(82.5, 8)]);
      await show(tester, 'recap_$name',
          app(Scaffold(body: ProgressPage(repository: FakeBoard())), d, lang: lang, brightness: brightness),
          size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(find.byType(RecapCard), findsOneWidget);
    });

    testWidgets('first steps for a new user: $name', (tester) async {
      final d = await emptyData();
      await addCatalog(d);
      await show(tester, 'first_food_$name',
          app(const AppShell(), d, lang: lang, brightness: brightness),
          size: size, textScale: scale);
      for (final (i, tab) in ['training', 'progress'].indexed) {
        tester.state<AppShellState>(find.byType(AppShell)).select(i + 1);
        await tester.pumpAndSettle();
        await capture(tester, 'first_${tab}_$name');
        expect(find.byType(FirstStep).hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('introduction: $name', (tester) async {
      final d = await emptyData();
      var done = false;
      await show(tester, 'intro1_$name',
          app(IntroPage(onDone: () => done = true), d, lang: lang, brightness: brightness),
          size: size, textScale: scale);
      for (final i in [2, 3]) {
        await tester.tap(find.byType(FilledButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 420));
        if (i == 2) await capture(tester, 'intro_between_$name');
        await tester.pumpAndSettle();
        await capture(tester, 'intro${i}_$name');
        expect(done, isFalse);
      }
      await tester.tap(find.byType(FilledButton));
      expect(done, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
