// A whole workout as text: "bench press 3x8 80 kg, squats 5x5 at 100". Read on
// the phone, without the AI; what stays unclear is left empty for the user.
import 'dart:math' as math;

import 'spoken_words.dart';

class WrittenSet {
  WrittenSet({this.weight, this.reps, this.rpe});
  double? weight;
  int? reps;
  int? rpe;

  @override
  String toString() =>
      '${weight?.toString().replaceAll(RegExp(r'\.0$'), '') ?? '?'}x${reps ?? '?'}${rpe == null ? '' : '@$rpe'}';
}

class WrittenExercise {
  WrittenExercise(this.name, this.sets);

  /// The words before or after the numbers.
  final String name;
  final List<WrittenSet> sets;

  @override
  String toString() => '$name: ${sets.join(' ')}';
}

final _kilos = RegExp(r'^(kg|kilo|кг|кило)');
final _pounds = RegExp(r'^(lb|lbs|pounds?|marcin.*|фунт.*)$');
final _reps = RegExp(r'^(reps?|repetitions?|times|atk|atkart.*|reiz.*|повтор.*|раз|раза)$');
final _sets = RegExp(r'^(sets?|serij.*|pieej.*|piegaj.*|подход.*|сет.*)$');
final _rpe = RegExp(r'^(rpe|рпе)$');
final _times = RegExp(r'^(x|х|×|\*|pa|по|by|for|на)$');
final _at = RegExp(r'^(at|with|ar|с|со|weight|svar.*|вес.*)$');
const _filler = {
  'of', 'at', 'with', 'by', 'for', 'and', 'then', 'the', 'each', 'i', 'did', 'my', 'a', 'to', 'all', //
  'workout', 'today', 'un', 'ar', 'pa', 'tad', 'pec', 'tam', 'es', 'uztaisiju', 'taisiju', 'izdariju',
  'katra', 'katru', 'visas', 'sodien', 'и', 'с', 'со', 'по', 'на', 'потом', 'затем', 'я', 'сделал',
  'сделала', 'сегодня', 'каждый', 'x', 'х', '×', '*', 'sec', 'seconds', 'sek', 'sekundes', 'сек',
  'секунд',
};

bool _isData(String w) =>
    [_kilos, _pounds, _reps, _sets, _rpe, _times, _at].any((r) => r.hasMatch(w));

/// The exercises in order. [weighted] tells by its name whether an exercise
/// uses a weight; "3x8" and "80x8" differ by that and by their size.
List<WrittenExercise> writtenWorkout(String text, {required bool Function(String name) weighted}) {
  const x = r'\s*[x×х*]\s*';
  final parts = spokenParts(text
      .replaceAll('\n', ', ')
      // "8/8/6" and "8,8,6" are repetitions; "80x8,75x8" are two sets.
      .replaceAll(RegExp(r'(?<=\d)\s*/\s*(?=\d)'), ', ')
      .replaceAllMapped(RegExp(r'\d+(?:,\d+){2,}'), (m) => m[0]!.replaceAll(',', ', '))
      .replaceAllMapped(
          RegExp('($x\\d+),(?=\\d+(?:[.,]\\d+)?\\s*(?:kg|кг)?$x)', caseSensitive: false),
          (m) => '${m[1]}, ')
      .replaceAllMapped(RegExp('(kg|кг)(?=[x×х*]\\s*\\d)', caseSensitive: false), (m) => '${m[1]} '));

  // One list of parts for each comma, given to the exercise it is about.
  final found = <(String, List<List<Object>>)>[];
  var group = <Object>[];
  var named = false; // the clause already has its exercise
  void close() {
    if (group.any((p) => p is double) && found.isNotEmpty) found.last.$2.add(group);
    group = [];
  }

  for (var i = 0; i < parts.length;) {
    if (parts[i] == ',') {
      // "3 sets, bench press": the numbers wait for the first exercise.
      if (found.isNotEmpty) {
        close();
        named = false;
      }
      i++;
      continue;
    }
    if (parts[i] is double) {
      group.add(parts[i++]);
      continue;
    }
    final run = <String>[];
    while (i < parts.length && parts[i] is String && parts[i] != ',') {
      run.add(parts[i++] as String);
    }
    bool plain(String w) => _isData(w) || _filler.contains(w);
    final from = run.indexWhere((w) => !plain(w));
    if (from < 0) {
      group.addAll(run);
      continue;
    }
    final to = run.lastIndexWhere((w) => !plain(w));
    group.addAll(run.take(from));
    // Numbers before the first name of a clause are its own.
    if (named) close();
    found.add((run.sublist(from, to + 1).join(' '), []));
    named = true;
    group.addAll(run.skip(to + 1));
  }
  close();

  return [
    for (final (name, groups) in found)
      if (groups.isNotEmpty) WrittenExercise(name, _setsOf(groups, weighted(name)))
  ];
}

