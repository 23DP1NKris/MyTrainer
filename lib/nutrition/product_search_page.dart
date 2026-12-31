// Product search (FP-17, FP-18). Without internet it searches the products
// used on this phone (FP-55).
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'entry_page.dart';
import 'labels.dart';
import 'food_words.dart';
import 'nutrition.dart';
import 'product_form_page.dart';
import 'product_repository.dart';
import 'quick.dart';
import 'scan_page.dart';
import 'voice_food_page.dart';
import 'basic_foods.dart';

Future<void> openSearch(BuildContext context, {required DateTime day, Meal? meal}) =>
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProductSearchPage(day: day, meal: meal ?? Meal.at(DateTime.now()))));

class ProductSearchPage extends StatefulWidget {
  const ProductSearchPage({super.key, required this.day, required this.meal, this.repository});
  final DateTime day;
  final Meal meal;
  final ProductRepository? repository;

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  late final _repo = widget.repository ?? ProductRepository();
  final _query = TextEditingController();
  ProductCategory? _category;
  Timer? _debounce;
  int _request = 0;
  bool _busy = false;
  bool _offline = false;
  List<Product>? _results;

  /// The keyboard would cover the foods that are one tap away.
  late final bool _typeFirst;

  @override
  void initState() {
    super.initState();
    final quick = context.dataNow.quickFoods(widget.meal);
    _typeFirst = quick.often.isEmpty && quick.recent.isEmpty;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    final request = ++_request;
    if (q.length < 2) {
      setState(() {
        _results = null;
        _busy = false;
      });
      return;
    }
    setState(() => _busy = true);
    List<Product> found;
    var offline = false;
    // The user's own products that still wait for approval, and used ones.
    final words = searchWords(q);
    final local = context.dataNow
        .recentProducts()
        .where((p) =>
            (_category == null || p.category == _category) &&
            matchesWords(
                '${p.name} ${p.manufacturer ?? ''} ${(basicFoods[p.name] ?? const []).join(' ')}',
                words))
        .toList();
    try {
      final server = await _repo.search(words, _category);
      final ids = {for (final p in server) p.id};
      found = [...local.where((p) => p.status == 'pending' && !ids.contains(p.id)), ...server];
    } catch (_) {
      offline = true;
      found = local;
    }
    if (!mounted || request != _request) return;
    setState(() {
      _busy = false;
      _offline = offline;
      _results = found;
    });
  }

  Future<void> _open(Product p) => openProduct(context, p, day: widget.day, meal: widget.meal);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final results = _results;
    final quick = results == null ? context.data.quickFoods(widget.meal) : null;
    final meal = mealLabel(l, widget.meal);
    return Scaffold(
      appBar: AppBar(title: Text(l.addTo(mealLabel(l, widget.meal)))),
      body: Column(children: [
        Padding(
          padding: rowPadding(context, top: 4, bottom: 8),
          child: TextField(
            controller: _query,
            autofocus: _typeFirst,
            maxLength: 50,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l.searchHint,
              counterText: '',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: l.voiceFood,
                  icon: const Icon(Icons.mic),
                  onPressed: () =>
                      logFoodByVoice(context, day: widget.day, meal: widget.meal),
                ),
                IconButton(
                  tooltip: l.scanBarcode,
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () => openScanner(context,
                      day: widget.day, meal: widget.meal, barcode: true, replace: true),
                ),
              ]),
            ),
            onChanged: (_) => _changed(),
            onSubmitted: (_) => _search(),
          ),
        ),
        ChoiceRow<ProductCategory?>(
          values: const [null, ...ProductCategory.values],
          selected: _category,
          label: (c) => c == null ? l.allCategories : categoryLabel(l, c),
          onSelected: (c) {
            setState(() => _category = c);
            _search();
          },
        ),
        SizedBox(height: 2, child: _busy ? const LinearProgressIndicator() : null),
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: pagePadding(context, top: 4, bottom: 24),
            children: [
              if (_offline && results != null)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l.offlineResults, style: context.text.bodySmall)),
              if (quick != null) ...[
                if (_typeFirst && quick.recent.isEmpty) EmptyState(text: l.recentNone),
                for (final (title, foods) in [
                  (l.oftenAt(meal), quick.often),
                  (l.recentProducts, quick.recent),
                ])
                  if (foods.isNotEmpty) ...[
                    SectionTitle(title),
                    Panel(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        for (final (i, e) in foods.indexed) ...[
                          if (i > 0) const Divider(indent: 16),
                          QuickFoodRow(entry: e, day: widget.day, meal: widget.meal),
                        ],
                      ]),
                    ),
                  ],
              ],
              if (results != null && results.isEmpty && !_busy)
                _offline
                    ? EmptyState(text: l.msgNeedsInternet, action: l.retry, onAction: _search)
                    : EmptyState(
                        text: l.msgProductNotFound,
                        action: l.addProduct,
                        onAction: () => openProductForm(context,
                            day: widget.day,
                            meal: widget.meal,
                            initial: {'name': _query.text.trim()}),
                      ),
              if (results != null)
                Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  for (final (i, p) in results.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    _ProductRow(product: p, onTap: () => _open(p)),
                  ],
                ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product, required this.onTap});
  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = product;
    final sub = [
      if ((p.manufacturer ?? '').isNotEmpty) p.manufacturer!,
      if (p.status == 'pending') l.pendingApproval,
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(foodName(context, p.name), style: context.text.bodyLarge),
              if (sub.isNotEmpty) Text(sub, style: context.text.bodySmall),
            ]),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(fmt(context, p.weightEstimated ? p.forGrams(p.servingG!.toDouble()).kcal : p.per100.kcal),
                style: numberStyle(18, color: context.colors.ink)),
            Text(p.weightEstimated ? l.kcalPerPortion : l.kcalPer100, style: context.text.bodySmall),
          ]),
        ]),
      ),
    );
  }
}
