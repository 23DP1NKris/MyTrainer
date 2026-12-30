// "80 kilos, 8 reps" as a set of a workout.
import 'spoken_words.dart';

class SpokenSet {
  const SpokenSet({this.weight, required this.reps, this.sets = 1, this.rpe});

  /// Null when only the repetitions were said.
  final double? weight;
  final int reps;
  final int sets;
  final int? rpe;

  @override
  String toString() => '$sets × $weight kg × $reps, $rpe';
}

final _kilos = RegExp(r'^(kg|kilo|кг|кило)');
final _pounds = RegExp(r'^(lb|lbs|pound|marcin|фунт)');
final _reps = RegExp(r'^(rep|times$|atkart|reiz|повтор|раз)');
final _sets = RegExp(r'^(sets?$|serij|pieej|piegaj|подход|сет)');
final _rpe = RegExp(r'^(rpe|рпе)$');

/// Words that say what the next number is.
final _beforeWeight = RegExp(r'^(at|with|ar|с|при|svars|weight|вес)$');
final _beforeReps = RegExp(r'^(of|for|by|pa|по|на|x|х|×|\*)$');

/// Null when the text doesn't hold a set, or a value is impossible.
SpokenSet? spokenSet(String text, {bool weighted = true}) {
  final parts = spokenParts(text);
  double? weight, reps, sets, rpe;
  final free = <(double, String)>[];
  for (var i = 0; i < parts.length; i++) {
    final n = parts[i];
    if (n is! double) continue;
    final before = i > 0 && parts[i - 1] is String ? parts[i - 1] as String : '';
    final after = i + 1 < parts.length && parts[i + 1] is String ? parts[i + 1] as String : '';
    if (_rpe.hasMatch(before)) {
      rpe ??= n;
    } else if (_kilos.hasMatch(after)) {
      weight ??= n;
    } else if (_pounds.hasMatch(after)) {
      weight ??= (n * 0.45359237 * 4).round() / 4;
    } else if (_reps.hasMatch(after)) {
      reps ??= n;
    } else if (_sets.hasMatch(after)) {
      sets ??= n;
    } else if (_sets.hasMatch(before)) {
      // "Set 2" is only its number.
    } else {
      free.add((n, before));
    }
  }
  for (final (n, before) in [...free]) {
    if (weight == null && _beforeWeight.hasMatch(before)) {
      weight = n;
    } else if (reps == null && _beforeReps.hasMatch(before)) {
      reps = n;
    } else {
      continue;
    }
    free.remove((n, before));
  }
  // The usual order is weight and then repetitions.
  if (free.isNotEmpty && weight == null && (reps != null || free.length > 1)) {
    weight = free.removeAt(0).$1;
  }
  if (free.isNotEmpty && reps == null && (weight != null || !weighted)) {
    reps = free.removeAt(0).$1;
  }
  if (free.isNotEmpty || reps == null) return null;
  bool whole(double? v, int max) => v == null || v == v.roundToDouble() && v >= 1 && v <= max;
  if (!whole(reps, 100) || !whole(sets, 10) || !whole(rpe, 10)) return null;
  // The same rule as for a typed weight: up to 500 kg in steps of 0.25.
  if (weight != null && (weight > 500 || weight * 4 != (weight * 4).roundToDouble())) return null;
  return SpokenSet(
      weight: weight, reps: reps.round(), sets: sets?.round() ?? 1, rpe: rpe?.round());
}
