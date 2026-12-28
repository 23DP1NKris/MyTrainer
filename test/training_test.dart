import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/training/training.dart';

import 'support/sample.dart';

Recommendation rec(List<SetResult> last, [List<SetResult>? previous]) => recommend(
    last: last, previous: previous, plannedSets: 3, repsMin: 8, repsMax: 10, step: 2.5);

List<SetResult> sets(double w, List<int> reps, [int? rpe]) =>
    [for (final r in reps) SetResult(w, r, rpe)];

void main() {
  test('all sets at the top of the range: more weight (table 3.2 example)', () {
    final r = rec(sets(60, [10, 10, 10]));
    expect([r.weight, r.reps, r.label], [62.5, 8, '+2,5 kg']);
  });

  test('RPE above 9 or a missing set holds the weight', () {
    expect(rec(sets(60, [10, 10, 10], 10)).change, LoadChange.same);
    expect(rec(sets(60, [10, 10, 10], 9)).change, LoadChange.up);
    final r = rec(sets(60, [10, 10]));
    expect([r.weight, r.reps, r.label], [60, 10, 'bez izmaiņām']);
  });

  test('below the range twice in a row: 90 %, down to 0.25 kg', () {
    final r = rec(sets(62.5, [8, 7, 6]), sets(62.5, [8, 8, 7]));
    expect([r.weight, r.reps, r.label], [56.25, 8, '−10 %']);
    expect(rec(sets(100, [7]), sets(100, [7])).weight, 90);
    expect(rec(sets(62.5, [8, 7, 6]), sets(62.5, [8, 8, 8])).change, LoadChange.same);
    expect(rec(sets(62.5, [8, 7, 6])).change, LoadChange.same);
  });

  test('otherwise one more repetition inside the range', () {
    expect(rec(sets(60, [9, 8, 8])).reps, 9);
    expect(rec(sets(60, [10, 10, 9])).reps, 10);
    expect(rec(sets(60, [5, 5, 5])).reps, 8);
  });

  test('1RM and volume', () {
    expect(oneRepMax(60, 10), 80);
    expect(volumeOf(sets(60, [10, 10])), 1200);
  });

  test('set weight in steps of 0.25', () {
    expect(parseSetWeight('62,5'), 62.5);
    expect(parseSetWeight('0'), 0);
    expect(parseSetWeight('62,3'), isNull);
    expect(parseSetWeight('500,25'), isNull);
  });

  group('workout', () {
    late AppData d;
    setUp(() async {
      d = await emptyData();
      await addCatalog(d);
    });

    Future<WorkoutSummary> train(double weight, List<int> reps) async {
      final w = await d.startWorkout(d.program('p1'));
      final e = w.exercises.first;
      for (final (i, s) in e.sets.indexed) {
        s
          ..weight = weight
          ..reps = reps[i]
          ..done = true;
      }
      return d.finishWorkout(w);
    }

    test('fills in the recommendation next time and reports records', () async {
      final first = await train(60, [10, 10, 10]);
      expect(first.sets, 3);
      expect(first.volume, 1800);
      expect(first.records, isEmpty);
      expect(d.active, isNull);
      final next = await d.startWorkout(d.program('p1'));
      expect(next.exercises.first.sets.first.weight, 62.5);
      expect(next.exercises.first.sets.first.reps, 8);
      await d.setActiveWorkout(null);
      final second = await train(62.5, [9, 9, 9]);
      expect(second.records.single.before, 80);
      expect(second.records.single.after, 81.25);
    });

    test('an unfinished workout is restored', () async {
      final w = await d.startWorkout(d.program('p1'));
      w.exercises.first.sets.first
        ..weight = 40
        ..done = true;
      await d.saveActive(w);
      final again = AppData(userId: 'u1', store: d.store);
      await again.open();
      expect(again.active!.exercises.first.sets.first.done, isTrue);
      expect(again.active!.startedAt.isAtSameMomentAs(w.startedAt), isTrue);
    });

    test('correcting a set updates the recommendation (FP-41)', () async {
      await train(60, [10, 10, 10]);
      final w = d.workoutHistory().single;
      expect(d.canEdit(w), isTrue);
      await d.changeSet(d.setsOf(w['id'] as String).last, const SetResult(60, 8));
      expect(d.recommendation('bench')!['change_label'], 'bez izmaiņām');
      for (final s in d.setsOf(w['id'] as String)) {
        await d.deleteSet(s);
      }
      expect(d.workoutHistory(), isEmpty);
      expect(d.recommendation('bench'), isNull);
    });

    test('bodyweight exercises get no recommendation', () async {
      final w = await d.startWorkout(null);
      w.exercises.add(d.newActiveExercise('pullup'));
      w.exercises.first.sets.first.done = true;
      await d.finishWorkout(w);
      expect(d.rows(T.recommendations), isEmpty);
    });
  });
}
