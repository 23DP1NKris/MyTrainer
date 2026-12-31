// Names and keys of the tables kept on the device.
import 'local_store.dart';

abstract final class T {
  static const goals = 'nutrition_goals';
  static const food = 'food_entries';
  static const water = 'water_entries';
  static const weight = 'weight_measurements';
  static const reminders = 'reminders';
  static const ownPrograms = 'user_programs';
  static const workouts = 'workouts';
  static const sets = 'workout_sets';
  static const recommendations = 'exercise_recommendations';

  static const exercises = 'exercises';
  static const programs = 'workout_programs';
  static const programExercises = 'program_exercises';

  /// Products used on this device (FP-55); filled as they are used.
  static const products = 'products';

  /// The user's own data, in the order it must reach the server
  /// (a workout before its sets).
  static const synced = [goals, food, water, weight, reminders, ownPrograms, workouts, sets, recommendations];

  static const catalog = [exercises, programs, programExercises];
}

/// The value that identifies a row on the device. One weight per day and one
/// recommendation per exercise, so those use the natural key.
String keyOf(String table, Rec row) => switch (table) {
      T.weight => row['measured_on'] as String,
      T.recommendations => row['exercise_id'] as String,
      T.programExercises => '${row['program_id']}/${row['position']}',
      _ => row['id'] as String,
    };

/// Columns the server uses to decide between insert and update.
String conflictColumns(String table) => switch (table) {
      T.weight => 'user_id,measured_on',
      T.recommendations => 'user_id,exercise_id',
      _ => 'id',
    };
