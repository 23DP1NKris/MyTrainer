// Nutrition data and the daily summary (IZ-01, FP-21, FP-26).
import '../data/app_data.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../profile/profile.dart';

enum Meal {
  breakfast,
  lunch,
  dinner,
  snack;

  static Meal of(Object? db) => values.asNameMap()[db] ?? snack;

  /// The default meal for the time of day.
  static Meal at(DateTime t) => switch (t.hour) {
        >= 4 && < 11 => breakfast,
        >= 11 && < 16 => lunch,
        >= 17 && < 22 => dinner,
        _ => snack,
      };
}

enum ProductCategory {
  dairy('dairy'),
  meatFish('meat_fish'),
  grainsBread('grains_bread'),
  vegetablesFruit('vegetables_fruit'),
  drinks('drinks'),
  sweetsSnacks('sweets_snacks'),
  readyMeals('ready_meals'),
  other('other');

  const ProductCategory(this.db);
  final String db;
  static ProductCategory of(Object? db) =>
      values.firstWhere((c) => c.db == db, orElse: () => other);
}

double _num(Object? v) => v is num ? v.toDouble() : double.parse('$v');
double round1(double v) => (v * 10).roundToDouble() / 10;

/// Energy and macronutrients of anything: an entry, a meal, a day.
class Nutrients {
  const Nutrients(this.kcal, this.protein, this.carbs, this.fat);
  static const zero = Nutrients(0, 0, 0, 0);

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  factory Nutrients.ofEntry(Rec r) =>
      Nutrients(_num(r['kcal']), _num(r['protein_g']), _num(r['carbs_g']), _num(r['fat_g']));

  Nutrients operator +(Nutrients o) =>
      Nutrients(kcal + o.kcal, protein + o.protein, carbs + o.carbs, fat + o.fat);
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.per100,
    this.manufacturer,
    this.barcode,
    this.servingG,
    this.status = 'approved',
    this.row = const {},
  });

  final String id;
  final String name;
  final String? manufacturer;
  final String? barcode;
  final ProductCategory category;
  final Nutrients per100;
  final int? servingG;
  final String status;
  final Rec row;

  /// The maker gives values for a portion but not its weight.
  bool get weightEstimated => row['weight_estimated'] == true && servingG != null;

  factory Product.fromRow(Rec r) => Product(
        id: r['id'] as String,
        name: r['name'] as String,
        manufacturer: r['manufacturer'] as String?,
        barcode: r['barcode'] as String?,
        category: ProductCategory.of(r['category']),
        per100: Nutrients(_num(r['kcal_100g']), _num(r['protein_100g']), _num(r['carbs_100g']),
            _num(r['fat_100g'])),
        servingG: (r['serving_g'] as num?)?.toInt(),
        status: r['status'] as String? ?? 'approved',
        row: r,
      );

  /// Entry value = value per 100 g × grams / 100; energy is rounded to a
  /// whole number, macronutrients to one decimal (table 3.1).
  Nutrients forGrams(double g) => Nutrients(
        (per100.kcal * g / 100).roundToDouble(),
        round1(per100.protein * g / 100),
        round1(per100.carbs * g / 100),
        round1(per100.fat * g / 100),
      );
}

/// Everything the day view shows (IZ-01).
class DaySummary {
  DaySummary({required this.eaten, required this.waterMl, required this.meals, this.goals});
  final Nutrients eaten;
  final int waterMl;
  final Map<Meal, List<Rec>> meals;
  final NutritionGoals? goals;

  double mealKcal(Meal m) => sumNutrients(meals[m]!).kcal;

  /// Within ±10 % of the energy goal; such days count in the discipline index.
  bool get onTarget => goals != null && isOnTarget(eaten.kcal, goals!.kcal);
}

bool isOnTarget(double kcal, int goal) => kcal >= goal * 0.9 && kcal <= goal * 1.1;

Nutrients sumNutrients(Iterable<Rec> entries) =>
    entries.fold(Nutrients.zero, (s, r) => s + Nutrients.ofEntry(r));

DateTime dayOnly(DateTime t) => DateTime(t.year, t.month, t.day);

/// Calendar days, unaffected by the hour lost or gained at a clock change.
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

String _created(Rec r) => r['created_at'] as String? ?? '';

/// PZ-02 (FP-16): the macros' energy, when it is more than 10 % off the goal.
int? mismatchedMacroKcal(int kcal, int protein, int carbs, int fat) {
  final sum = protein * 4 + carbs * 4 + fat * 9;
  return (sum - kcal).abs() > kcal * 0.1 ? sum : null;
}

/// The user's food diary on top of [AppData].
extension Diary on AppData {
  DateTime get today => dayOnly(now());

  NutritionGoals? goalsOn(DateTime day) {
    final all = rows(T.goals).toList()
      ..sort((a, b) {
        final c = (a['valid_from'] as String).compareTo(b['valid_from'] as String);
        return c != 0 ? c : _created(a).compareTo(_created(b));
      });
    if (all.isEmpty) return null;
    final d = dbDate(day);
    final valid = all.where((g) => (g['valid_from'] as String).compareTo(d) <= 0);
    return NutritionGoals.fromRow(valid.isEmpty ? all.first : valid.last);
  }

