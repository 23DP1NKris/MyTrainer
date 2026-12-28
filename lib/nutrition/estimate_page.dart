// The AI estimate as an editable form (IZ-03, FP-24). Nothing is saved until
// the user confirms.
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'entry_page.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'nutrition_page.dart';
import 'product_repository.dart';

class EstimatePage extends StatefulWidget {
  const EstimatePage(
      {super.key, required this.estimate, required this.photo, required this.day, required this.meal})
      : entry = null;
  const EstimatePage.edit({super.key, required Rec this.entry})
      : estimate = null,
        photo = null,
        day = null,
        meal = null;

  final FoodEstimate? estimate;
  final Uint8List? photo;
  final DateTime? day;
  final Meal? meal;
  final Rec? entry;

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final e = widget.estimate;
    final r = widget.entry;
    final n = e?.nutrients ?? Nutrients.ofEntry(r!);
    String t(num v) =>
        fmt(context, v, decimals: 1).replaceAll(RegExp(r'[^\d,.]'), '');
    _fields['name']!.text = e?.name ?? r!['name'] as String;
    _fields['grams']!.text = _bare(t(e?.grams ?? r!['amount'] as num));
    _fields['kcal']!.text = _bare(t(n.kcal.round()));
    _fields['protein']!.text = t(n.protein);
    _fields['carbs']!.text = t(n.carbs);
    _fields['fat']!.text = t(n.fat);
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
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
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
          pair([number('grams', '${l.amount}, ${l.unitG}', 1, 5000), number('kcal', l.energyShort, 0, 5000)]),
          const SizedBox(height: 12),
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
