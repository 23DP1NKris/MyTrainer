import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/voice/spoken_food.dart';
import 'package:mytrainer/voice/spoken_set.dart';
import 'package:mytrainer/voice/spoken_words.dart';

void main() {
  test('numbers in three languages', () {
    for (final (text, value) in const [
      ('82,5', 82.5), ('astoņdesmit divi', 82.0), ('simts divdesmit pieci', 125.0), //
      ('divi simti', 200.0), ('82 ar pusi', 82.5), ('pusotrs', 1.5), ('eighty two and a half', 82.5),
      ('one hundred and fifty', 150.0), ('two hundred', 200.0), ('82 point 5', 82.5),
      ('сто двадцать пять', 125.0), ('восемьдесят с половиной', 80.5), ('двести', 200.0),
      ('82 komats 5', 82.5),
    ]) {
      expect(spokenParts(text), [value], reason: text);
    }
    expect(spokenParts('twenty 5'), [20.0, 5.0]);
    expect(spokenParts('sixty eight eight'), [68.0, 8.0]);
    expect(spokenParts('piens 2%'), ['piens', '2%']);
  });

  test('sets in three languages', () {
    for (final (text, said) in const [
      ('80 kilogrami 8 reizes', '1 × 80.0 kg × 8, null'),
      ('astoņdesmit kilogrami astoņas reizes', '1 × 80.0 kg × 8, null'),
      ('80 pa 8', '1 × 80.0 kg × 8, null'),
      ('8 atkārtojumi ar 80 kg', '1 × 80.0 kg × 8, null'),
      ('82,5 kg 6 atkārtojumi RPE 9', '1 × 82.5 kg × 6, 9'),
      ('3 sērijas pa 10 ar 60 kilogramiem', '3 × 60.0 kg × 10, null'),
      ('80 kilos, 8 reps', '1 × 80.0 kg × 8, null'),
      ('eighty for eight', '1 × 80.0 kg × 8, null'),
      ('80x8', '1 × 80.0 kg × 8, null'),
      ('3 sets of 10 at 60', '3 × 60.0 kg × 10, null'),
      ('set 2 80 kg 8 reps', '1 × 80.0 kg × 8, null'),
      ('100 pounds 5 times', '1 × 45.25 kg × 5, null'),
      ('80 килограммов 8 раз', '1 × 80.0 kg × 8, null'),
      ('восемьдесят на восемь', '1 × 80.0 kg × 8, null'),
      ('3 подхода по 12 с весом 40 кг', '3 × 40.0 kg × 12, null'),
      ('12 reps', '1 × null kg × 12, null'),
    ]) {
      expect('${spokenSet(text)}', said, reason: text);
    }
    expect(spokenSet('15', weighted: false)?.reps, 15);
    for (final wrong in ['', 'hello', '80', '80 kg', '600 kg 8 reps', '80,1 kg 8 reps', '1 2 3 4']) {
      expect(spokenSet(wrong), isNull, reason: wrong);
    }
  });

  test('simple meals are read without the AI', () {
    for (final (text, said) in const [
      ('100g of white bread', '[white bread: 100.0 grams]'),
      ('100 grami baltmaizes', '[baltmaizes: 100.0 grams]'),
      ('сто грамм белого хлеба', '[белого хлеба: 100.0 grams]'),
      ('I had 200 grams of rice and two boiled eggs', '[rice: 200.0 grams, boiled eggs: 2.0 piece]'),
      ('200 grami rīsu un divas vārītas olas', '[risu: 200.0 grams, varitas olas: 2.0 piece]'),
      ('200 g rīsu 2 olas', '[risu: 200.0 grams, olas: 2.0 piece]'),
      ('rīsi 200 grami, olas 2', '[risi: 200.0 grams, olas: 2.0 piece]'),
      ('an apple and a banana', '[apple: 1.0 piece, banana: 1.0 piece]'),
      ('half a kilo of potatoes', '[potatoes: 500.0 grams]'),
      ('puskilograms kartupeļu', '[kartupelu: 500.0 grams]'),
      ('2 slices of rye bread', '[rye bread: 2.0 slice]'),
      ('250 ml piena 2%', '[piena 2%: 250.0 ml]'),
      ('стакан молока', '[стакан молока: 1.0 none]'),
    ]) {
      expect('${spokenMeal(text).foods}', said, reason: text);
    }
    expect(spokenMeal('100g of white bread').clear, isTrue);
    expect(spokenMeal('brokastīs apēdu 2 olas').meal, Meal.breakfast);
    expect(spokenMeal('for lunch 200 g rice').meal, Meal.lunch);
    expect(spokenMeal('на ужин 200 г риса').foods.single.name, 'риса');
  });

  test('anything vague is left to the AI', () {
    for (final text in [
      '', 'a bowl of soup and some bread', 'zupas bļoda', 'стакан молока', 'rice 200 g salad', //
      'a few cookies', '200 g', 'glāze piena', 'liels ābols',
    ]) {
      expect(spokenMeal(text).clear, isFalse, reason: text);
    }
  });
}
