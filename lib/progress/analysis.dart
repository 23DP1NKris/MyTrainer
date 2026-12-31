// The training analysis of the Premium plan: how the work is spread over the
// muscles and where strength grows. Worked out on the phone from the user's
// own workouts, so it also works offline.
import '../data/app_data.dart';
import '../data/tables.dart';
import '../nutrition/nutrition.dart';
import '../training/training.dart';
import 'progress.dart';

/// Average sets a week in the last four weeks and in the four before them.
typedef MuscleLoad = ({MuscleGroup muscle, double now, double before});

/// 1RM of the first and the latest training day of the period.
typedef Gain = ({String exercise, double from, double to});

typedef BestSet = ({String exercise, SetResult set, DateTime day});

extension Analysis on AppData {
  static const _weeks = 4;

  List<MuscleLoad> muscleLoads() {
    final now = <MuscleGroup, int>{}, before = <MuscleGroup, int>{};
    final start = addDays(today, 1 - _weeks * 7), earlier = addDays(start, -_weeks * 7);
    final days = {for (final w in workoutHistory()) w['id'] as String: dayOnly(startOf(w))};
    for (final s in rows(T.sets)) {
      final day = days[s['workout_id']];
      final muscle = exercise(s['exercise_id'] as String)?.muscle;
      if (s['completed'] != true || day == null || muscle == null || day.isBefore(earlier)) continue;
      (day.isBefore(start) ? before : now).update(muscle, (n) => n + 1, ifAbsent: () => 1);
    }
    return [
      for (final m in MuscleGroup.values)
        // Whole-body exercises are shown only when there are some.
        if (m != MuscleGroup.fullBody || now[m] != null || before[m] != null)
          (muscle: m, now: (now[m] ?? 0) / _weeks, before: (before[m] ?? 0) / _weeks)
    ];
  }

  /// Exercises done on at least two days, the biggest change first.
  List<Gain> gains() => [
        for (final e in trainedExercises())
          if (oneRepMaxes(e.id, StatPeriod.quarter) case [final first, ..., final last])
            (exercise: e.name, from: first.$2, to: last.$2)
      ]..sort((a, b) => (b.to - b.from).compareTo(a.to - a.from));

  /// The set with the highest 1RM of each exercise, the most trained first.
  List<BestSet> bestSets() => [
        for (final e in trainedExercises())
          if ([
            for (final (w, sets) in exerciseHistory(e.id))
              for (final s in sets) (exercise: e.name, set: s, day: startOf(w))
          ] case final all when all.isNotEmpty)
            all.reduce((a, b) => bestOneRepMax([b.set]) > bestOneRepMax([a.set]) ? b : a)
      ];
}
