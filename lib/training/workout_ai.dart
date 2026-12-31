// Asks the AI about a workout or a set that the app can't read by itself.
import '../nutrition/product_repository.dart';
import '../voice/spoken_set.dart';
import '../voice/spoken_workout.dart';

/// [id] is the exercise in the catalogue, or null when it isn't there.
typedef HeardExercise = ({String? id, WrittenExercise written});

class WorkoutAi {
  /// Throws when there is no internet, no answer or nothing was understood.
  Future<List<HeardExercise>> read(String text, String language) async => heardExercises(
      await ProductRepository()
          .call('recognize-food', {'about': 'workout', 'text': text, 'language': language}));

  /// One set of [exercise], or null when it stays unclear.
  Future<SpokenSet?> readSet(String exercise, String text, String language) async {
    try {
      final sets = (await read('$exercise: $text', language)).first.written.sets;
      final first = sets.first;
      if (first.reps == null) return null;
      final same = sets.takeWhile((s) => s.weight == first.weight && s.reps == first.reps);
      return SpokenSet(
          weight: first.weight,
          reps: first.reps!,
          sets: same.length.clamp(1, 10),
          rpe: first.rpe);
    } catch (_) {
      return null;
    }
  }
}

List<HeardExercise> heardExercises(Map<String, dynamic> reply) => [
      for (final e in (reply['exercises'] as List).cast<Map>())
        (
          id: e['id'] as String?,
          written: WrittenExercise(e['name'] as String, [
            for (final s in (e['sets'] as List).cast<Map>())
              for (var i = 0; i < (s['count'] as num); i++)
                WrittenSet(
                    weight: (s['weight_kg'] as num?)?.toDouble(),
                    reps: (s['reps'] as num?)?.toInt(),
                    rpe: (s['rpe'] as num?)?.toInt()),
          ].take(30).toList()),
        )
    ];

/// Replaced in tests.
WorkoutAi workoutAi = WorkoutAi();
