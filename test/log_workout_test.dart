import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/common/sounds.dart';
import 'package:mytrainer/premium/ad_slot.dart';
import 'package:mytrainer/premium/premium_page.dart';
import 'package:mytrainer/premium/subscription_page.dart';
import 'package:mytrainer/profile/profile.dart';
import 'package:mytrainer/profile/profile_controller.dart';
import 'package:mytrainer/profile/profile_repository.dart';
import 'package:mytrainer/training/exercise_words.dart';
import 'package:mytrainer/training/log_workout_page.dart';
import 'package:mytrainer/training/programs_page.dart';
import 'package:mytrainer/training/summary_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/training/training_page.dart';

import 'support/render.dart';
import 'support/sample.dart';

ProfileData _withPlan(DateTime? until) => ProfileData(
    profile: sampleProfile.profile,
    email: sampleProfile.email,
    weightKg: 80,
    goals: sampleProfile.goals,
    premiumSince: until == null ? null : DateTime(2026, 12, 31),
    premiumUntil: until);

class _Plans extends ProfileRepository {
  DateTime? until;
  @override
  Future<PlanLimits> planLimits() async => const PlanLimits(photos: 4);
  @override
  Future<(int, int)> photosToday() async => (1, until == null ? 4 : 30);
  @override
  Future<void> setDemoPremium(bool on) async =>
      until = on ? DateTime.now().add(const Duration(days: 30)) : null;
  @override
  Future<ProfileData> load() async => _withPlan(until);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('a workout is written down as text, corrected and saved', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    // A workout that is being done now stays as it is.
    final open = await d.startWorkout(d.program('p1'));
    await show(tester, 'log_empty', app(const LogWorkoutPage(), d), size: const Size(392, 1100));
    await tester.enterText(
        find.byType(TextField).first, 'spiešana guļus 3x8 80 kg, pull-ups 10, 8\ndeadlift 100x5');
    await tester.pump();
    await tester.tap(find.text('Nolasīt tekstu'));
    await tester.pumpAndSettle();
    await capture(tester, 'log_read');
    expect(find.text('1. Spiešana guļus'), findsOneWidget);
    expect(find.text('2. Pievilkšanās'), findsOneWidget);
    expect(find.text('“deadlift”'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);

    // The unknown exercise has to be chosen or removed first.
    Future<void> save() async {
      await tester.ensureVisible(find.text('Saglabāt treniņu'));
      await tester.tap(find.text('Saglabāt treniņu'));
      await tester.pumpAndSettle();
    }

    await save();
    expect(find.byType(SummaryPage), findsNothing);
    await tester.ensureVisible(find.text('“deadlift”'));
    await tester.tap(find.text('“deadlift”'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pietupieni'));
    await tester.pumpAndSettle();
    await save();
    expect(find.byType(SummaryPage), findsOneWidget);

    final w = d.workoutHistory().first;
    expect(DateTime.parse(w['ended_at'] as String).difference(DateTime.parse(w['started_at'] as String)),
        const Duration(minutes: 60));
    expect(dayOnly(startOf(w)), d.today);
    expect([for (final s in d.setsOf(w['id'] as String)) '${s['exercise_id']} ${s['weight_kg']}x${s['reps']}'], [
      'bench 80.0x8', 'bench 80.0x8', 'bench 80.0x8', //
      'pullup 0.0x10', 'pullup 0.0x8', 'squat 100.0x5',
    ]);
    expect(d.active!.id, open.id);
  });

  testWidgets('a workout is written down by hand', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await show(tester, 'log_hand', app(const LogWorkoutPage(), d), size: const Size(392, 1100));
    await tester.tap(find.text('Pievienot vingrinājumu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pietupieni'));
    await tester.pumpAndSettle();
    // A missing weight is pointed out.
    await tester.ensureVisible(find.text('Saglabāt treniņu'));
    await tester.tap(find.text('Saglabāt treniņu'));
    await tester.pumpAndSettle();
    expect(find.byType(SummaryPage), findsNothing);
    expect(find.textContaining('Svars'), findsWidgets);
    // 0: the text, then weight and repetitions of each set.
    for (final n in [1, 3, 5]) {
      await tester.enterText(find.byType(TextField).at(n), '60');
    }
    await tester.pump();
    await tester.ensureVisible(find.text('Saglabāt treniņu'));
    await tester.tap(find.text('Saglabāt treniņu'));
    await tester.pumpAndSettle();
    expect(find.byType(SummaryPage), findsOneWidget);
    expect(d.setsOf(d.workoutHistory().first['id'] as String), hasLength(3));
  });

  test('the exercise search knows other languages and gym names', () async {
    final d = await sampleData();
    await addCatalog(d);
    for (final (typed, id) in [('присед', 'squat'), ('Bench', 'bench'), ('pullup', 'pullup'), ('ietup', 'squat')]) {
      expect([for (final e in d.findExercises(typed, null, null, otherNames)) e.id], [id], reason: typed);
    }
  });

  testWidgets('programs have their own screen', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await show(tester, 'training_new', app(const Scaffold(body: TrainingPage()), d));
    expect(find.text('Augšējā ķermeņa daļa'), findsNothing);
    await tester.tap(find.text('Programmas'));
    await tester.pumpAndSettle();
    await capture(tester, 'programs');
    expect(find.byType(ProgramsPage), findsOneWidget);
    expect(find.text('Augšējā ķermeņa daļa'), findsOneWidget);
  });