List<WrittenSet> _setsOf(List<List<Object>> groups, bool weighted) {
  final out = <WrittenSet>[];
  double? weight;
  int? waiting; // "3 sets" before the repetitions are known
  for (final g in groups) {
    final r = _read(g, weighted, weight);
    if (r.weight != null) {
      // "3x8, 80 kg": the weight belongs to the sets before it.
      if (r.reps.isEmpty) {
        for (final s in out) {
          s.weight ??= r.weight;
        }
      }
      weight = r.weight;
    }
    if (r.reps.isEmpty) {
      waiting = r.sets ?? waiting;
      if (r.rpe != null) {
        for (final s in out) {
          s.rpe ??= r.rpe;
        }
      }
      continue;
    }
    final times = r.sets ?? waiting ?? 1;
    waiting = null;
    for (final reps in r.reps) {
      for (var i = 0; i < math.min(times, 20); i++) {
        out.add(WrittenSet(weight: r.weight ?? weight, reps: reps, rpe: r.rpe));
      }
    }
  }
  if (out.isEmpty) {
    for (var i = 0; i < math.min(waiting ?? 1, 20); i++) {
      out.add(WrittenSet(weight: weight));
    }
  }
  for (final s in out) {
    final w = s.weight;
    if (w == null) {
      if (!weighted) s.weight = 0;
    } else if (w > 500 || w * 4 != (w * 4).roundToDouble()) {
      s.weight = null;
    }
    if ((s.reps ?? 1) < 1 || (s.reps ?? 1) > 100) s.reps = null;
    if ((s.rpe ?? 1) < 1 || (s.rpe ?? 1) > 10) s.rpe = null;
  }
  return out.take(30).toList();
}

class _Group {
  double? weight;
  int? sets;
  int? rpe;
  List<int> reps = [];
}

_Group _read(List<Object> g, bool weighted, double? carried) {
  final r = _Group();
  // Numbers joined by "x" stay together; the others stand alone.
  final chains = <List<double>>[];
  String word(int i) => i >= 0 && i < g.length && g[i] is String ? g[i] as String : '';
  bool joined = false;
  for (var i = 0; i < g.length; i++) {
    final n = g[i];
    if (n is! double) {
      if (!_times.hasMatch(n as String)) joined = false;
      continue;
    }
    final before = word(i - 1), after = word(i + 1);
    final whole = n == n.roundToDouble();
    if (_rpe.hasMatch(before)) {
      r.rpe = n.round();
      joined = false;
    } else if (_kilos.hasMatch(after) || _pounds.hasMatch(after)) {
      r.weight = _pounds.hasMatch(after) ? (n * 0.45359237 * 4).round() / 4 : n;
      // "3 x 8 x 80 kg" and "80 kg x 8" go on past the unit.
      joined = _times.hasMatch(word(i + 2));
      if (joined) chains.add([]);
    } else if (_sets.hasMatch(after) && whole) {
      r.sets = n.round();
      joined = false;
    } else if (_reps.hasMatch(after) && whole) {
      if (joined && chains.last.length == 1 && chains.last.single <= 10) {
        r.sets ??= chains.removeLast().single.round();
      }
      r.reps.add(n.round());
      joined = false;
    } else if (_sets.hasMatch(before)) {
      // "Set 2" is only its number, but "sets of 8" has a word between.
      joined = false;
    } else if (_at.hasMatch(before) && r.weight == null && !joined) {
      r.weight = n;
      joined = _times.hasMatch(after);
      if (joined) chains.add([]);
    } else {
      if (joined && chains.isNotEmpty) {
        chains.last.add(n);
      } else {
        chains.add([n]);
      }
      joined = _times.hasMatch(after);
    }
  }
  chains.removeWhere((c) => c.isEmpty);

  final alone = <double>[];
  for (final c in chains) {
    if (c.length >= 3) {
      // 3x8x80 or 80x8x3.
      final setsFirst = c[0] <= 10 && c[0] == c[0].roundToDouble();
      r.sets ??= (setsFirst ? c[0] : c[2]).round();
      r.reps.add(c[1].round());
      r.weight ??= setsFirst ? c[2] : c[0];
    } else if (c.length == 2) {
      final (a, b) = (c[0], c[1]);
      if (r.weight != null || !weighted) {
        r.sets ??= a.round();
        r.reps.add(b.round());
      } else if (a > 10 || a != a.roundToDouble()) {
        r.weight = a;
        r.reps.add(b.round());
      } else if (b > 30) {
        r.weight = b;
        r.reps.add(a.round());
      } else {
        r.sets ??= a.round();
        r.reps.add(b.round());
      }
    } else {
      alone.add(c.single);
    }
  }
  if (alone.isNotEmpty && weighted && r.weight == null) {
    final first = alone.first;
    final heavy = first > 30 || first != first.roundToDouble();
    // The usual order is weight and then repetitions.
    if (heavy || r.reps.isNotEmpty || carried == null && alone.length > 1) {
      r.weight = alone.removeAt(0);
    }
  }
  r.reps.addAll(alone.map((n) => n.round()));
  return r;
}
