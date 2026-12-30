// Entering body weight (FP-46) and the list of earlier values.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/tables.dart';
import '../nutrition/entry_page.dart' show DayField;
import '../profile/profile.dart';
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'progress.dart';
import '../nutrition/nutrition.dart' show Diary;

Future<void> showWeightSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _WeightSheet(),
    );

class _WeightSheet extends StatefulWidget {
  const _WeightSheet();

  @override
  State<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends State<_WeightSheet> {
  final _weight = TextEditingController();
  late DateTime _day = context.dataNow.today;
  String? _error;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  void _save() {
    final l = context.l10n;
    final e = fieldError(l, l.weight, checkWeight(_weight.text));
    setState(() => _error = e);
    if (e != null) return;
    context.dataNow.saveWeight(parseWeight(_weight.text)!, _day);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final all = data.allWeights().reversed.toList();
    return Padding(
      padding: sheetPadding(context),
      child: SafeArea(
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.weight, style: context.text.titleLarge),
              const SizedBox(height: 14),
              TextField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: numberStyle(28, color: context.colors.ink),
                decoration: InputDecoration(
                  labelText: l.weightKg,
                  hintText: all.isEmpty ? null : fmt(context, all.first.$2, decimals: 1, fixed: true),
                  errorText: _error,
                  errorMaxLines: 3,
                ),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 10),
              DayField(day: _day, onChanged: (d) => setState(() => _day = d)),
              const SizedBox(height: 10),
              FilledButton(onPressed: _save, child: Text(l.save)),
              if (all.isNotEmpty) ...[
                SectionTitle(l.weightHistory),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: all.length,
                    itemBuilder: (context, i) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${fmt(context, all[i].$2, decimals: 1, fixed: true)} ${context.l10n.unitKg}',
                          style: numberStyle(20, color: context.colors.ink)),
                      subtitle: Text(formatDate(all[i].$1)),
                      trailing: IconButton(
                        tooltip: l.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => data.delete(T.weight, dbDate(all[i].$1)),
                      ),
                    ),
                  ),
                ),
              ],
            ]),
      ),
    );
  }
}
