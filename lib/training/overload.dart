// The progressive overload plan of Premium. It goes on from the suggestion for
// the next workout (table 3.2) that everybody gets, by the same rules, so the
// two never disagree.
import 'dart:math' as math;

import '../data/app_data.dart';
import '../progress/progress.dart';
import 'training.dart';

enum OverloadAdvice { up, grow, stalled, stalledKeep, lighter }

class OverloadPlan {
  const OverloadPlan(this.exercise, this.advice, this.sets, this.steps);
  final String exercise;
  final OverloadAdvice advice;
  final int sets;

  /// The next workouts when every set succeeds.
  final List<Recommendation> steps;
}

const overloadSteps = 4;
const _mostSets = 5;

/// True when none of the three latest workouts beat the ones before them.
/// [best] holds the highest 1RM of each workout, the newest first.
bool isStalled(List<double> best) =>
    best.length >= 4 &&
    best.take(3).reduce(math.max) <= best.skip(3).reduce(math.max) + 1e-9;

extension Overload on AppData {
  List<OverloadPlan> overloadPlans() => [
        for (final e in trainedExercises())
          ?_overload(e)
      ];

  OverloadPlan? _overload(Exercise e) {
    final h = exerciseHistory(e.id);
    final first = nextStep(e.id);
    if (first == null) return null;
    final range = plannedFor(e.id);
    final done = range?.sets ?? h.first.$2.length;
    // Older workouts than the last eight say little about now.
    final stalled = isStalled([for (final (_, sets) in h.take(8)) bestOneRepMax(sets)]);
    final advice = switch (first.change) {
      LoadChange.up => OverloadAdvice.up,
      LoadChange.down => OverloadAdvice.lighter,
      LoadChange.same when stalled =>
        done < _mostSets ? OverloadAdvice.stalled : OverloadAdvice.stalledKeep,
      LoadChange.same => OverloadAdvice.grow,
    };
    final sets = advice == OverloadAdvice.stalled ? done + 1 : done;
    final steps = [first];
    while (steps.length < overloadSteps) {
      steps.add(recommend(
        last: List.filled(sets, SetResult(steps.last.weight, steps.last.reps)),
        plannedSets: sets,
        repsMin: range?.repsMin ?? PlannedExercise.defaultMin,
        repsMax: range?.repsMax ?? PlannedExercise.defaultMax,
        step: e.step,
      ));
    }
    return OverloadPlan(e.name, advice, sets, steps);
  }
}
