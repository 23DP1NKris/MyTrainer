// Fields and checks of a product (3.1.–3.7., FP-29, FP-30); used for new
// products and by moderators.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../data/local_store.dart';
import '../l10n/app_localizations.dart';
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'labels.dart';
import 'nutrition.dart';

final _text = RegExp(r'^[\p{L}\d\s,.\-%()]+$', unicode: true);

class ProductForm extends StatefulWidget {
  const ProductForm({super.key, required this.initial});
  final Rec initial;

  @override
  State<ProductForm> createState() => ProductFormState();
}

class ProductFormState extends State<ProductForm> {
  final _form = GlobalKey<FormState>();
  final Map<String, TextEditingController> _c = {};
  ProductCategory? _category;
  String? _macroError;

  static const _numbers = ['kcal_100g', 'protein_100g', 'carbs_100g', 'fat_100g'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isNotEmpty) return;
    for (final k in ['name', 'manufacturer', 'barcode', 'serving_g']) {
      _c[k] = TextEditingController(text: widget.initial[k]?.toString() ?? '');
    }
    for (final k in _numbers) {
      final v = widget.initial[k];
      _c[k] = TextEditingController(
          text: v == null ? '' : fmt(context, num.parse('$v'), decimals: 1));
    }
    final cat = widget.initial['category'];
    _category = cat == null ? null : ProductCategory.of(cat);
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// The checked columns, or null after showing what is wrong.
  Rec? read() {
    final l = context.l10n;
    setState(() => _macroError = null);
    if (!_form.currentState!.validate()) return null;
    final v = {for (final k in _numbers) k: parseDecimal(_c[k]!.text)!};
    if (v['protein_100g']! + v['carbs_100g']! + v['fat_100g']! > 100.0001) {
      setState(() => _macroError = l.errMacroSum);
      return null;
    }
    String? opt(String k) => _c[k]!.text.trim().isEmpty ? null : _c[k]!.text.trim();
    return {
      'name': _c['name']!.text.trim(),
      'manufacturer': opt('manufacturer'),
      'barcode': opt('barcode'),
      'category': _category!.db,
      'serving_g': opt('serving_g') == null ? null : int.parse(opt('serving_g')!),
      ...v,
    };
  }

  String? _checkText(AppLocalizations l, String field, String v, int min, int max) {
    final s = v.trim();
    if (s.isEmpty) return min == 0 ? null : l.errField(field, l.ruleRequired);
    if (s.length < min || s.length > max) return l.errField(field, l.ruleLength(min, max));
    return _text.hasMatch(s) ? null : l.errField(field, l.ruleProductText);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const gap = SizedBox(height: 12);
    Widget number(String key, String label, double max) => TextFormField(
          controller: _c[key],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          validator: (v) => (v ?? '').trim().isEmpty
              ? l.errField(label, l.ruleRequired)
              : parseIn(v!, 0, max) == null
                  ? l.errField(label, l.ruleDecimal('0', fmt(context, max)))
                  : null,
        );
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(
          controller: _c['name'],
          maxLength: 100,
          decoration: InputDecoration(labelText: l.productName, counterText: ''),
          validator: (v) => _checkText(l, l.productName, v ?? '', 2, 100),
        ),
        gap,
        TextFormField(
          controller: _c['manufacturer'],
          maxLength: 60,
          decoration: InputDecoration(
              labelText: l.manufacturer, helperText: l.optionalField, counterText: ''),
          validator: (v) => _checkText(l, l.manufacturer, v ?? '', 0, 60),
        ),
        gap,
        TextFormField(
          controller: _c['barcode'],
          maxLength: 13,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
              labelText: l.barcode, helperText: l.optionalField, counterText: ''),
          validator: (v) {
            final s = (v ?? '').trim();
            return s.isEmpty || isValidBarcode(s) ? null : l.errBarcode;
          },
        ),
        gap,
        DropdownButtonFormField<ProductCategory>(
          initialValue: _category,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.category),
          items: [
            for (final c in ProductCategory.values)
              DropdownMenuItem(value: c, child: Text(categoryLabel(l, c))),
          ],
          onChanged: (v) => _category = v,
          validator: (v) => v == null ? l.errField(l.category, l.ruleRequired) : null,
        ),
        SectionTitle(l.nutritionPer100),
        number('kcal_100g', l.energyKcal, 900),
        gap,
        number('protein_100g', '${l.protein}, ${l.unitG}', 100),
        gap,
        number('carbs_100g', '${l.carbs}, ${l.unitG}', 100),
        gap,
        number('fat_100g', '${l.fat}, ${l.unitG}', 100),
        if (_macroError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_macroError!,
                style: context.text.bodyMedium?.copyWith(color: context.colors.error)),
          ),
        gap,
        TextFormField(
          controller: _c['serving_g'],
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l.servingSize, helperText: l.optionalField),
          validator: (v) => (v ?? '').trim().isEmpty
              ? null
              : fieldError(l, l.servingSize, checkIntRange(v!, 1, 2000)),
        ),
      ]),
    );
  }
}
