// Training data and calculations: progressive overload (IZ-02, FP-43),
// 1RM and records (FP-44), history (FP-45).
import 'dart:math' as math;

import '../data/app_data.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../nutrition/nutrition.dart' show addDays, dayOnly, normalizeText;

enum MuscleGroup {
  chest('chest'),
  back('back'),
  shoulders('shoulders'),
  arms('arms'),
  legs('legs'),
  core('core'),
  fullBody('full_body');

  const MuscleGroup(this.db);
  final String db;
  static MuscleGroup of(Object? db) => values.firstWhere((m) => m.db == db, orElse: () => fullBody);
}

enum Difficulty {
  beginner,
  intermediate,
  advanced;

  static Difficulty of(Object? db) => values.asNameMap()[db] ?? beginner;
}

double _d(Object? v) => v is num ? v.toDouble() : double.parse('$v');
int _i(Object? v) => (v as num).toInt();

class Exercise {
  const Exercise(this.id, this.name, this.muscle, {required this.weighted, this.step = 2.5});
  final String id;
  final String name;
  final MuscleGroup muscle;
  final bool weighted;
  final double step;

  factory Exercise.fromRow(Rec r) => Exercise(
        r['id'] as String,
        r['name'] as String,
        MuscleGroup.of(r['muscle_group']),
        weighted: r['type'] == 'weighted',
        step: r['weight_step'] == null ? 2.5 : _d(r['weight_step']),
      );
}

/// An exercise as planned in a program: "3 × 8–10".
class PlannedExercise {
  const PlannedExercise(this.exerciseId, this.sets, this.repsMin, this.repsMax);
  final String exerciseId;
  final int sets;
  final int repsMin;
  final int repsMax;

  /// The range for exercises that aren't part of the program (table 3.2).
  static const defaultMin = 8, defaultMax = 12;
}

class Program {
  const Program(this.id, this.name, this.description, this.minutes, this.difficulty, this.exercises,
      {this.own = false});
  final String id;
  final String name;
  final String description;
  final int minutes;
  final Difficulty? difficulty;
  final List<PlannedExercise> exercises;

  /// Made by the user; without a level, and the length is only estimated.
  final bool own;
}

/// The server refuses more.
const maxOwnPrograms = 30;

/// The program a finished workout was done by, a built-in or an own one.
String? programIdOf(Rec workout) =>
    (workout['program_id'] ?? workout['own_program_id']) as String?;

class SetResult {
  const SetResult(this.weight, this.reps, [this.rpe]);
  final double weight;
  final int reps;
  final int? rpe;

  factory SetResult.fromRow(Rec r) =>
      SetResult(_d(r['weight_kg']), _i(r['reps']), r['rpe'] == null ? null : _i(r['rpe']));

  double get volume => weight * reps;
}

/// 1RM = weight × (1 + reps / 30).
double oneRepMax(double weight, int reps) => weight * (1 + reps / 30);

double volumeOf(Iterable<SetResult> sets) => sets.fold(0, (s, x) => s + x.volume);

double bestOneRepMax(Iterable<SetResult> sets) =>
    sets.fold(0, (s, x) => math.max(s, oneRepMax(x.weight, x.reps)));

enum LoadChange { up, same, down }

class Recommendation {
  const Recommendation(this.weight, this.reps, this.change, this.step);
  final double weight;
  final int reps;
  final LoadChange change;
  final double step;

  /// Kept in the database in the wording of table 3.2.
  String get label => switch (change) {
        LoadChange.up =>
          '+${step.toString().replaceAll('.', ',').replaceAll(RegExp(r',0$'), '')} kg',
        LoadChange.same => 'bez izmaiņām',
        LoadChange.down => '−10 %',
      };
}

