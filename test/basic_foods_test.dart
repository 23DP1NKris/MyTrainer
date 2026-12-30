import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/nutrition/basic_foods.dart';
import 'package:mytrainer/nutrition/food_words.dart';

void main() {
  test('every common food has its own name in each language', () {
    expect(basicFoods.length, greaterThan(150));
    for (final i in [0, 1]) {
      expect({for (final n in basicFoods.values) n[i]}, hasLength(basicFoods.length));
    }
    for (final n in basicFoods.values) {
      expect(n[1], matches(RegExp('^[А-ЯЁ]')));
    }
  });

  test('a common food is found by its name in every language', () {
    final missed = <String>[
      for (final MapEntry(key: lv, value: names) in basicFoods.entries)
        for (final query in [lv, ...names])
          // What the server searches: the name and its translations.
          if (!matchesWords([lv, ...names].join(' '), searchWords(query))) '$query -> $lv',
    ];
    expect(missed, isEmpty);
  });

  test('single words and other word forms work too', () {
    for (final (query, lv) in [
      ('apple', 'Āboli'), ('ābols', 'Āboli'), ('яблоко', 'Āboli'),
      ('celery', 'Selerijas kāti'), ('сельдерей', 'Selerijas kāti'), ('selerija', 'Selerijas kāti'),
      ('pasta', 'Makaroni, vārīti'), ('макароны', 'Makaroni, vārīti'), ('makaroni', 'Makaroni, vārīti'),
      ('hotdog', 'Hotdogs'), ('hot dog', 'Hotdogs'), ('хот-дог', 'Hotdogs'), ('хотдог', 'Hotdogs'),
      ('white bread', 'Baltmaize'), ('baltmaize', 'Baltmaize'), ('белый хлеб', 'Baltmaize'),
      ('boiled eggs', 'Olas, vārītas'), ('варёные яйца', 'Olas, vārītas'), ('vārīta ola', 'Olas, vārītas'),
      ('tomato', 'Tomāti'), ('помидор', 'Tomāti'), ('гречка', 'Griķi, vārīti'), //
    ]) {
      expect(matchesWords([lv, ...basicFoods[lv]!].join(' '), searchWords(query)), isTrue, reason: query);
    }
  });
}
