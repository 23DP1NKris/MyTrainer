// FP-15: recommended daily nutrition goals from the profile data.
import 'profile.dart';

/// Full years between [birthDate] and [today].
int ageOn(DateTime birthDate, DateTime today) {
  var age = today.year - birthDate.year;
  final hadBirthday = today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  if (!hadBirthday) age--;
  return age;
}

int _clamp(num v, int min, int max) => v.round().clamp(min, max);

/// Mifflin-St Jeor: men 10 × kg + 6.25 × cm − 5 × age + 5, women − 161;
/// multiplied by the activity factor and adjusted for the weight goal.
/// Protein 2 g per kg, fat 25 % of the energy, carbohydrates the rest.
/// Values are kept inside the ranges of input data 2.1.–2.4.
NutritionGoals calculateNutritionGoals({
  required Gender gender,
  required double weightKg,
  required int heightCm,
  required int age,
  required ActivityLevel activity,
  required WeightGoal goal,
}) {
  final bmr = 10 * weightKg +
      6.25 * heightCm -
      5 * age +
      (gender == Gender.male ? 5 : -161);
  final kcal = _clamp(bmr * activity.factor + goal.kcalAdjustment, 1000, 6000);
  final protein = _clamp(2 * weightKg, 0, 400);
  final fat = _clamp(kcal * 0.25 / 9, 0, 300);
  final carbs = _clamp((kcal - protein * 4 - fat * 9) / 4, 0, 800);
  return NutritionGoals(kcal: kcal, proteinG: protein, carbsG: carbs, fatG: fat);
}
