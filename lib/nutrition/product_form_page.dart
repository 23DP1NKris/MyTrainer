// A new product, sent for a moderator's check (FP-28).
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../data/local_store.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'entry_page.dart';
import 'nutrition.dart';
import 'product_form.dart';
import 'product_repository.dart';

Future<void> openProductForm(BuildContext context,
    {required DateTime day,
    required Meal meal,
    Rec initial = const {},
    String? notice,
    bool replace = false}) {
  final route = MaterialPageRoute<void>(
      builder: (_) => ProductFormPage(day: day, meal: meal, initial: initial, notice: notice));
  final nav = Navigator.of(context);
  return replace ? nav.pushReplacement(route) : nav.push(route);
}

class ProductFormPage extends StatefulWidget {
  const ProductFormPage(
      {super.key, required this.day, required this.meal, this.initial = const {}, this.notice});
  final DateTime day;
  final Meal meal;
  final Rec initial;
  final String? notice;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _form = GlobalKey<ProductFormState>();
  bool _busy = false;

  Future<void> _submit() async {
    final row = _form.currentState!.read();
    if (row == null) return;
    setState(() => _busy = true);
    final l = context.l10n;
    try {
      final product = await ProductRepository().submit(row);
      if (!mounted) return;
      showSnack(context, l.msgProductSubmitted);
      await openProduct(context, product, day: widget.day, meal: widget.meal, replace: true);
    } catch (e) {
      if (mounted) showSnack(context, serverError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.newProduct)),
      body: SingleChildScrollView(
        padding: pagePadding(context, top: 4, bottom: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.notice != null) ...[
            Panel(child: Text(widget.notice!, style: context.text.bodyLarge)),
            const SizedBox(height: 12),
          ],
          Text(l.newProductIntro, style: context.text.bodyMedium),
          const SizedBox(height: 16),
          ProductForm(key: _form, initial: widget.initial),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l.submitProduct),
          ),
        ]),
      ),
    );
  }
}
