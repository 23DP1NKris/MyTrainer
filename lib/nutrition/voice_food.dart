// Finds the products of a spoken meal. Simple sentences ("100 g of white
// bread") need only the product search; the rest goes to the AI, and its foods
// take their values from the product list where they are in it.
import 'dart:async';
import 'dart:math' as math;

import '../voice/spoken_food.dart';
import 'basic_foods.dart';
import 'food_words.dart';
import 'nutrition.dart';
import 'product_repository.dart';

/// One food of the sentence, still open to correction.
class VoiceItem {
  VoiceItem({required this.name, this.product, this.grams, this.estimate, this.found = const []});

  /// As it was said, or as the AI named it.
  final String name;
  Product? product;
  double? grams;

  /// The AI's values for 1 g, used when no product fits.
  final Nutrients? estimate;

  /// Other products that may be meant.
  List<Product> found;

  Nutrients? get nutrients {
    final g = grams;
    if (g == null) return null;
    if (product != null) return product!.forGrams(g);
    final e = estimate;
    return e == null
        ? null
        : Nutrients((e.kcal * g).roundToDouble(), round1(e.protein * g), round1(e.carbs * g),
            round1(e.fat * g));
  }
}

class VoiceMeal {
  const VoiceMeal(this.items, {this.meal, this.problem});
  final List<VoiceItem> items;
  final Meal? meal;

  /// Why the AI couldn't help; the items are then only what the search found.
  final Object? problem;
}

class VoiceFoods {
  VoiceFoods(this.repository, {this.recent = const []});
  final ProductRepository repository;

  /// Products used on this phone, searched when there is no internet (FP-55).
  final List<Product> recent;

  Future<List<Product>> search(String name) async {
    final words = _wordsOf(name);
    if (words.isEmpty) return const [];
    try {
      return await repository.search(words, null);
    } catch (_) {
      return [
        for (final p in recent)
          if (matchesWords('${p.name} ${p.manufacturer ?? ''} ${_names(p).skip(1).join(' ')}', words)) p
      ];
    }
  }

  Future<VoiceMeal> understand(String text, String language) async {
    final said = spokenMeal(text);
    final own = said.foods.length > 8
        ? <VoiceItem>[]
        : await Future.wait([for (final f in said.foods) _find(f, text)]);
    if (said.clear && own.isNotEmpty && own.every((i) => i.product != null && i.grams != null)) {
      return VoiceMeal(own, meal: said.meal);
    }
    try {
      final foods = await repository.recogniseText(text, language);
      return VoiceMeal(await Future.wait(foods.map(_ofAi)), meal: said.meal);
    } catch (e) {
      return VoiceMeal(own, meal: said.meal, problem: e);
    }
  }

  Future<VoiceItem> _find(SpokenFood f, String text) async {
    final found = await search(f.name);
    final p = certainProduct(f.name, found);
    final grams = switch (f.unit) {
      SpokenUnit.grams => f.amount,
      SpokenUnit.ml => _mlOf(p, f.amount),
      _ => p == null ? null : gramsOf(f, p),
    };
    return VoiceItem(
        name: _asSaid(f.name, text),
        product: p,
        grams: grams != null && grams >= 1 && grams <= 5000 ? round1(grams) : null,
        found: found);
  }

  Future<VoiceItem> _ofAi(SpokenEstimate e) async {
    final n = e.item.nutrients;
    final g = e.item.grams;
    var p = e.product;
    var found = const <Product>[];
    if (p == null) {
      found = await search(e.brand.isEmpty ? e.item.name : e.brand);
      if (e.brand.isNotEmpty) p = certainProduct(e.brand, found);
    }
    return VoiceItem(
      name: e.item.name,
      product: p,
      grams: g,
      estimate: Nutrients(n.kcal / g, n.protein / g, n.carbs / g, n.fat / g),
      found: found,
    );
  }
}

/// [name] with the letters of the sentence: "rīsu", not "risu".
String _asSaid(String name, String text) {
  final said = {
    for (final m in RegExp(r'[\p{L}]+', unicode: true).allMatches(text))
      normalizeText(m[0]!).replaceAll('ё', 'е'): m[0]!
  };
  return name.split(' ').map((w) => said[w] ?? w).join(' ');
}

/// A litre of milk or juice weighs about a kilogram; oil or honey doesn't.
double? _mlOf(Product? p, double ml) =>
    p == null || p.category == ProductCategory.drinks || p.category == ProductCategory.dairy
        ? ml
        : null;

