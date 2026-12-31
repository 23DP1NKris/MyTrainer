// The foods of a spoken sentence for checking. Nothing is saved until the user
// confirms, as with a photo (FP-24).
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../premium/premium_page.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import '../voice/voice_sheet.dart';
import 'basic_foods.dart';
import 'entry_page.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'product_repository.dart';
import 'voice_food.dart';

/// Listens and then opens the foods for checking.
Future<void> logFoodByVoice(BuildContext context, {required DateTime day, Meal? meal}) async {
  final l = context.l10n;
  final nav = Navigator.of(context);
  final text = await askByVoice(context, title: l.voiceFood, example: l.voiceFoodExample);
  if (text == null) return;
  await nav.push(MaterialPageRoute<void>(
      builder: (_) => VoiceFoodPage(text: text, day: day, meal: meal)));
}

class VoiceFoodPage extends StatefulWidget {
  const VoiceFoodPage({super.key, required this.text, required this.day, this.meal, this.repository});
  final String text;
  final DateTime day;
  final Meal? meal;
  final ProductRepository? repository;

  @override
  State<VoiceFoodPage> createState() => _VoiceFoodPageState();
}

class _VoiceFoodPageState extends State<VoiceFoodPage> {
  late final _foods = VoiceFoods(widget.repository ?? ProductRepository(),
      recent: context.dataNow.recentProducts());
  late String _text = widget.text;
  late Meal _meal = widget.meal ?? Meal.at(context.dataNow.now());
  late DateTime _day = widget.day;
  List<VoiceItem>? _items;
  Object? _problem;
  int _request = 0;
  bool _saving = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_understand());
  }

  Future<void> _understand() async {
    final request = ++_request;
    setState(() {
      _items = null;
      _problem = null;
    });
    final meal =
        await _foods.understand(_text, Localizations.localeOf(context).languageCode);
    if (!mounted || request != _request) return;
    setState(() {
      _items = [...meal.items];
      _problem = meal.problem;
      if (meal.meal != null) _meal = meal.meal!;
    });
  }

  Future<void> _change() async {
    final l = context.l10n;
    final text = await askByVoice(context,
        title: l.voiceFood, example: l.voiceFoodExample, text: _text);
    if (text == null || !mounted) return;
    _text = text;
    await _understand();
  }

  Future<void> _choose(VoiceItem item) async {
    final p = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ProductChoice(item: item, foods: _foods),
    );
    if (p == null || !mounted) return;
    setState(() {
      item.product = p;
      item.grams ??= p.servingG?.toDouble() ?? 100;
    });
  }

  bool get _ready =>
      (_items ?? const []).isNotEmpty && _items!.every((i) => i.nutrients != null);

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final data = context.dataNow;
    final l = context.l10n;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    for (final i in _items!) {
      if (i.product != null) {
        await data.saveProductEntry(
            product: i.product!, amount: i.grams!, portions: false, meal: _meal, day: _day);
      } else {
        await data.saveEstimate(
            name: i.name, grams: i.grams!, nutrients: i.nutrients!, meal: _meal, day: _day);
      }
    }
    nav.popUntil((r) => r.isFirst);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.msgSaved)));
  }

  String _problemText() {
    final l = context.l10n;
    return switch (_problem) {
      ScanException(problem: ScanProblem.limit, :final limit) => l.errAiLimit('${limit ?? ''}'),
      ScanException(problem: ScanProblem.notRecognised) => l.voiceNoFood,
      ScanException(problem: ScanProblem.notReady) => l.aiNotReady,
      ScanException() || TimeoutException() => l.errServer,
      _ => l.msgNeedsInternet,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final items = _items;
    final kcal = (items ?? const <VoiceItem>[])
        .fold(0.0, (s, i) => s + (i.nutrients?.kcal ?? 0));
    return Scaffold(
      appBar: AppBar(title: Text(l.voiceCheck)),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
        Panel(
          onTap: _change,
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.voiceHeard, style: context.text.bodySmall),
                const SizedBox(height: 2),
                Text(_text, style: context.text.titleMedium),
              ]),
            ),
            const SizedBox(width: 12),
            Icon(Icons.edit_outlined, color: c.muted, semanticLabel: l.edit),
          ]),
        ),
        const SizedBox(height: 12),
        if (items == null)
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.warning_amber_rounded, size: 20, color: c.error),
                const SizedBox(width: 8),
                Expanded(child: Text(_problemText(), style: context.text.bodyMedium)),
              ]),
            ),
          if (_problem case ScanException(problem: ScanProblem.limit)
              when !(context.profileNow.data?.premium ?? true))
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                  onPressed: () => openPremium(context), child: const Text('MyTrainer Premium')),
            ),
          if (items.isEmpty)
            EmptyState(text: l.voiceNoFood, action: l.retry, onAction: _change)
          else ...[
            Panel(
              padding: EdgeInsets.zero,
              child: Column(children: [
                for (final (n, i) in items.indexed) ...[
                  if (n > 0) const Divider(indent: 16),
                  _ItemRow(
                    key: ObjectKey(i),
                    item: i,
                    onChoose: () => _choose(i),
                    onChanged: () => setState(() {}),
                    onRemove: () => setState(() => items.remove(i)),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(fmt(context, kcal), style: numberStyle(40, color: c.ink)),
                const SizedBox(width: 6),
                Text(l.unitKcal, style: context.text.titleSmall),
              ],
            ),
            const SizedBox(height: 14),
            MealPicker(value: _meal, onChanged: (m) => setState(() => _meal = m)),
            const SizedBox(height: 10),
            DayField(day: _day, onChanged: (d) => setState(() => _day = d)),
            const SizedBox(height: 16),
            if (items.any((i) => i.product == null && i.estimate != null))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(l.aiApproximate, style: context.text.bodySmall),
              ),
            FilledButton(onPressed: _ready ? _save : null, child: Text(l.addToDiary)),
          ],
        ],
      ]),
    );
  }
}

