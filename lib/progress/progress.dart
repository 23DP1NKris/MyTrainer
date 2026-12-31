// Progress statistics (IZ-04). Everything is worked out from the data on the
// phone, so it also works offline.
import '../data/app_data.dart';
import '../data/tables.dart';
import '../nutrition/nutrition.dart';
import '../profile/profile.dart';
import '../training/training.dart';

/// 8.3.
enum StatPeriod {
  week(7),
  month(30),
  quarter(90),
  year(365);

  const StatPeriod(this.days);
  final int days;
}

typedef Point = (DateTime, double);

class NutritionStats {
  const NutritionStats(this.average, this.loggedDays, this.onTarget);

  /// Average of the days that have entries.
  final Nutrients average;
  final int loggedDays;

  /// Days within ±10 % of that day's energy goal.
  final int onTarget;
}

DateTime mondayOf(DateTime d) => addDays(dayOnly(d), 1 - d.weekday);

extension Progress on AppData {
  DateTime periodStart(StatPeriod p) => addDays(today, 1 - p.days);

  List<Point> allWeights() => [
        for (final r in rows(T.weight))
          (DateTime.parse(r['measured_on'] as String), (r['weight_kg'] as num).toDouble())
      ]..sort((a, b) => a.$1.compareTo(b.$1));

  List<Point> weights(StatPeriod p) =>
      allWeights().where((w) => !w.$1.isBefore(periodStart(p))).toList();

  /// FP-46: one value a day, a second one replaces the first.
  Future<void> saveWeight(double kg, DateTime day) {
    final key = dbDate(day);
    return put(T.weight, [
      {'id': rowIncludingDeleted(T.weight, key)?['id'] ?? newId(), 'measured_on': key, 'weight_kg': kg}
    ]);
  }

  /// Σ(weight × reps) of each week that touches the period, empty weeks too.
  List<Point> weeklyVolume(StatPeriod p) {
    final byWorkout = <String, double>{};
    for (final s in rows(T.sets)) {
      if (s['completed'] != true) continue;
      byWorkout.update(s['workout_id'] as String, (v) => v + SetResult.fromRow(s).volume,
          ifAbsent: () => SetResult.fromRow(s).volume);
    }
    final weeks = <DateTime, double>{};
    for (var m = mondayOf(periodStart(p)); !m.isAfter(today); m = addDays(m, 7)) {
      weeks[m] = 0;
    }
    for (final w in workoutHistory()) {
      final m = mondayOf(startOf(w));
      if (weeks.containsKey(m)) weeks[m] = weeks[m]! + (byWorkout[w['id']] ?? 0);
    }
    return [for (final e in weeks.entries) (e.key, e.value)];
  }

  /// Weighted exercises the user has done, the most frequent first.
  List<Exercise> trainedExercises() {
    final workouts = <String, Set<String>>{};
    for (final s in rows(T.sets)) {
      if (s['completed'] == true) {
        (workouts[s['exercise_id'] as String] ??= {}).add(s['workout_id'] as String);
      }
    }
    final ids = workouts.keys.toList()
      ..sort((a, b) => workouts[b]!.length.compareTo(workouts[a]!.length));
    return [for (final id in ids) ?exercise(id)].where((e) => e.weighted).toList();
  }

  /// Best 1RM of each day the exercise was done.
  List<Point> oneRepMaxes(String exerciseId, StatPeriod p) {
    final best = <DateTime, double>{};
    for (final (w, sets) in exerciseHistory(exerciseId)) {
      final day = dayOnly(startOf(w));
      if (day.isBefore(periodStart(p))) continue;
      final v = bestOneRepMax(sets);
      if (v > (best[day] ?? 0)) best[day] = v;
    }
    return [for (final e in best.entries) (e.key, e.value)]..sort((a, b) => a.$1.compareTo(b.$1));
  }

  NutritionStats nutritionStats(StatPeriod p) => foodStats(periodStart(p), today);

  NutritionStats foodStats(DateTime first, DateTime last) {
    final from = dbDate(first);
    final to = dbDate(last);
    final days = <String, Nutrients>{};
    for (final r in rows(T.food)) {
      final d = r['entry_date'] as String;
      if (d.compareTo(from) < 0 || d.compareTo(to) > 0) continue;
      days[d] = (days[d] ?? Nutrients.zero) + Nutrients.ofEntry(r);
    }
    if (days.isEmpty) return const NutritionStats(Nutrients.zero, 0, 0);
    var sum = Nutrients.zero;
    var onTarget = 0;
    for (final e in days.entries) {
      sum += e.value;
      final goal = goalsOn(DateTime.parse(e.key))?.kcal;
      if (goal != null && e.value.kcal >= goal * 0.9 && e.value.kcal <= goal * 1.1) onTarget++;
    }
    final n = days.length;
    return NutritionStats(
        Nutrients(sum.kcal / n, sum.protein / n, sum.carbs / n, sum.fat / n), n, onTarget);
  }
}