/// The weight of "two eggs", or null when the piece's weight isn't known.
double? gramsOf(SpokenFood f, Product p) {
  final one = p.servingG;
  if (one == null) return null;
  final common = _isCommon(p);
  final known = switch (f.unit) {
    SpokenUnit.piece || SpokenUnit.portion => true,
    SpokenUnit.slice => common && p.category == ProductCategory.grainsBread,
    // "Apple and banana" is one of each, and so is a dish of a restaurant.
    SpokenUnit.none => common && p.category == ProductCategory.vegetablesFruit ||
        _restaurants.contains(p.manufacturer),
    _ => false,
  };
  return known ? f.amount * one : null;
}

const _restaurants = {"McDonald's", 'Burger King', 'Hesburger', 'KFC'};

bool _isCommon(Product p) => (p.manufacturer ?? '').isEmpty && basicFoods.containsKey(p.name);

List<String> _names(Product p) => [p.name, if (_isCommon(p)) ...basicFoods[p.name]!];

const _small = {'ar', 'un', 'no', 'bez', 'with', 'and', 'of', 'the', 'с', 'и', 'из', 'на', 'в'};
final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

List<List<String>> _wordsOf(String name) => searchWords([
      for (final m in _word.allMatches(name.replaceAll(RegExp("['’]"), '')))
        if (!_small.contains(m[0]!.toLowerCase())) m[0]!
    ].join(' '));

/// The usual way a food is eaten needn't be said: "potatoes" are boiled ones
/// and "chicken breast" is a cooked one. The app shows which it took.
final _usual = [
  RegExp(r'^(varit|boiled|cooked|варен)'),
  RegExp(r'^(cept|krasni|baked|roasted|запечен)'),
];
final _whiteRice = RegExp(r'^(baltie|white|белыи|белый)$');

List<String> _split(String name) => [
      for (final m in _word.allMatches(
          normalizeText(name).replaceAll(RegExp("['’]"), '').replaceAll('ё', 'е')))
        if (!_small.contains(m[0]!)) m[0]!
    ];

/// The same word with another ending: "baltmaizes" and "baltmaize", but not
/// "maizes" and "maizītes".
bool _sameWord(String a, String b) {
  var n = 0;
  while (n < a.length && n < b.length && a[n] == b[n]) {
    n++;
  }
  return a == b || n >= 3 && a.length - n <= 3 && b.length - n <= 3;
}

final _digit = RegExp(r'^\d');
Set<String> _numbers(String s) => {
      for (final m in RegExp(r'\d+(?:[.,]\d+)?').allMatches(s)) m[0]!.replaceAll(',', '.')
    };

/// The product that was certainly meant: every word that was said is in its
/// name, and every word of its name was said or is the usual form. Null when
/// it isn't clear.
Product? certainProduct(String said, List<Product> found) {
  final words = [
    for (final w in _split(said))
      if (!_digit.hasMatch(w)) w
  ];
  if (words.isEmpty) return null;
  final numbers = _numbers(said);

  /// 0 when all of [name] was said, more when a usual form was left out.
  int? fit(String name, String maker) {
    final own = [
      for (final w in _split(name))
        // Units and single letters after a number say nothing.
        if (w.length > 1 && !_digit.hasMatch(w) && !const {'kg', 'ml', 'gab'}.contains(w)) w
    ];
    final all = [...own, ..._split(maker)];
    if (own.isEmpty || !words.every((w) => all.any((o) => _sameWord(w, o)))) return null;
    if (!_numbers(name).containsAll(numbers)) return null;
    var worst = 0;
    final rice = own.any((w) => RegExp(r'^(risi|rice|рис)$').hasMatch(w));
    for (final w in own) {
      if (words.any((x) => _sameWord(x, w)) || rice && _whiteRice.hasMatch(w)) continue;
      final usual = _usual.indexWhere((u) => u.hasMatch(w));
      if (usual < 0) return null;
      if (usual + 1 > worst) worst = usual + 1;
    }
    return worst;
  }

  final common = <(int, Product)>[
    for (final p in found)
      if (_isCommon(p))
        if (_names(p).map((n) => fit(n, '')).nonNulls case final fits when fits.isNotEmpty)
          (fits.reduce(math.min), p)
  ];
  if (common.isNotEmpty) {
    final best = common.map((c) => c.$1).reduce(math.min);
    final same = common.where((c) => c.$1 == best);
    return same.length == 1 ? same.first.$2 : null;
  }
  final exact = [
    for (final p in found)
      if (!_isCommon(p) && fit(p.name, p.manufacturer ?? '') == 0) p
  ];
  if (exact.isEmpty) return null;
  // The same name from several makers only counts when the values agree.
  final kcal = exact.first.per100.kcal;
  return exact.every((p) => (p.per100.kcal - kcal).abs() <= kcal * 0.1) ? exact.first : null;
}
