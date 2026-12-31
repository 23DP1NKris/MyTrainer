// Logging again what was eaten before: the foods most used at a meal, the
// latest ones, and a whole meal of the day before.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../profile/profile.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'basic_foods.dart';
import 'entry_page.dart';
import 'estimate_page.dart';
import 'nutrition.dart';
import 'product_repository.dart';

/// Diary entries to repeat, each food once with its latest amount.
typedef QuickFoods = ({List<Rec> often, List<Rec> recent});

extension Repeating on AppData {
  QuickFoods quickFoods(Meal meal) {
    final from = dbDate(addDays(today, -60));
    String at(Rec r) => '${r['entry_date']} ${r['created_at']}';
    final entries = rows(T.food)
        .where((r) => (r['entry_date'] as String).compareTo(from) >= 0)
        .toList()
      ..sort((a, b) => at(b).compareTo(at(a)));
    final latest = <Object, Rec>{}, here = <Object, Rec>{}, times = <Object, int>{};
    for (final r in entries) {
      final food = (r['product_id'] ?? r['name']) as Object;
      latest.putIfAbsent(food, () => r);
      if (Meal.of(r['meal']) != meal) continue;
      here.putIfAbsent(food, () => r);
      times.update(food, (n) => n + 1, ifAbsent: () => 1);
    }
    final often = here.keys.where((f) => times[f]! > 1).toList()
      ..sort((a, b) {
        final c = times[b]!.compareTo(times[a]!);
        return c != 0 ? c : at(here[b]!).compareTo(at(here[a]!));
      });
    final top = often.take(5).toSet();
    return (
      often: [for (final f in top) here[f]!],
      recent: [
        for (final e in latest.entries)
          if (!top.contains(e.key)) e.value
      ].take(25).toList(),
    );
  }

  List<Rec> mealOn(DateTime day, Meal meal) =>
      foodOn(day).where((r) => Meal.of(r['meal']) == meal).toList();

  /// Adds [entries] once more and gives the numbers of the new ones.
  Future<List<String>> logAgain(List<Rec> entries, {required DateTime day, required Meal meal}) async {
    final ids = [for (final _ in entries) newId()];
    await put(T.food, [
      for (final (i, r) in entries.indexed)
        {
          for (final k in const ['product_id', 'source', 'name', 'amount', 'unit', 'kcal', 'protein_g', 'carbs_g', 'fat_g'])
            k: r[k],
          'id': ids[i],
          'entry_date': dbDate(day),
          'meal': meal.name,
        }
    ]);
    return ids;
  }
}

/// Logs [entries] again, with a way back.
Future<void> logAgain(BuildContext context, List<Rec> entries, String text,
    {required DateTime day, required Meal meal}) async {
  final data = context.dataNow;
  final messenger = ScaffoldMessenger.of(context);
  final ids = await data.logAgain(entries, day: day, meal: meal);
  if (!context.mounted) return;
  showUndo(context, text, messenger: messenger, () async {
    for (final id in ids) {
      await data.delete(T.food, id);
    }
  });
}

/// A food eaten before: + adds the same amount, a tap opens it first.
class QuickFoodRow extends StatelessWidget {
  const QuickFoodRow({super.key, required this.entry, required this.day, required this.meal});
  final Rec entry;
  final DateTime day;
  final Meal meal;

  void _open(BuildContext context) {
    if (entry['source'] == 'ai') {
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => EstimatePage(
              estimate: FoodEstimate(entry['name'] as String, (entry['amount'] as num).toDouble(),
                  Nutrients.ofEntry(entry), 1),
              photo: null,
              day: day,
              meal: meal)));
      return;
    }
    final row = context.dataNow.row(T.products, entry['product_id'] as String?);
    openProduct(context, row != null ? Product.fromRow(row) : productFromEntry(entry),
        day: day, meal: meal, last: entry);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = foodName(context, entry['name'] as String);
    final amount = fmt(context, entry['amount'] as num, decimals: 1);
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: context.text.bodyLarge),
              Text('$amount ${entry['unit'] == 'portion' ? l.portionsShort : l.unitG}',
                  style: context.text.bodySmall),
            ]),
          ),
          const SizedBox(width: 12),
          Text(fmt(context, entry['kcal'] as num),
              style: numberStyle(18, color: context.colors.ink)),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l.quickAdd(name),
            onPressed: () => logAgain(context, [entry], l.quickAdded(name), day: day, meal: meal),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ]),
      ),
    );
  }
}
