// The AI estimate as an editable form (IZ-03, FP-24). Nothing is saved until
// the user confirms.
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'entry_page.dart';
import 'food_words.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'nutrition_page.dart';
import 'product_repository.dart';
import 'basic_foods.dart';

class EstimatePage extends StatefulWidget {
  const EstimatePage(
      {super.key, required this.estimate, required this.photo, required this.day, required this.meal, this.repository})
      : entry = null;
  const EstimatePage.edit({super.key, required Rec this.entry})
      : estimate = null,
        photo = null,
        day = null,
        meal = null,
        repository = null;

  final FoodEstimate? estimate;
  final Uint8List? photo;
  final DateTime? day;
  final Meal? meal;
  final Rec? entry;
  final ProductRepository? repository;

  @override
  State<EstimatePage> createState() => _EstimatePageState();
}

class _EstimatePageState extends State<EstimatePage> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    for (final k in ['name', 'grams', 'kcal', 'protein', 'carbs', 'fat']) k: TextEditingController()
  };
  late Meal _meal = widget.meal ?? Meal.of(widget.entry!['meal']);
  late DateTime _day = widget.day ?? DateTime.parse(widget.entry!['entry_date'] as String);
  bool _filled = false;

  /// Values of one gram, so a new amount changes the energy and nutrients too.
  Nutrients _perGram = const Nutrients(0, 0, 0, 0);

  /// Foods of the photo that the user didn't eat, and how much of the rest.
  final _left = <int>{};
  double? _part = 1;
  List<Product> _found = const [];

  @override
  void initState() {
    super.initState();
    _findProduct();
  }

  /// A recognised brand product may be in the list with its exact values.
  Future<void> _findProduct() async {
    final words = searchWords(widget.estimate?.product ?? '');
    if (words.isEmpty || widget.repository == null) return;
    try {
      final found = await widget.repository!.search(words, null);
      if (mounted) setState(() => _found = found.take(3).toList());
    } catch (_) {
      // The estimate is usable without it.
    }
  }

  String _text(num v) =>
      _bare(fmt(context, v, decimals: 1).replaceAll(RegExp(r'[^\d,.]'), ''));

  void _readPerGram() {
    double v(String k) => parseDecimal(_fields[k]!.text) ?? 0;
    final g = v('grams');
    if (g > 0) {
      _perGram = Nutrients(v('kcal') / g, v('protein') / g, v('carbs') / g, v('fat') / g);
    }
  }

  void _scale(double grams) {
    _fields['kcal']!.text = _text((_perGram.kcal * grams).round());
    _fields['protein']!.text = _text(round1(_perGram.protein * grams));
    _fields['carbs']!.text = _text(round1(_perGram.carbs * grams));
    _fields['fat']!.text = _text(round1(_perGram.fat * grams));
  }

  /// Fills the fields from the foods that were eaten.
  void _recount() {
    final e = widget.estimate!;
    var grams = e.grams;
    var n = e.nutrients;
    if (_left.isNotEmpty) {
      final eaten = [
        for (final (i, item) in e.items.indexed)
          if (!_left.contains(i)) item
      ];
      double sum(double Function(FoodItem) of) => eaten.fold(0, (s, i) => s + of(i));
      grams = sum((i) => i.grams);
      n = Nutrients(sum((i) => i.nutrients.kcal), sum((i) => i.nutrients.protein),
          sum((i) => i.nutrients.carbs), sum((i) => i.nutrients.fat));
    }
    if (grams <= 0) return;
    _perGram = Nutrients(n.kcal / grams, n.protein / grams, n.carbs / grams, n.fat / grams);
    final amount = (grams * (_part ?? 1)).roundToDouble();
    _fields['grams']!.text = _text(amount);
    _scale(amount);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final e = widget.estimate;
    final r = widget.entry;
    final n = e?.nutrients ?? Nutrients.ofEntry(r!);
    _fields['name']!.text = e?.name ?? r!['name'] as String;
    _fields['grams']!.text = _text(e?.grams ?? r!['amount'] as num);
    _fields['kcal']!.text = _text(n.kcal.round());
    _fields['protein']!.text = _text(n.protein);
    _fields['carbs']!.text = _text(n.carbs);
    _fields['fat']!.text = _text(n.fat);
    _readPerGram();
  }

  /// English groups thousands with a comma, which would read as a decimal.
  String _bare(String s) =>
      Localizations.localeOf(context).languageCode == 'en' ? s.replaceAll(',', '') : s;

  @override
  void dispose() {
    for (final f in _fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    double v(String k) => parseDecimal(_fields[k]!.text)!;
    final nav = Navigator.of(context);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await context.dataNow.saveEstimate(
      entryId: widget.entry?['id'] as String?,
      name: _fields['name']!.text.trim(),
      grams: v('grams'),
      nutrients: Nutrients(v('kcal').roundToDouble(), v('protein'), v('carbs'), v('fat')),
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
    final e = widget.estimate;
    Widget number(String key, String label, double min, double max) => TextFormField(
          controller: _fields[key],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          onChanged: (text) {
            if (key != 'grams') return _readPerGram();
            final grams = parseIn(text, min, max);
            if (grams != null) _scale(grams);
            if (_part != null) setState(() => _part = null);
          },
          validator: (v) => parseIn(v ?? '', min, max) == null
              ? l.errField(label, l.ruleDecimal(fmt(context, min), fmt(context, max)))
              : null,
        );
    Widget pair(List<Widget> children) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, w) in children.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: w),
            ]
          ],
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(e == null ? l.edit : l.recognitionTitle),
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
      body: Form(
        key: _form,
        child: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
          if (widget.photo != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(widget.photo!, height: 190, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _fields['name'],
            maxLength: 100,
            decoration: InputDecoration(labelText: l.recognisedFood, counterText: ''),
            validator: (v) => (v ?? '').trim().isEmpty
                ? l.errField(l.recognisedFood, l.ruleRequired)
                : null,
          ),
          if (e != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: e.confidence < 0.5
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.warning_amber_rounded, size: 20, color: context.colors.error),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(
                              '${l.aiConfidence((e.confidence * 100).round())}. '
                              '${l.aiLowConfidence}',
                              style: context.text.bodyMedium)),
                    ])
                  : Text(l.aiConfidence((e.confidence * 100).round()),
                      style: context.text.bodySmall),
            ),
          const SizedBox(height: 16),
          if (_found.isNotEmpty) ...[
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.productFound, style: context.text.titleSmall),
                Text(l.productFoundHint, style: context.text.bodySmall),
                for (final p in _found)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(foodName(context, p.name)),
                    subtitle: (p.manufacturer ?? '').isEmpty ? null : Text(p.manufacturer!),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => EntryPage(product: p, day: _day, meal: _meal))),
                  ),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          if (e != null && e.items.length > 1) ...[
            Panel(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.recognisedItems, style: context.text.titleSmall),
                for (final (i, item) in e.items.indexed)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.name),
                    subtitle: Text('${fmt(context, item.grams)} ${l.unitG} · '
                        '${fmt(context, item.nutrients.kcal)} ${l.unitKcal}'),
                    value: !_left.contains(i),
                    // One food has to stay.
                    onChanged: !_left.contains(i) && _left.length == e.items.length - 1
                        ? null
                        : (on) => setState(() {
                              on! ? _left.remove(i) : _left.add(i);
                              _recount();
                            }),
                  ),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          if (e != null) ...[
            Text(l.eatenPart, style: context.text.titleSmall),
            ChoiceRow<double?>(
              values: const [0.25, 0.5, 0.75, 1],
              selected: _part,
              label: (p) => switch (p) { 0.25 => '¼', 0.5 => '½', 0.75 => '¾', _ => l.eatenAll },
              onSelected: (p) => setState(() {
                _part = p;
                _recount();
              }),
            ),
            const SizedBox(height: 12),
          ],
          pair([number('grams', '${l.amount}, ${l.unitG}', 1, 5000), number('kcal', l.energyShort, 0, 5000)]),
          const SizedBox(height: 12),
          // Three narrow fields would cut off the longer names.
          number('protein', '${l.protein}, ${l.unitG}', 0, 1000),
          const SizedBox(height: 12),
          pair([number('carbs', '${l.carbs}, ${l.unitG}', 0, 1000), number('fat', '${l.fat}, ${l.unitG}', 0, 1000)]),
          const SizedBox(height: 16),
          MealPicker(value: _meal, onChanged: (m) => setState(() => _meal = m)),
          const SizedBox(height: 10),
          DayField(day: _day, onChanged: (d) => setState(() => _day = d)),
          const SizedBox(height: 16),
          if (e != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l.aiApproximate, style: context.text.bodySmall),
            ),
          FilledButton(onPressed: _save, child: Text(e == null ? l.saveChanges : l.addToDiary)),
          if (e != null)
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        ]),
      ),
    );
  }
}
