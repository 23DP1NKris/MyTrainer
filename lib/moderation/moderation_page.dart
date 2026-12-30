// The moderation list (IZ-06) and the page for one product (FP-32 – FP-34).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../common/messages.dart';
import '../l10n/app_localizations.dart';
import '../nutrition/labels.dart';
import '../nutrition/product_form.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'moderation_repository.dart';

class ModerationPage extends StatefulWidget {
  ModerationPage({super.key, ModerationRepository? repository})
      : repository = repository ?? ModerationRepository();
  final ModerationRepository repository;

  @override
  State<ModerationPage> createState() => _ModerationPageState();
}

class _ModerationPageState extends State<ModerationPage> {
  bool _approved = false;
  String _query = '';
  Timer? _typing;
  List<PendingProduct>? _items;
  Object? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _error = null;
      _items = null;
    });
    try {
      final items = !_approved
          ? await widget.repository.pending()
          : _query.trim().length < 2
              ? <PendingProduct>[]
              : [for (final p in await widget.repository.approved(_query)) PendingProduct(p)];
      if (mounted && request == _request) setState(() => _items = items);
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = e);
    }
  }

  Future<void> _open(PendingProduct p) async {
    final done = await Navigator.of(context).push(MaterialPageRoute<bool>(
        builder: (_) =>
            ReviewPage(item: p, repository: widget.repository, approved: _approved)));
    if (done == true && mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.moderation)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
          Wrap(spacing: 6, children: [
            for (final (v, label) in [(false, l.pendingProducts), (true, l.approvedProducts)])
              ChoiceChip(
                label: Text(label),
                labelStyle: TextStyle(color: v == _approved ? c.surface : c.ink),
                selected: v == _approved,
                onSelected: (_) {
                  _approved = v;
                  _load();
                },
              ),
          ]),
          const SizedBox(height: 10),
          if (_approved) ...[
            TextField(
              maxLength: 50,
              decoration: InputDecoration(
                  hintText: l.searchHint,
                  counterText: '',
                  prefixIcon: const Icon(Icons.search)),
              onChanged: (v) {
                _query = v;
                _typing?.cancel();
                _typing = Timer(const Duration(milliseconds: 350), _load);
              },
            ),
            const SizedBox(height: 10),
          ],
          if (_error != null)
            EmptyState(text: loadError(l, _error!), action: l.retry, onAction: _load)
          else if (items == null)
            const Padding(
                padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (items.isEmpty)
            EmptyState(text: _approved ? l.searchHint : l.moderationNone),
          for (final p in items ?? const <PendingProduct>[])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: () => _open(p),
                child: _ProductSummary(p, pending: !_approved),
              ),
            ),
        ]),
      ),
    );
  }
}

class _ProductSummary extends StatelessWidget {
  const _ProductSummary(this.item, {required this.pending});
  final PendingProduct item;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final p = item.product;
    final n = p.per100;
    String g(double v) => fmt(context, v, decimals: 1);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(p.name, style: context.text.titleMedium)),
        const SizedBox(width: 12),
        Text('${g(n.kcal)} ${l.unitKcal}', style: numberStyle(20, color: c.ink)),
      ]),
      Text(
          [?p.manufacturer, ?p.barcode, categoryLabel(l, p.category)].join(' · '),
          style: context.text.bodySmall),
      const SizedBox(height: 4),
      Text(
          '${l.protein} ${g(n.protein)} ${l.unitG}, ${l.carbs.toLowerCase()} ${g(n.carbs)} ${l.unitG}, '
          '${l.fat.toLowerCase()} ${g(n.fat)} ${l.unitG}',
          style: context.text.bodyMedium),
      if (pending) ...[
        const SizedBox(height: 4),
        Text(l.submittedBy(item.submitter ?? l.deletedUser, formatDate(item.submittedAt)),
            style: context.text.bodySmall),
        const SizedBox(height: 8),
        _Warnings(item),
      ],
    ]);
  }
}