/// Progressive overload, table 3.2. [last] and [previous] are the completed
/// sets of the two latest workouts with this exercise.
Recommendation recommend({
  required List<SetResult> last,
  List<SetResult>? previous,
  required int plannedSets,
  required int repsMin,
  required int repsMax,
  required double step,
}) {
  final weight = last.map((s) => s.weight).reduce(math.max);
  final allDone = last.length >= plannedSets &&
      last.every((s) => s.reps >= repsMax) &&
      last.every((s) => (s.rpe ?? 0) <= 9);
  if (allDone) {
    return Recommendation(math.min(500, weight + step), repsMin, LoadChange.up, step);
  }
  bool missed(List<SetResult> sets) => sets.any((s) => s.reps < repsMin);
  if (previous != null && previous.isNotEmpty && missed(last) && missed(previous)) {
    // 90 %, rounded down to 0.25 kg; the small term absorbs binary error.
    final lower = ((weight * 0.9 + 1e-9) * 4).floorToDouble() / 4;
    return Recommendation(lower, repsMin, LoadChange.down, step);
  }
  final reps = last.map((s) => s.reps).reduce(math.min);
  return Recommendation(
      weight, math.min(repsMax, math.max(repsMin, reps + 1)), LoadChange.same, step);
}

class ExerciseRecord {
  const ExerciseRecord(this.exercise, this.before, this.after);
  final Exercise exercise;
  final double before;
  final double after;
}

/// What the user sees after finishing (FP-44).
class WorkoutSummary {
  const WorkoutSummary(
      {required this.duration,
      required this.exercises,
      required this.sets,
      required this.volume,
      required this.records,
      required this.next});
  final Duration duration;
  final int exercises;
  final int sets;
  final double volume;
  final List<ExerciseRecord> records;
  final List<(Exercise, Rec)> next;
}

// ----------------------------------------------------------- unfinished workout

class ActiveSet {
  ActiveSet({required this.id, this.weight, this.reps, this.rpe, this.done = false});
  final String id;
  double? weight;
  int? reps;
  int? rpe;
  bool done;

  factory ActiveSet.fromJson(Rec j) => ActiveSet(
        id: j['id'] as String,
        weight: j['w'] == null ? null : _d(j['w']),
        reps: j['r'] as int?,
        rpe: j['rpe'] as int?,
        done: j['done'] as bool,
      );
  Rec toJson() => {'id': id, 'w': weight, 'r': reps, 'rpe': rpe, 'done': done};
}

class ActiveExercise {
  ActiveExercise(this.exerciseId, this.sets);
  final String exerciseId;
  final List<ActiveSet> sets;

  int get doneCount => sets.where((s) => s.done).length;
  bool get allDone => sets.isNotEmpty && doneCount == sets.length;
}

/// The workout being done now. It is saved on the phone after every change,
/// so it can be continued after the app was closed (table 3.17).
class ActiveWorkout {
  ActiveWorkout(
      {required this.id,
      required this.startedAt,
      this.programId,
      List<ActiveExercise>? exercises,
      this.notes = '',
      this.restUntil})
      : exercises = exercises ?? [];

  final String id;
  final DateTime startedAt;
  final String? programId;
  final List<ActiveExercise> exercises;
  String notes;
  DateTime? restUntil;

  factory ActiveWorkout.fromJson(Rec j) => ActiveWorkout(
        id: j['id'] as String,
        startedAt: DateTime.parse(j['started_at'] as String),
        programId: j['program_id'] as String?,
        notes: j['notes'] as String? ?? '',
        restUntil: j['rest_until'] == null ? null : DateTime.parse(j['rest_until'] as String),
        exercises: [
          for (final e in j['exercises'] as List)
            ActiveExercise(e['id'] as String,
                [for (final s in e['sets'] as List) ActiveSet.fromJson(s as Rec)])
        ],
      );

  Rec toJson() => {
        'id': id,
        'started_at': startedAt.toUtc().toIso8601String(),
        'program_id': programId,
        'notes': notes,
        'rest_until': restUntil?.toUtc().toIso8601String(),
        'exercises': [
          for (final e in exercises)
            {
              'id': e.exerciseId,
              'sets': [for (final s in e.sets) s.toJson()]
            }
        ],
      };
}

/// 0–500 kg in steps of 0.25 (5.3.).
double? parseSetWeight(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(t)) return null;
  final v = double.parse(t);
  return v > 500 || v * 4 != (v * 4).truncateToDouble() ? null : v;
}

// --------------------------------------------------------------- on the data

