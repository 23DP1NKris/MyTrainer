// "200 g of rice and two boiled eggs" as foods with amounts. What it can't
// read for certain is left to the AI.
import '../nutrition/nutrition.dart' show Meal;
import 'spoken_words.dart';

enum SpokenUnit { grams, ml, piece, slice, portion, none }

class SpokenFood {
  const SpokenFood(this.name, this.amount, this.unit);

  /// The food's words, for the product search.
  final String name;
  final double amount;
  final SpokenUnit unit;

  @override
  String toString() => '$name: ${amount.toStringAsFixed(1)} ${unit.name}';
}

class SpokenMeal {
  const SpokenMeal(this.foods, {required this.clear, this.meal});
  final List<SpokenFood> foods;

  /// Every part was a food with an amount that needs no guessing.
  final bool clear;

  /// "For breakfast".
  final Meal? meal;
}

const _meals = {
  Meal.breakfast: ['brokastis', 'breakfast', 'завтрак'],
  Meal.lunch: ['pusdienas', 'pusdienam', 'lunch', 'обед'],
  Meal.dinner: ['vakarinas', 'dinner', 'supper', 'ужин'],
};

const _noise = {
  // Latvian
  'es', 'edu', 'ediu', 'apedu', 'apediu', 'esmu', 'edis', 'edusi', 'apedis', 'apedusi', 'dzeru', //
  'izdzeru', 'sodien', 'man', 'bija', 'no', 'ar', 'kadu', 'kads',
  // English
  'i', 'ate', 'had', 'have', 'ive', 've', 'eaten', 'drank', 'drunk', 'today', 'for', 'my', 'of',
  'the', 'some', 'with', 'a', 'an', 'just', 'was',
  // Russian
  'я', 'съел', 'съела', 'поел', 'поела', 'ел', 'ела', 'выпил', 'выпила', 'сегодня', 'на', 'с',
  'со', 'из', 'у', 'меня', 'было', 'был', 'была',
};
const _separators = {',', 'un', 'and', 'plus', 'tad', 'then', 'и', 'плюс', 'потом', 'also', 'ari'};

final _units = <(RegExp, SpokenUnit, double)>[
  (RegExp(r'^(g|gr|gram.*|г|гр|грамм.*)$'), SpokenUnit.grams, 1),
  (RegExp(r'^(kg|kilo.*|кг|кило.*)$'), SpokenUnit.grams, 1000),
  (RegExp(r'^(ml|mililitr.*|millilit.*|мл|миллилитр.*)$'), SpokenUnit.ml, 1),
  (RegExp(r'^(dl|decilitr.*|decilit.*|децилитр.*)$'), SpokenUnit.ml, 100),
  (RegExp(r'^(l|litr.*|liters?|litres?|л|литр.*)$'), SpokenUnit.ml, 1000),
  (RegExp(r'^(gab|gabal.*|pcs?|pieces?|шт|штук.*)$'), SpokenUnit.piece, 1),
  (RegExp(r'^(skel(e|es|i|u|ites?|item)|rik(a|as|u|ai)|slices?|ломт.*|кус(ок|ка|ков|очек|очка|очков))$'), SpokenUnit.slice, 1),
  (RegExp(r'^(porcij.*|portions?|servings?|порци.*)$'), SpokenUnit.portion, 1),
];

/// Amounts that depend on the food and on the dish.
final _vague = RegExp(r'^(glaz|tas(e|es|i)$|krus|karot|tejkarot|edamkarot|blod|skiv(i|j)|sauj|pudel|'
    r'bund|pak|maz|liel|videj|daz|cup|glass|mug|(table|tea)?spoon|bowl|plate|handful|bottle|can$|'
    r'cans$|pack|small|large|medium|few|couple|little|bit$|half|стакан|чаш|круж|лож|тарел|'
    r'миск|горст|бутыл|банк|пачк|маленьк|больш|средн|нескольк|немного|чуть)');

SpokenMeal spokenMeal(String text) {
  Meal? meal;
  final segments = <List<Object>>[[]];
  final parts = spokenParts(text);
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    if (p is double) {
      segments.last.add(p);
      continue;
    }
    final word = p as String;
    final said = _meals.entries.where((e) => e.value.contains(word)).firstOrNull;
    if (said != null) {
      meal ??= said.key;
      segments.add([]);
    } else if (_separators.contains(word)) {
      segments.add([]);
    } else if ((word == 'a' || word == 'an') && parts.elementAtOrNull(i + 1) is String) {
      // "An apple" is one, "half a kilo" isn't.
      if (segments.last.lastOrNull is! double) segments.last.add(1.0);
    } else if (!_noise.contains(word)) {
      segments.last.add(word);
    }
  }

  final foods = <SpokenFood>[];
  var clear = true;
  for (final s in segments.where((s) => s.isNotEmpty)) {
    clear &= _read(s, foods);
  }
  return SpokenMeal(foods, clear: clear && foods.isNotEmpty, meal: meal);
}

/// Adds the foods of one part; false when something in it is unclear.
bool _read(List<Object> s, List<SpokenFood> out) {
  var i = 0;
  var clear = true;

  (double, SpokenUnit)? amount() {
    if (i >= s.length || s[i] is! double) return null;
    final n = s[i++] as double;
    if (i < s.length && s[i] is String) {
      for (final (pattern, unit, k) in _units) {
        if (pattern.hasMatch(s[i] as String)) {
          i++;
          return (n * k, unit);
        }
      }
    }
    return (n, SpokenUnit.piece);
  }

  String words() {
    final w = <String>[];
    while (i < s.length && s[i] is String) {
      w.add(s[i++] as String);
    }
    if (w.any(_vague.hasMatch)) clear = false;
    return w.join(' ');
  }

  final amountFirst = s.first is double;
  while (i < s.length) {
    if (amountFirst) {
      final (n, unit) = amount()!;
      final name = words();
      if (name.isEmpty) return false;
      out.add(SpokenFood(name, n, unit));
    } else {
      final name = words();
      final a = amount();
      if (a == null) {
        // "Rice 200 g salad": whose are the 200 g?
        if (out.isNotEmpty && i == s.length && s.any((x) => x is double)) clear = false;
        out.add(SpokenFood(name, 1, SpokenUnit.none));
      } else {
        out.add(SpokenFood(name, a.$1, a.$2));
      }
    }
  }
  return clear && out.every((f) => f.amount > 0);
}
