// Finds the products of a spoken meal. Simple sentences ("100 g of white
// bread") need only the product search; the rest goes to the AI, and its foods
// take their values from the product list where they are in it.
import 'dart:async';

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
    p != null && (p.category == ProductCategory.drinks || p.category == ProductCategory.dairy)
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
    // "Apple and banana" is one of each.
    SpokenUnit.none => common && p.category == ProductCategory.vegetablesFruit || p.weightEstimated,
    _ => false,
  };
  return known ? f.amount * one : null;
}

bool _isCommon(Product p) => (p.manufacturer ?? '').isEmpty && basicFoods.containsKey(p.name);

List<String> _names(Product p) => [p.name, if (_isCommon(p)) ...basicFoods[p.name]!];

const _small = {'ar', 'un', 'no', 'bez', 'with', 'and', 'of', 'the', 'с', 'и', 'из', 'на', 'в'};
final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

List<List<String>> _wordsOf(String name) => searchWords([
      for (final m in _word.allMatches(name.replaceAll(RegExp("['’]"), '')))
        if (!_small.contains(m[0]!.toLowerCase())) m[0]!
    ].join(' '));

/// The product that was certainly meant: every word of its name was said, so
/// "rice" is neither white nor brown rice. Null when it isn't clear.
Product? certainProduct(String said, List<Product> found) {
  final words = _wordsOf(said);
  if (words.isEmpty) return null;
  bool saidWord(String w) => words.any((group) => group.indexed.any((a) =>
      a.$2.contains(' ') ? a.$1 == 0 && a.$2.split(' ').any(w.startsWith) : w.startsWith(a.$2)));
  bool covered(String name) {
    final parts = [
      for (final m in _word.allMatches(normalizeText(name).replaceAll(RegExp("['’]"), '')))
        if (!_small.contains(m[0]!) && !RegExp(r'^\d').hasMatch(m[0]!)) m[0]!
    ];
    // Units and other single letters after a number say nothing.
    parts.removeWhere((w) => w.length < 2 || const {'kg', 'ml', 'gab'}.contains(w));
    return parts.isNotEmpty && parts.every(saidWord);
  }

  final fits = [
    for (final p in found)
      if (_names(p).any(covered)) p
  ];
  if (fits.isEmpty) return null;
  final common = fits.where(_isCommon).firstOrNull;
  if (common != null) return common;
  // The same name from several makers only counts when the values agree.
  final kcal = fits.first.per100.kcal;
  return fits.every((p) => (p.per100.kcal - kcal).abs() <= kcal * 0.1) ? fits.first : null;
}