class _Warnings extends StatelessWidget {
  const _Warnings(this.item);
  final PendingProduct item;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final all = [
      if (item.barcodeExists) l.warnBarcode,
      if (item.possibleDuplicate) l.warnDuplicate,
      if (item.energyMismatch) l.warnEnergy,
    ];
    if (all.isEmpty) return Text(l.noWarnings, style: context.text.bodySmall);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final w in all)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.warning_amber_rounded, size: 18, color: c.error),
            const SizedBox(width: 6),
            Expanded(
                child: Text(w, style: context.text.titleSmall?.copyWith(color: c.error))),
          ]),
        ),
    ]);
  }
}

/// PZ-06 without internet, otherwise the server's reason.
String loadError(AppLocalizations l, Object e) =>
    e is PostgrestException ? serverError(l, e) : l.msgNeedsInternet;

class ReviewPage extends StatefulWidget {
  const ReviewPage(
      {super.key, required this.item, required this.repository, required this.approved});
  final PendingProduct item;
  final ModerationRepository repository;

  /// An already approved product: it can be corrected or deleted (FP-34).
  final bool approved;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _form = GlobalKey<ProductFormState>();
  bool _busy = false;

  Future<void> _send(Map<String, dynamic> fields, String done,
      {String? status, String? reason}) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      await widget.repository
          .save(widget.item.product.id, fields, status: status, reason: reason);
      if (!mounted) return;
      showSnack(context, done);
      Navigator.pop(context, true);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      showSnack(context, e.code == '23505' ? l.errBarcodeExists : serverError(l, e));
    } catch (_) {
      if (mounted) showSnack(context, l.msgNeedsInternet);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final l = context.l10n;
    final reason = await askReason(context, l.reject, l.rejectionReason);
    if (reason != null) {
      await _send(const {}, l.productRejected, status: 'rejected', reason: reason);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (await confirm(context, l.deleteProductConfirm, l.delete)) {
      await _send(const {}, l.msgSaved, status: 'deleted');
    }
  }

  void _save() {
    final l = context.l10n;
    final row = _form.currentState!.read();
    if (row == null) return;
    widget.approved
        ? _send(row, l.msgSaved)
        : _send(row, l.productApproved, status: 'approved');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(widget.item.product.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!widget.approved) ...[
            Panel(child: _ProductSummary(widget.item, pending: true)),
            const SizedBox(height: 16),
          ],
          ProductForm(key: _form, initial: widget.item.product.row),
          const SizedBox(height: 20),
          FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(widget.approved ? l.saveChanges : l.approve)),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _busy ? null : (widget.approved ? _delete : _reject),
            style: OutlinedButton.styleFrom(foregroundColor: c.error),
            child: Text(widget.approved ? l.deleteProduct : l.reject),
          ),
        ]),
      ),
    );
  }
}

Future<bool> confirm(BuildContext context, String text, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ctx.colors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action)),
        ],
      ),
    ) ??
    false;

/// A mandatory explanation of 5–200 characters (3.9., 9.3.).
Future<String?> askReason(BuildContext context, String action, String label, [String? hint]) =>
    showDialog<String>(context: context, builder: (_) => _ReasonDialog(action, label, hint));

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog(this.action, this.label, this.hint);
  final String action;
  final String label;
  final String? hint;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final l = context.l10n;
    final s = _text.text.trim();
    if (s.length < 5 || s.length > 200) {
      setState(() => _error = l.errField(widget.label, s.isEmpty ? l.ruleRequired : l.ruleLength(5, 200)));
      return;
    }
    Navigator.pop(context, s);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        content: TextField(
          controller: _text,
          autofocus: true,
          maxLength: 200,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(
              labelText: widget.label,
              helperText: widget.hint,
              helperMaxLines: 3,
              errorText: _error,
              errorMaxLines: 3),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: _done, child: Text(widget.action)),
        ],
      );
}
