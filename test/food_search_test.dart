import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/nutrition/food_words.dart';

void main() {
  const names = [
    'Vistas fileja Ķekava', 'Piens 2,5 % Limbažu', 'Biezpiens 9 %', 'Kanēļmaizīte Rimi', 'Rupjmaize Lāči',
    'Vaniļas saldējums Pols', 'Big Mac McDonald\'s', 'Kartupeļi frī Hesburger', 'Speķa pīrādziņi', 'Kruasāns ar sviestu',
    'Ābolu sula Cido', 'Virtulis ar šokolādi', 'Čīzburgers McDonald\'s', 'Asie spārniņi KFC', 'Cepumi Selga', 'Caffè Latte',
  ];
  List<String> find(String q) => [for (final n in names) if (matchesWords(n, searchWords(q))) n];

  test('the same product is found in all three languages', () {
    for (final (queries, name) in [
      (['vista', 'vistas fil', 'chicken', 'Chicken fillet', 'курица', 'куриное филе'], names[0]),
      (['piens', 'milk', 'молоко', 'limbazu piens', 'piens limbažu'], names[1]),
      (['biezpiens', 'cottage cheese', 'curd', 'творог'], names[2]),
      (['kanelmaizite', 'cinnamon', 'булочка с корицей'.split(' ').last, 'корица'], names[3]),
      (['rupjmaize', 'bread', 'хлеб', 'rye bread'.split(' ').last], names[4]),
      (['saldējums', 'ice cream', 'vanilla ice cream', 'мороженое', 'ванильное мороженое'], names[5]),
      (['big mac', 'mcdonalds', "McDonald's Big Mac", 'mac big', 'макдоналдс', 'биг мак'], names[6]),
      (['fries', 'картофель фри', 'french fries'.split(' ').last, 'хесбургер'], names[7]),
      (['pīrādziņi', 'speka piradzini', 'пирожки'], names[8]),
      (['kruasans', 'croissant', 'круассан'], names[9]),
      (['apple juice', 'яблочный сок', 'ābolu sula'], names[10]),
      (['donut', 'doughnuts', 'пончик', 'virtuļi'], names[11]),
      (['cheeseburger', 'чизбургер', 'čīzburgers', 'burger'], names[12]),
      (['chicken wings', 'hot wings', 'куриные крылья', 'крылья'], names[13]),
      (['selga', 'сельга', 'печенье сельга'], names[14]),
      (['latte', 'латте'], names[15]),
    ]) {
      for (final q in queries) {
        expect(find(q), contains(name), reason: q);
      }
    }
  });

  test('other foods stay out', () {
    expect(find('молоко'), [names[1]]);
    expect(find('ice cream'), [names[5]]);
    expect(find('chicken milk'), isEmpty);
    expect(find('  ,. '), isEmpty);
  });

  test('similar words of other foods are not mixed up', () {
    List<String> all(String q) => searchWords(q).expand((w) => w).toList();
    expect(all('черника'), isNot(contains('black')));
    expect(all('белки'), isNot(contains('white')));
    expect(all('baltmaize'), isNot(contains('baltie')));
    expect(all('redīsi'), isNot(contains('sarkan')));
    expect(all('ciabatta'), isNot(contains('chia')));
    expect(searchWords('white bread').single, contains('baltmaiz'));
    expect(all('rupjmaize'), allOf(contains('rye bread'), isNot(contains('maiz'))));
    expect(all('bread'), contains('rupjmaiz'));
  });

  test('a query stays within what the server accepts', () {
    for (final w in searchWords('ma pi sa ka vis kar sal bur mel zem')) {
      expect(w.length, lessThanOrEqualTo(40));
      expect(w.join('|').length, lessThanOrEqualTo(600));
    }
    expect(searchWords('a b c d e f g h i j').length, 8);
  });
}