  Iterable<Rec> foodOn(DateTime day) {
    final d = dbDate(day);
    return rows(T.food).where((r) => r['entry_date'] == d);
  }

  List<Rec> waterOn(DateTime day) => rows(T.water)
      .where((r) => dayOnly(DateTime.parse(r['consumed_at'] as String).toLocal()) == day)
      .toList()
    ..sort((a, b) => (a['consumed_at'] as String).compareTo(b['consumed_at'] as String));

  DaySummary summary(DateTime day) {
    final entries = foodOn(day).toList()..sort((a, b) => _created(a).compareTo(_created(b)));
    return DaySummary(
      eaten: sumNutrients(entries),
      waterMl: waterOn(day).fold(0, (s, r) => s + (r['amount_ml'] as num).toInt()),
      goals: goalsOn(day),
      meals: {
        for (final m in Meal.values)
          m: entries.where((r) => Meal.of(r['meal']) == m).toList(),
      },
    );
  }

  /// FP-21 / FP-22: adds an entry, or changes [entryId].
  Future<void> saveProductEntry({
    String? entryId,
    required Product product,
    required double amount,
    required bool portions,
    required Meal meal,
    required DateTime day,
  }) async {
    final grams = portions ? amount * product.servingG! : amount;
    final n = product.forGrams(grams);
    // Values worked out from an old entry are not a real product.
    final derived = product.row['derived'] == true;
    if (!derived) {
      await cache(T.products, [
        {...product.row, 'used_at': now().toUtc().toIso8601String()}
      ]);
    }
    await put(T.food, [
      {
        'id': entryId ?? newId(),
        'product_id': derived ? product.row['original_id'] : product.id,
        'source': 'product',
        'name': product.name,
        'entry_date': dbDate(day),
        'meal': meal.name,
        'amount': amount,
        'unit': portions ? 'portion' : 'g',
        ..._values(n),
      }
    ]);
  }

  /// FP-24: an AI estimate the user has confirmed.
  Future<void> saveEstimate({
    String? entryId,
    required String name,
    required double grams,
    required Nutrients nutrients,
    required Meal meal,
    required DateTime day,
  }) =>
      put(T.food, [
        {
          'id': entryId ?? newId(),
          'product_id': null,
          'source': 'ai',
          'name': name,
          'entry_date': dbDate(day),
          'meal': meal.name,
          'amount': grams,
          'unit': 'g',
          ..._values(nutrients),
        }
      ]);

  /// FP-25. Water for an earlier day is stored at noon of that day.
  Future<void> addWater(int ml, DateTime day) {
    final t = day == today ? now() : day.add(const Duration(hours: 12));
    return put(T.water, [
      {'id': newId(), 'amount_ml': ml, 'consumed_at': t.toUtc().toIso8601String()}
    ]);
  }

  /// FP-16. Earlier goals stay, because past days are judged by them.
  Future<void> saveGoals(NutritionGoals g) {
    final d = dbDate(today);
    final existing = rows(T.goals).where((r) => r['valid_from'] == d).firstOrNull;
    return put(T.goals, [
      {'id': existing?['id'] ?? newId(), 'valid_from': d, ...g.toRow()}
    ]);
  }

  /// Products used in the last 90 days, the most recent first (FP-55).
  List<Product> recentProducts() {
    final limit = now().toUtc().subtract(const Duration(days: 90)).toIso8601String();
    final used = rows(T.products)
        .where((r) => (r['used_at'] as String? ?? '').compareTo(limit) >= 0)
        .toList()
      ..sort((a, b) => (b['used_at'] as String).compareTo(a['used_at'] as String));
    return used.map(Product.fromRow).toList();
  }
}

Map<String, double> _values(Nutrients n) =>
    {'kcal': n.kcal, 'protein_g': n.protein, 'carbs_g': n.carbs, 'fat_g': n.fat};

/// Search ignores case and diacritics ("kefirs" finds "Kefīrs"), like
/// normalize_text() in the database.
String normalizeText(String s) {
  const from = 'āčēģīķļņōŗšūžё';
  const to = 'acegiklnorsuzе';
  final b = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = from.indexOf(c);
    b.write(i < 0 ? c : to[i]);
  }
  return b.toString();
}

/// EAN-8, UPC-A or EAN-13 with a correct check digit (FP-29).
bool isValidBarcode(String code) {
  if (!RegExp(r'^(\d{8}|\d{12}|\d{13})$').hasMatch(code)) return false;
  var sum = 0;
  for (var i = 1; i < code.length; i++) {
    sum += int.parse(code[code.length - 1 - i]) * (i.isOdd ? 3 : 1);
  }
  return (10 - sum % 10) % 10 == int.parse(code[code.length - 1]);
}