class _ItemRow extends StatefulWidget {
  const _ItemRow(
      {super.key,
      required this.item,
      required this.onChoose,
      required this.onChanged,
      required this.onRemove});
  final VoiceItem item;
  final VoidCallback onChoose;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  final _grams = TextEditingController();
  final _focus = FocusNode();

  void _fill() {
    if (_focus.hasFocus) return;
    final g = widget.item.grams;
    _grams.text =
        g == null ? '' : fmt(context, g, decimals: 1).replaceAll(RegExp(r'[^\d,.]'), '');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fill();
  }

  @override
  void didUpdateWidget(_ItemRow old) {
    super.didUpdateWidget(old);
    _fill();
  }

  @override
  void dispose() {
    _grams.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final i = widget.item;
    final p = i.product;
    final n = i.nutrients;
    final maker = p?.manufacturer ?? '';
    final (String source, Color color) = p != null
        ? (maker.isEmpty ? l.voiceFromList : maker, c.muted)
        : i.estimate != null
            ? (l.voiceEstimate, c.muted)
            : (l.voiceChoose, c.error);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: InkWell(
              onTap: widget.onChoose,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p == null ? i.name : foodName(context, p.name),
                      style: context.text.bodyLarge),
                  Row(children: [
                    Flexible(
                        child: Text(source,
                            style: context.text.bodySmall?.copyWith(color: color))),
                    Icon(Icons.expand_more, size: 18, color: color),
                  ]),
                ]),
              ),
            ),
          ),
          IconButton(
              tooltip: l.delete, onPressed: widget.onRemove, icon: const Icon(Icons.close)),
        ]),
        Row(children: [
          SizedBox(
            width: 130,
            child: TextField(
              controller: _grams,
              focusNode: _focus,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: numberStyle(20, color: c.ink),
              decoration: InputDecoration(
                  isDense: true, labelText: l.amount, suffixText: l.unitG),
              onChanged: (v) {
                i.grams = parseIn(v, 1, 5000);
                widget.onChanged();
              },
            ),
          ),
          Expanded(
            child: Text(n == null ? '–' : '${fmt(context, n.kcal)} ${l.unitKcal}',
                textAlign: TextAlign.end, style: numberStyle(20, color: c.ink)),
          ),
          const SizedBox(width: 12),
        ]),
      ]),
    );
  }
}

/// Another product for one of the foods.
class _ProductChoice extends StatefulWidget {
  const _ProductChoice({required this.item, required this.foods});
  final VoiceItem item;
  final VoiceFoods foods;

  @override
  State<_ProductChoice> createState() => _ProductChoiceState();
}

class _ProductChoiceState extends State<_ProductChoice> {
  late final _query = TextEditingController(text: widget.item.name);
  late List<Product> _found = widget.item.found;
  Timer? _wait;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    if (_found.isEmpty) unawaited(_search());
  }

  @override
  void dispose() {
    _wait?.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final request = ++_request;
    final found = await widget.foods.search(_query.text.trim());
    if (mounted && request == _request) setState(() => _found = found);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: sheetPadding(context).copyWith(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _query,
          maxLength: 50,
          decoration: InputDecoration(
              hintText: l.searchHint, counterText: '', prefixIcon: const Icon(Icons.search)),
          onChanged: (_) {
            _wait?.cancel();
            _wait = Timer(const Duration(milliseconds: 300), _search);
          },
        ),
        Flexible(
          child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.only(top: 8, bottom: 16 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (_found.isEmpty) EmptyState(text: l.msgProductNotFound),
                for (final p in _found)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(foodName(context, p.name)),
                    subtitle: (p.manufacturer ?? '').isEmpty ? null : Text(p.manufacturer!),
                    trailing: Text('${fmt(context, p.per100.kcal)} ${l.unitKcal}',
                        style: numberStyle(17, color: context.colors.ink)),
                    onTap: () => Navigator.pop(context, p),
                  ),
              ]),
        ),
      ]),
    );
  }
}
