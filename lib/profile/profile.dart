// User profile data (ER entity "LIETOTĀJS", table public.profiles) and the
// related values the profile screens need: latest body weight and the
// current nutrition goals.

enum Gender {
  male('male'),
  female('female');

  const Gender(this.db);
  final String db;
}

enum ActivityLevel {
  low('low', 1.2),
  moderate('moderate', 1.375),
  high('high', 1.55),
  veryHigh('very_high', 1.725);

  const ActivityLevel(this.db, this.factor);
  final String db;

  /// Activity multiplier for the Mifflin-St Jeor result (FP-15).
  final double factor;
}

enum WeightGoal {
  lose('lose', -500),
  maintain('maintain', 0),
  gain('gain', 300);

  const WeightGoal(this.db, this.kcalAdjustment);
  final String db;

  /// Calories added to the daily energy need (FP-15).
  final int kcalAdjustment;
}

enum UserRole { user, moderator, admin }

T? _byDb<T extends Enum>(List<T> values, Object? db, String Function(T) key) {
  for (final v in values) {
    if (key(v) == db) return v;
  }
  return null;
}

DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);

String _dbDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The fields of the profile form (input data 1.4.–1.12.).
class Profile {
  const Profile({
    required this.id,
    this.username,
    this.role = UserRole.user,
    this.blocked = false,
    this.blockReason,
    this.gender,
    this.birthDate,
    this.heightCm,
    this.activityLevel,
    this.weightGoal,
    this.workoutsPerWeek,
    this.leaderboardConsent = false,
    this.restSeconds = 90,
  });

  final String id;
  final String? username;
  final UserRole role;
  final bool blocked;
  final String? blockReason;
  final Gender? gender;
  final DateTime? birthDate;
  final int? heightCm;
  final ActivityLevel? activityLevel;
  final WeightGoal? weightGoal;
  final int? workoutsPerWeek;
  final bool leaderboardConsent;

  /// Rest timer between sets (5.6.); changed in the workout view.
  final int restSeconds;

  factory Profile.fromRow(Map<String, dynamic> row) => Profile(
        id: row['id'] as String,
        username: row['username'] as String?,
        role: UserRole.values.asNameMap()[row['role']] ?? UserRole.user,
        blocked: row['status'] == 'blocked',
        blockReason: row['block_reason'] as String?,
        gender: _byDb(Gender.values, row['gender'], (g) => g.db),
        birthDate: _date(row['birth_date']),
        heightCm: (row['height_cm'] as num?)?.toInt(),
        activityLevel: _byDb(ActivityLevel.values, row['activity_level'], (a) => a.db),
        weightGoal: _byDb(WeightGoal.values, row['weight_goal'], (w) => w.db),
        workoutsPerWeek: (row['workouts_per_week'] as num?)?.toInt(),
        leaderboardConsent: row['leaderboard_consent'] as bool? ?? false,
        restSeconds: (row['rest_seconds'] as num?)?.toInt() ?? 90,
      );

  /// Only the columns a user may change themselves (role and status are
  /// protected by the database, FP-66).
  Map<String, dynamic> toUpdateRow() => {
        'username': username,
        'gender': gender?.db,
        'birth_date': birthDate == null ? null : _dbDate(birthDate!),
        'height_cm': heightCm,
        'activity_level': activityLevel?.db,
        'weight_goal': weightGoal?.db,
        'workouts_per_week': workoutsPerWeek,
        'leaderboard_consent': leaderboardConsent,
      };

  /// All fields required by the profile form are filled in (FP-04).
  bool get hasRequiredFields =>
      username != null &&
      gender != null &&
      birthDate != null &&
      heightCm != null &&
      activityLevel != null &&
      weightGoal != null &&
      workoutsPerWeek != null;
}

/// One row of public.nutrition_goals.
class NutritionGoals {
  const NutritionGoals({
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.waterMl = 2500,
  });

  final int kcal;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int waterMl;

  factory NutritionGoals.fromRow(Map<String, dynamic> row) => NutritionGoals(
        kcal: (row['kcal'] as num).toInt(),
        proteinG: (row['protein_g'] as num).toInt(),
        carbsG: (row['carbs_g'] as num).toInt(),
        fatG: (row['fat_g'] as num).toInt(),
        waterMl: (row['water_ml'] as num).toInt(),
      );

  Map<String, dynamic> toRow() => {
        'kcal': kcal,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        'water_ml': waterMl,
      };

  @override
  bool operator ==(Object other) =>
      other is NutritionGoals &&
      other.kcal == kcal &&
      other.proteinG == proteinG &&
      other.carbsG == carbsG &&
      other.fatG == fatG &&
      other.waterMl == waterMl;

  @override
  int get hashCode => Object.hash(kcal, proteinG, carbsG, fatG, waterMl);

  @override
  String toString() =>
      'NutritionGoals($kcal kcal, P $proteinG g, C $carbsG g, F $fatG g, $waterMl ml)';
}

/// Everything the profile screens show for the signed-in user.
class ProfileData {
  const ProfileData({
    required this.profile,
    required this.email,
    this.weightKg,
    this.goals,
    this.premiumSince,
    this.premiumUntil,
  });

  final Profile profile;
  final String email;
  final double? weightKg;
  final NutritionGoals? goals;

  /// The start and the end of the Premium plan; null when there never was one.
  final DateTime? premiumSince;
  final DateTime? premiumUntil;
  bool get premium => premiumUntil?.isAfter(DateTime.now()) ?? false;

  /// The profile form has been saved with all required data (FP-04).
  bool get isComplete => profile.hasRequiredFields && weightKg != null;
}

String dbDate(DateTime d) => _dbDate(d);