DateTime startOf(Rec workout) => DateTime.parse(workout['started_at'] as String).toLocal();

extension Training on AppData {
  Exercise? exercise(String id) {
    final r = row(T.exercises, id);
    return r == null ? null : Exercise.fromRow(r);
  }

  /// [shown] gives the name in the app's language and [others] the names in
  /// other languages and at the gym; the search finds them all.
  List<Exercise> findExercises(
      [String query = '',
      MuscleGroup? muscle,
      String Function(String name)? shown,
      Iterable<String> Function(String name)? others]) {
    String name(Exercise e) => normalizeText(shown?.call(e.name) ?? e.name);
    final q = normalizeText(query.trim());
    return rows(T.exercises)
        .map(Exercise.fromRow)
        .where((e) =>
            (muscle == null || e.muscle == muscle) &&
            (normalizeText(e.name).contains(q) ||
                name(e).contains(q) ||
                (others?.call(e.name) ?? const []).any((n) => normalizeText(n).contains(q))))
        .toList()
      ..sort((a, b) => name(a).compareTo(name(b)));
  }

  List<Program> programs([Difficulty? difficulty]) {
    final items = <String, List<Rec>>{};
    for (final r in rows(T.programExercises)) {
      (items[r['program_id'] as String] ??= []).add(r);
    }
    return [
      for (final r in rows(T.programs))
        if (difficulty == null || Difficulty.of(r['difficulty']) == difficulty)
          Program(
            r['id'] as String,
            r['name'] as String,
            r['description'] as String? ?? '',
            _i(r['duration_min']),
            Difficulty.of(r['difficulty']),
            [
              for (final e in (items[r['id']] ?? [])
                ..sort((a, b) => _i(a['position']).compareTo(_i(b['position']))))
                PlannedExercise(e['exercise_id'] as String, _i(e['sets']), _i(e['reps_min']),
                    _i(e['reps_max']))
            ],
          )
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  /// The user's own programs, the newest first.
  List<Program> ownPrograms() {
    final all = rows(T.ownPrograms).toList()
      ..sort((a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String));
    return [
      for (final r in all)
        () {
          final items = [
            for (final e in (r['exercises'] as List).cast<Map<String, dynamic>>())
              // An administrator may have removed an exercise since.
              if (exercise(e['exercise_id'] as String) != null)
                PlannedExercise(e['exercise_id'] as String, _i(e['sets']), _i(e['reps_min']),
                    _i(e['reps_max']))
          ];
          // About three minutes for a set with its rest, to the next five.
          final sets = items.fold(0, (s, e) => s + e.sets);
          return Program(r['id'] as String, r['name'] as String, '', (sets * 3 / 5).ceil() * 5,
              null, items,
              own: true);
        }()
    ];
  }

  Program? program(String? id) =>
      id == null ? null : [...programs(), ...ownPrograms()].where((p) => p.id == id).firstOrNull;

  /// Finished workouts, the newest first (FP-45).
  List<Rec> workoutHistory() => rows(T.workouts).where((w) => w['ended_at'] != null).toList()
    ..sort((a, b) => startOf(b).compareTo(startOf(a)));

  List<Rec> setsOf(String workoutId) =>
      rows(T.sets).where((s) => s['workout_id'] == workoutId && s['completed'] == true).toList()
        ..sort((a, b) => _i(a['set_number']).compareTo(_i(b['set_number'])));

  int workoutsInWeek(DateTime day) {
    final monday = addDays(day, 1 - day.weekday);
    final next = addDays(monday, 7);
    return workoutHistory()
        .where((w) => !startOf(w).isBefore(monday) && startOf(w).isBefore(next))
        .length;
  }

  /// Completed sets of [exerciseId] by workout, the newest workout first.
  List<(Rec, List<SetResult>)> exerciseHistory(String exerciseId) {
    final byWorkout = <String, List<Rec>>{};
    for (final s in rows(T.sets)) {
      if (s['exercise_id'] == exerciseId && s['completed'] == true) {
        (byWorkout[s['workout_id'] as String] ??= []).add(s);
      }
    }
    return [
      for (final w in workoutHistory())
        if (byWorkout[w['id']] != null)
          (
            w,
            (byWorkout[w['id']]!..sort((a, b) => _i(a['set_number']).compareTo(_i(b['set_number']))))
                .map(SetResult.fromRow)
                .toList()
          )
    ];
  }

  Rec? recommendation(String exerciseId) => row(T.recommendations, exerciseId);

  /// RPE is optional: its column is there only for those who turn it on.
  bool get showRpe => setting('show_rpe') == '1';
  Future<void> setShowRpe(bool on) => setSetting('show_rpe', on ? '1' : null);

  int restSeconds(int fromProfile) => int.tryParse(setting('rest_seconds') ?? '') ?? fromProfile;

  // ------------------------------------------------------------- the workout

  ActiveWorkout? get active {
    final j = activeWorkout;
    return j == null ? null : ActiveWorkout.fromJson(j);
  }

  Future<void> saveActive(ActiveWorkout w) => setActiveWorkout(w.toJson());

  /// FP-37: a workout by [program], or a free one.
  Future<ActiveWorkout> startWorkout(Program? program) async {
    final w = ActiveWorkout(id: newId(), startedAt: now(), programId: program?.id);
    for (final p in program?.exercises ?? const <PlannedExercise>[]) {
      w.exercises.add(newActiveExercise(p.exerciseId, p));
    }
    await saveActive(w);
    return w;
  }

  /// Sets filled with the recommendation, or with the last workout's values
  /// when there is none (FP-39).
  ActiveExercise newActiveExercise(String exerciseId, [PlannedExercise? plan]) {
    final rec = recommendation(exerciseId);
    final last = exerciseHistory(exerciseId).firstOrNull?.$2;
    final bodyweight = !(exercise(exerciseId)?.weighted ?? true);
    final count = plan?.sets ?? last?.length ?? 3;
    return ActiveExercise(exerciseId, [
      for (var i = 0; i < count; i++)
        ActiveSet(
          id: newId(),
          weight: rec != null
              ? _d(rec['recommended_weight'])
              : last?[math.min(i, last.length - 1)].weight ?? (bodyweight ? 0 : null),
          reps: rec != null
              ? _i(rec['recommended_reps'])
              : last?[math.min(i, last.length - 1)].reps ??
                  plan?.repsMin ??
                  PlannedExercise.defaultMin,
        )
    ]);
  }

  /// FP-42 – FP-44. The caller checks that at least one set is done (KĻ-09).
  /// With [endedAt] the workout is written down later, and one that is being
  /// done now stays open.
  Future<WorkoutSummary> finishWorkout(ActiveWorkout w, {DateTime? endedAt}) async {
    final end = endedAt ?? now();
    final trained = w.exercises.where((e) => e.doneCount > 0).toList();
    final before = {
      for (final e in trained)
        e.exerciseId: bestOneRepMax(exerciseHistory(e.exerciseId).expand((h) => h.$2))
    };
    final by = program(w.programId);
    await put(T.workouts, [
      {
        'id': w.id,
        'program_id': by == null || by.own ? null : by.id,
        'own_program_id': by != null && by.own ? by.id : null,
        'started_at': w.startedAt.toUtc().toIso8601String(),
        'ended_at': end.toUtc().toIso8601String(),
        'notes': w.notes.trim().isEmpty ? null : w.notes.trim(),
      }
    ]);
    var number = 0;
    await put(T.sets, [
      for (final e in trained)
        for (final s in e.sets.where((s) => s.done))
          {
            'id': s.id,
            'workout_id': w.id,
            'exercise_id': e.exerciseId,
            'set_number': ++number,
            'weight_kg': s.weight,
            'reps': s.reps,
            'rpe': s.rpe,
            'completed': true,
          }
    ]);
    if (endedAt == null) await setActiveWorkout(null);
    final records = <ExerciseRecord>[];
    final next = <(Exercise, Rec)>[];
    for (final e in trained) {
      await updateRecommendation(e.exerciseId);
      final x = exercise(e.exerciseId);
      if (x == null) continue;
      final best = bestOneRepMax(
          e.sets.where((s) => s.done).map((s) => SetResult(s.weight!, s.reps!)));
      final old = before[e.exerciseId]!;
      if (old > 0 && best > old + 1e-9) records.add(ExerciseRecord(x, old, best));
      final r = recommendation(e.exerciseId);
      if (x.weighted && r != null) next.add((x, r));
    }
    final done = [
      for (final e in trained)
        for (final s in e.sets.where((s) => s.done)) SetResult(s.weight!, s.reps!)
    ];
    return WorkoutSummary(
      duration: end.difference(w.startedAt),
      exercises: trained.length,
      sets: done.length,
      volume: volumeOf(done),
      records: records,
      next: next,
    );
  }

  /// What the program of the latest workout asks of the exercise.
  PlannedExercise? plannedFor(String exerciseId) {
    final latest = exerciseHistory(exerciseId).firstOrNull?.$1;
    return latest == null
        ? null
        : program(programIdOf(latest))
            ?.exercises
            .where((p) => p.exerciseId == exerciseId)
            .firstOrNull;
  }

  /// The next workout by the two latest ones; null when there are none.
  Recommendation? nextStep(String exerciseId) {
    final h = exerciseHistory(exerciseId);
    if (h.isEmpty) return null;
    final plan = plannedFor(exerciseId);
    return recommend(
      last: h.first.$2,
      previous: h.length > 1 ? h[1].$2 : null,
      plannedSets: plan?.sets ?? h.first.$2.length,
      repsMin: plan?.repsMin ?? PlannedExercise.defaultMin,
      repsMax: plan?.repsMax ?? PlannedExercise.defaultMax,
      step: exercise(exerciseId)!.step,
    );
  }

  /// Works out the recommendation again from the two latest workouts; also
  /// after a finished workout was corrected.
  Future<void> updateRecommendation(String exerciseId) async {
    if (!(exercise(exerciseId)?.weighted ?? false)) return;
    final r = nextStep(exerciseId);
    if (r == null) {
      if (recommendation(exerciseId) != null) await delete(T.recommendations, exerciseId);
      return;
    }
    await put(T.recommendations, [
      {
        'exercise_id': exerciseId,
        'recommended_weight': r.weight,
        'recommended_reps': r.reps,
        'change_label': r.label,
      }
    ]);
  }

  /// FP-41: until 7 days after the end of the workout.
  bool canEdit(Rec workout) =>
      now().difference(DateTime.parse(workout['ended_at'] as String)) <= const Duration(days: 7);

  Future<void> changeSet(Rec set, SetResult v) async {
    await put(T.sets, [
      {...set, 'weight_kg': v.weight, 'reps': v.reps, 'rpe': v.rpe}
    ]);
    await updateRecommendation(set['exercise_id'] as String);
  }

  Future<void> deleteSet(Rec set) async {
    await delete(T.sets, set['id'] as String);
    // A workout without sets has nothing left to show.
    if (setsOf(set['workout_id'] as String).isEmpty) {
      await delete(T.workouts, set['workout_id'] as String);
    }
    await updateRecommendation(set['exercise_id'] as String);
  }

  /// Deletes a finished workout with its sets; [restoreWorkout] brings it back.
  Future<void> deleteWorkout(Rec workout) async {
    final sets = setsOf(workout['id'] as String);
    final at = now().toUtc().toIso8601String();
    await put(T.sets, [for (final s in sets) {...s, 'deleted_at': at}]);
    await delete(T.workouts, workout['id'] as String);
    await _recommendAgain(sets);
  }

  Future<void> restoreWorkout(Rec workout, List<Rec> sets) async {
    await put(T.workouts, [
      {...workout, 'deleted_at': null}
    ]);
    await put(T.sets, [for (final s in sets) {...s, 'deleted_at': null}]);
    await _recommendAgain(sets);
  }

  Future<void> _recommendAgain(List<Rec> sets) async {
    for (final id in {for (final s in sets) s['exercise_id'] as String}) {
      await updateRecommendation(id);
    }
  }

  bool trainedOn(DateTime day) => workoutHistory().any((w) => dayOnly(startOf(w)) == day);
}