  testWidgets('Premium starts, removes the ads and ends', (tester) async {
    final d = await sampleData();
    final profile = ProfileController(_Plans())..data = _withPlan(null);
    await show(tester, 'premium_free',
        app(const Scaffold(body: Column(children: [AdSlot()])), d, controller: profile));
    expect(find.text('Reklāma'), findsOneWidget);
    await tester.tap(find.text('Noņemt reklāmas'));
    await tester.pumpAndSettle();
    await capture(tester, 'premium_page');
    expect((sounds as SilentSounds).played, 1);
    expect(find.text('9,99 €'), findsOneWidget);
    // Both plans side by side, with the administrator's limit for free ones.
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await capture(tester, 'premium_page_table');
    expect(find.text('4'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    await tester.tap(find.text('Izmēģināt Premium (demo)'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.textContaining('Derīgs līdz'), findsOneWidget);
    await capture(tester, 'premium_on');
    await tester.tap(find.text('Pārvaldīt abonementu'));
    await tester.pumpAndSettle();
    await capture(tester, 'subscription');
    expect(find.text('1 / 30'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Reklāma'), findsNothing);

    // Cancelling asks first and brings the free plan back.
    await tester.pumpWidget(app(const SubscriptionPage(), d, controller: profile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atcelt abonementu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atcelt abonementu').last);
    await tester.pumpAndSettle();
    expect(find.text('Bezmaksas'), findsOneWidget);
    expect(find.text('1 / 4'), findsOneWidget);
    expect(profile.data!.premium, isFalse);
  });

  testWidgets('an own program is made, used, changed and deleted', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await show(tester, 'programs_own_none', app(const ProgramsPage(), d));
    await tester.tap(find.text('Izveidot programmu'));
    await tester.pumpAndSettle();
    // Nothing is saved without a name and exercises.
    await tester.tap(find.text('Saglabāt'));
    await tester.pumpAndSettle();
    expect(d.ownPrograms(), isEmpty);
    await tester.enterText(find.byType(TextFormField).first, 'Pirmdienas spēks');
    for (final e in ['Pietupieni', 'Spiešana guļus']) {
      await tester.ensureVisible(find.text('Pievienot vingrinājumu'));
      await tester.tap(find.text('Pievienot vingrinājumu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(e));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextFormField).at(1), '5');
    await capture(tester, 'own_program_form');
    await tester.ensureVisible(find.text('Saglabāt'));
    await tester.tap(find.text('Saglabāt'));
    await tester.pumpAndSettle();
    await capture(tester, 'programs_own');
    final p = d.ownPrograms().single;
    expect([p.name, p.own, for (final e in p.exercises) '${e.exerciseId} ${e.sets} ${e.repsMin}-${e.repsMax}'],
        ['Pirmdienas spēks', true, 'squat 5 8-12', 'bench 3 8-12']);

    // A workout by it keeps the program, in the column for own ones.
    final w = await d.startWorkout(p);
    expect(w.exercises.first.sets, hasLength(5));
    w.exercises.first.sets.first
      ..weight = 60
      ..reps = 8
      ..done = true;
    await d.finishWorkout(w);
    final row = d.workoutHistory().first;
    expect([row['program_id'], row['own_program_id']], [null, p.id]);
    expect(d.program(programIdOf(row))!.name, 'Pirmdienas spēks');

    await tester.tap(find.text('Pirmdienas spēks'));
    await tester.pumpAndSettle();
    await capture(tester, 'own_program');
    await tester.tap(find.text('Labot'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dzēst programmu'));
    await tester.tap(find.text('Dzēst programmu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dzēst'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramsPage), findsOneWidget);
    expect(find.text('Pirmdienas spēks'), findsNothing);
    expect(d.workoutHistory(), hasLength(1));
  });

  testWidgets('sample ads return when Premium ends', (tester) async {
    final d = await sampleData();
    final repo = _Plans()..until = DateTime.now().add(const Duration(days: 3));
    final profile = ProfileController(repo)..data = _withPlan(repo.until);
    await show(tester, 'ads_back',
        app(const Scaffold(body: Column(children: [AdSlot()])), d, controller: profile));
    expect(find.text('Reklāma'), findsNothing);
    await profile.setDemoPremium(false);
    await tester.pumpAndSettle();
    expect(find.text('Reklāma'), findsOneWidget);
  });

  test('a plan that is over is no longer Premium', () {
    expect(_withPlan(DateTime.now().subtract(const Duration(minutes: 1))).premium, isFalse);
    expect(_withPlan(DateTime.now().add(const Duration(minutes: 1))).premium, isTrue);
    expect(_withPlan(null).premium, isFalse);
  });
}
