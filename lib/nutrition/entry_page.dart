// Amount and meal of a product (FP-21), and editing of an entry (FP-22).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'estimate_page.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'nutrition_page.dart';
import 'basic_foods.dart';

Future<void> openProduct(BuildContext context, Product p,
        {required DateTime day, required Meal meal, bool replace = false, Rec? last}) {
  final route = MaterialPageRoute<void>(builder: (_) => EntryPage(product: p, day: day, meal: meal, last: last));
  final nav = Navigator.of(context);
  return replace ? nav.pushReplacement(route) : nav.push(route);
}

/// Opens an existing diary entry for editing.
Future<void> openEntry(BuildContext context, Rec entry) {
  final row = context.dataNow.row(T.products, entry['product_id'] as String?);
  final day = DateTime.parse(entry['entry_date'] as String);
  return Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => entry['source'] == 'ai'
        ? EstimatePage.edit(entry: entry)
        : EntryPage(
            product: row != null ? Product.fromRow(row) : productFromEntry(entry),
            day: day,
            meal: Meal.of(entry['meal']),
            entry: entry,
          ),
  ));
}

/// When the product isn't on this phone, its values are worked out from the
/// entry. An entry in portions keeps that unit: one portion counts as 100 g.
Product productFromEntry(Rec e) {
  final amount = (e['amount'] as num).toDouble();
  final portion = e['unit'] == 'portion';
  final n = Nutrients.ofEntry(e);
  final k = portion ? 1 / amount : 100 / amount;
  return Product.fromRow({
    'id': e['id'],
    'original_id': e['product_id'],
    'name': e['name'],
    'category': 'other',
    'kcal_100g': n.kcal * k,
    'protein_100g': n.protein * k,
    'carbs_100g': n.carbs * k,
    'fat_100g': n.fat * k,
    'serving_g': portion ? 100 : null,
    'derived': true,
  });
}

class EntryPage extends StatefulWidget {
  const EntryPage(
      {super.key, required this.product, required this.day, required this.meal, this.entry, this.last});
  final Product product;
  final DateTime day;
  final Meal meal;
  final Rec? entry;

  /// How much of it was eaten the last time.
  final Rec? last;

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  late final Product _p = widget.product;
  late final Rec? _from = widget.entry ?? widget.last;
  late bool _portions = _from != null
      ? _from['unit'] == 'portion' && _p.servingG != null
      : _p.servingG != null;
  late Meal _meal = widget.meal;
  late DateTime _day = widget.day;
  final _amount = TextEditingController();
  bool _touched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_touched && _amount.text.isEmpty) {
      final start = _from?['amount'] as num? ?? (_portions ? 1 : 100);
      _amount.text = _plain(start);
      _amount.selection = TextSelection(baseOffset: 0, extentOffset: _amount.text.length);
    }
  }

  String _plain(num v) => fmt(context, v, decimals: 1).replaceAll(RegExp(r'[^\d,.]'), '');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _value =>
      _portions ? parseIn(_amount.text, 0.5, 20) : parseIn(_amount.text, 1, 5000);

  Future<void> _save() async {
    setState(() => _touched = true);
    final v = _value;
    if (v == null) return;
    final data = context.dataNow;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await data.saveProductEntry(
      entryId: widget.entry?['id'] as String?,
      product: _p,
      amount: v,
      portions: _portions,
      meal: _meal,
      day: _day,
    );
    nav.popUntil((r) => r.isFirst);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.msgSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final v = _value;
    final grams = v == null ? 0.0 : (_portions ? v * _p.servingG! : v);
    final n = _p.forGrams(grams);
    final error = _touched && v == null
        ? l.errField(l.amount, _portions ? l.ruleAmountPortion : l.ruleAmountG)
        : null;
    Widget cell(String label, double value, Color color) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(height: 4, width: 28, color: color),
            const SizedBox(height: 6),
            Text('${fmt(context, value, decimals: 1)} ${l.unitG}', style: numberStyle(20, color: c.ink)),
            Text(label, style: context.text.bodySmall),
          ]),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? l.addTo(mealLabel(l, _meal)) : l.edit),
        actions: [
          if (widget.entry != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                deleteEntry(context, widget.entry!);
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(padding: pagePadding(context, top: 8, bottom: 24), children: [
        Text(foodName(context, _p.name), style: context.text.headlineSmall),
        if ((_p.manufacturer ?? '').isNotEmpty)
          Text(_p.manufacturer!, style: context.text.bodySmall),
        if (_p.row['source'] == 'open_food_facts')
          Text(l.fromOpenFoodFacts, style: context.text.bodySmall),
        if (_p.weightEstimated) Text(l.weightEstimated, style: context.text.bodySmall),
        const SizedBox(height: 16),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(fmt(context, n.kcal), style: numberStyle(52, color: c.ink)),
                const SizedBox(width: 6),
                Text(l.unitKcal, style: context.text.titleSmall),
              ],
            ),
            const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              cell(l.protein, n.protein, c.protein),
              const SizedBox(width: 8),
              cell(l.carbs, n.carbs, c.carbs),
              const SizedBox(width: 8),
              cell(l.fat, n.fat, c.fat),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _amount,
          autofocus: widget.entry == null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: numberStyle(28, color: c.ink),
          decoration: InputDecoration(
              labelText: l.amount,
              suffixText: _portions ? l.portionsShort : l.unitG,
              errorText: error),
          onChanged: (_) => setState(() => _touched = true),
          onSubmitted: (_) => _save(),
        ),
        if (_p.servingG != null && _p.row['derived'] != true) ...[
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: true, label: Text(_p.weightEstimated
                      ? l.unitPortionAbout(_p.servingG!)
                      : l.unitPortion(_p.servingG!))),
              ButtonSegment(value: false, label: Text(l.unitG)),
            ],
            selected: {_portions},
            onSelectionChanged: (s) {
              final old = _value;
              setState(() {
                _portions = s.first;
                if (old != null) {
                  _amount.text = _plain(
                      round1(_portions ? old / _p.servingG! : old * _p.servingG!));
                }
              });
            },
          ),
        ],
        const SizedBox(height: 20),
        MealPicker(value: _meal, onChanged: (m) => setState(() => _meal = m)),
        const SizedBox(height: 12),
        DayField(day: _day, onChanged: (d) => setState(() => _day = d)),
        const SizedBox(height: 24),
        FilledButton(
            onPressed: _save,
            child: Text(widget.entry == null ? l.addToDiary : l.saveChanges)),
      ]),
    );
  }
}

class MealPicker extends StatelessWidget {
  const MealPicker({super.key, required this.value, required this.onChanged});
  final Meal value;
  final ValueChanged<Meal> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Wrap(spacing: 6, runSpacing: 2, children: [
      for (final m in Meal.values)
        ChoiceChip(
          label: Text(mealLabel(l, m)),
          selected: m == value,
          labelStyle:
              TextStyle(color: m == value ? context.colors.surface : context.colors.ink),
          onSelected: (_) => onChanged(m),
        ),
    ]);
  }
}

/// Entry date: today or up to 30 days back (4.3.).
class DayField extends StatelessWidget {
  const DayField({super.key, required this.day, required this.onChanged});
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final today = context.data.today;
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today_outlined, size: 18),
        label: Text(day == today ? context.l10n.today : formatDate(day)),
        onPressed: () async {
          final d = await showDatePicker(
              context: context,
              initialDate: day,
              firstDate: addDays(today, -30),
              lastDate: today);
          if (d != null) onChanged(d);
        },
      ),
    );
  }
}
