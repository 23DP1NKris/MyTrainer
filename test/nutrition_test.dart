import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/nutrition/labels.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/photo.dart';
import 'package:mytrainer/profile/profile.dart';

import 'support/sample.dart';

void main() {
  test('entry value = value per 100 g × grams / 100 (table 3.1)', () {
    final n = kefir.forGrams(200);
    expect([n.kcal, n.protein, n.carbs, n.fat], [102, 6, 8, 5]);
    expect(oats.forGrams(33).kcal, 123);
    expect(oats.forGrams(33).protein, 4.5);
  });

  test('day summary adds entries by meal, water and goals (IZ-01)', () async {
    final d = await emptyData();
    await d.saveGoals(const NutritionGoals(kcal: 2200, proteinG: 150, carbsG: 250, fatG: 70));
    await d.saveProductEntry(product: kefir, amount: 1, portions: true, meal: Meal.snack, day: d.today);
    await d.saveProductEntry(product: oats, amount: 100, portions: false, meal: Meal.breakfast, day: d.today);
    await d.saveProductEntry(
        product: oats, amount: 100, portions: false, meal: Meal.lunch, day: addDays(d.today, -1));
    await d.addWater(250, d.today);
    await d.addWater(500, d.today);
    final s = d.summary(d.today);
    expect(s.eaten.kcal, 474);
    expect(s.mealKcal(Meal.snack), 102);
    expect(s.waterMl, 750);
    expect(s.goals!.kcal, 2200);
    expect(s.onTarget, isFalse);

    await d.delete(T.food, s.meals[Meal.snack]!.single['id'] as String);
    expect(d.summary(d.today).eaten.kcal, 372);
  });

  test('a past day is judged by the goal valid then', () async {
    final d = await emptyData();
    await d.put(T.goals, [
      {'id': 'a', 'valid_from': '2026-11-01', 'kcal': 2000, 'protein_g': 1, 'carbs_g': 1, 'fat_g': 1, 'water_ml': 2500},
      {'id': 'b', 'valid_from': '2026-12-10', 'kcal': 2500, 'protein_g': 1, 'carbs_g': 1, 'fat_g': 1, 'water_ml': 2500},
    ]);
    expect(d.goalsOn(DateTime(2026, 12, 9))!.kcal, 2000);
    expect(d.goalsOn(DateTime(2026, 12, 10))!.kcal, 2500);
    expect(d.goalsOn(DateTime(2026, 10, 1))!.kcal, 2000);
  });

  test('target zone is ±10 %', () {
    expect(isOnTarget(1980, 2200), isTrue);
    expect(isOnTarget(2420, 2200), isTrue);
    expect(isOnTarget(1979, 2200), isFalse);
    expect(isOnTarget(2421, 2200), isFalse);
  });

  test('goals whose macros are over 10 % off (PZ-02)', () {
    expect(mismatchedMacroKcal(2200, 150, 250, 70), isNull);
    expect(mismatchedMacroKcal(2200, 150, 100, 70), 1630);
  });

  test('barcode check digit (FP-29)', () {
    expect(isValidBarcode('4006381333931'), isTrue);
    expect(isValidBarcode('4006381333932'), isFalse);
    expect(isValidBarcode('96385074'), isTrue);
    expect(isValidBarcode('036000291452'), isTrue);
    expect(isValidBarcode('123'), isFalse);
  });

  test('search ignores case and diacritics', () {
    expect(normalizeText('Kefīrs Šķēle'), 'kefirs skele');
  });

  test('amounts with comma or dot', () {
    expect(parseIn('0,5', 0.5, 20), 0.5);
    expect(parseIn('350.5', 1, 5000), 350.5);
    expect(parseIn('0,4', 0.5, 20), isNull);
    expect(parseIn('1,25', 0.5, 20), isNull);
  });

  test('photo: JPEG up to 1280 px without metadata, other files refused', () {
    final big = img.Image(width: 2600, height: 1300);
    big.exif.imageIfd['Make'] = 'Phone';
    final out = reducePhoto(img.encodeJpg(big))!;
    final back = img.decodeJpg(out)!;
    expect([back.width, back.height], [1280, 640]);
    expect(back.exif.imageIfd.containsKey(0x010f), isFalse);
    expect(reducePhoto(Uint8List.fromList(List.filled(100, 7))), isNull);
  });
}
