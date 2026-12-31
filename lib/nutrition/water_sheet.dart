// Water of one day: another amount than 250 ml, and deleting (FP-25).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../profile/validators.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'nutrition.dart';

Future<void> showWaterSheet(BuildContext context, DateTime day) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _WaterSheet(day: day),
    );

class _WaterSheet extends StatefulWidget {
  const _WaterSheet({required this.day});
  final DateTime day;

  @override
  State<_WaterSheet> createState() => _WaterSheetState();
}

class _WaterSheetState extends State<_WaterSheet> {
  final _amount = TextEditingController();
  String? _error;

  /// The sheet covers the usual message with its undo button.
  Rec? _deleted;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _add() {
    final l = context.l10n;
    final e = fieldError(l, l.water, checkIntRange(_amount.text, 50, 2000));
    setState(() => _error = e);
    if (e != null) return;
    context.dataNow.addWater(int.parse(_amount.text.trim()), widget.day);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final entries = data.waterOn(widget.day).reversed.toList();
    final editable = !widget.day.isBefore(addDays(data.today, -30));
    return Padding(
      padding: sheetPadding(context),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.water, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (editable)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.amountMl, errorText: _error),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _add, child: Text(l.add)),
            ]),
          if (_deleted case final e?)
            Row(children: [
              Expanded(child: Text(l.entryDeleted)),
              TextButton(
                  onPressed: () {
                    data.put(T.water, [
                      {...e, 'deleted_at': null}
                    ]);
                    setState(() => _deleted = null);
                  },
                  child: Text(l.undo)),
            ]),
          if (entries.isEmpty)
            EmptyState(text: l.waterNone)
          else
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final e in entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${fmt(context, e['amount_ml'] as num)} ${context.l10n.unitMl}'),
                    subtitle: Text(DateFormat.Hm()
                        .format(DateTime.parse(e['consumed_at'] as String).toLocal())),
                    trailing: editable
                        ? IconButton(
                            tooltip: l.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              data.delete(T.water, e['id'] as String);
                              setState(() => _deleted = e);
                            },
                          )
                        : null,
                  ),
              ]),
            ),
        ]),
      ),
    );
  }
}
