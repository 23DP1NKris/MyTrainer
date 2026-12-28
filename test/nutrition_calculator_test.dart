import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/profile/nutrition_calculator.dart';
import 'package:mytrainer/profile/profile.dart';

void main() {
  group('ageOn', () {
    test('counts full years', () {
      expect(ageOn(DateTime(2001, 2, 18), DateTime(2026, 2, 17)), 24);
      expect(ageOn(DateTime(2001, 2, 18), DateTime(2026, 2, 18)), 25);
      expect(ageOn(DateTime(2001, 12, 31), DateTime(2026, 1, 1)), 24);
    });
  });

  group('calculateNutritionGoals (FP-15)', () {
    test('man, moderate activity, lose weight', () {
      // BMR = 10*82.4 + 6.25*178 - 5*25 + 5 = 1816.5
      // 1816.5 * 1.375 - 500 = 1997.69 -> 1998 kcal
      final g = calculateNutritionGoals(
        gender: Gender.male,
        weightKg: 82.4,
        heightCm: 178,
        age: 25,
        activity: ActivityLevel.moderate,
        goal: WeightGoal.lose,
      );
      expect(g.kcal, 1998);
      expect(g.proteinG, 165); // 2 * 82.4 = 164.8
      expect(g.fatG, 56); // 1998 * 0.25 / 9 = 55.5
      expect(g.carbsG, 209); // (1998 - 660 - 504) / 4 = 208.5
      expect(g.waterMl, 2500);
    });

    test('woman, low activity, maintain', () {
      // BMR = 10*60 + 6.25*165 - 5*30 - 161 = 1320.25; * 1.2 = 1584.3
      final g = calculateNutritionGoals(
        gender: Gender.female,
        weightKg: 60,
        heightCm: 165,
        age: 30,
        activity: ActivityLevel.low,
        goal: WeightGoal.maintain,
      );
      expect(g.kcal, 1584);
      expect(g.proteinG, 120);
      expect(g.fatG, 44); // 1584 * 0.25 / 9 = 44
      expect(g.carbsG, 177); // (1584 - 480 - 396) / 4 = 177
    });

    test('gain adds 300 kcal and very high activity uses 1.725', () {
      final g = calculateNutritionGoals(
        gender: Gender.male,
        weightKg: 70,
        heightCm: 180,
        age: 20,
        activity: ActivityLevel.veryHigh,
        goal: WeightGoal.gain,
      );
      // BMR = 700 + 1125 - 100 + 5 = 1730; * 1.725 + 300 = 3284.25
      expect(g.kcal, 3284);
    });

    test('energy goal stays within 1000–6000 kcal', () {
      final low = calculateNutritionGoals(
        gender: Gender.female,
        weightKg: 30,
        heightCm: 100,
        age: 100,
        activity: ActivityLevel.low,
        goal: WeightGoal.lose,
      );
      expect(low.kcal, 1000);
      expect(low.carbsG, greaterThanOrEqualTo(0));

      final high = calculateNutritionGoals(
        gender: Gender.male,
        weightKg: 300,
        heightCm: 250,
        age: 14,
        activity: ActivityLevel.veryHigh,
        goal: WeightGoal.gain,
      );
      expect(high.kcal, 6000);
      expect(high.proteinG, 400);
    });
  });
}
