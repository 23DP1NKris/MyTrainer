import '../l10n/app_localizations.dart';
import 'nutrition.dart';

String mealLabel(AppLocalizations l, Meal m) => switch (m) {
      Meal.breakfast => l.mealBreakfast,
      Meal.lunch => l.mealLunch,
      Meal.dinner => l.mealDinner,
      Meal.snack => l.mealSnack,
    };

String categoryLabel(AppLocalizations l, ProductCategory c) => switch (c) {
      ProductCategory.dairy => l.catDairy,
      ProductCategory.meatFish => l.catMeatFish,
      ProductCategory.grainsBread => l.catGrains,
      ProductCategory.vegetablesFruit => l.catVegFruit,
      ProductCategory.drinks => l.catDrinks,
      ProductCategory.sweetsSnacks => l.catSweets,
      ProductCategory.readyMeals => l.catReady,
      ProductCategory.other => l.catOther,
    };

/// "3", "3,5" or "3.5"; null when it isn't a number with at most one decimal.
double? parseDecimal(String s) {
  final t = s.trim();
  if (!RegExp(r'^\d{1,5}([.,]\d)?$').hasMatch(t)) return null;
  return double.parse(t.replaceAll(',', '.'));
}

double? parseIn(String s, double min, double max) {
  final v = parseDecimal(s);
  return v == null || v < min || v > max ? null : v;
}
