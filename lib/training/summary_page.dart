// The result of a finished workout (FP-44).
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'labels.dart';
import 'training.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key, required this.summary});
  final WorkoutSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final s = summary;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: Text(l.workoutDone)),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.volume, style: context.text.bodySmall),
            Text(l.volumeKg(fmt(context, s.volume)), style: numberStyle(48, color: c.ink)),
            const SizedBox(height: 10),
            Wrap(spacing: 20, runSpacing: 4, children: [
              Text('${l.duration} ${clock(s.duration)}', style: context.text.bodyLarge),
              Text(l.exerciseCount(s.exercises), style: context.text.bodyLarge),
              Text(l.setCount(s.sets), style: context.text.bodyLarge),
            ]),
          ]),
        ),
        if (s.records.isNotEmpty) ...[
          SectionTitle(l.newRecords),
          _list([
            for (final r in s.records)
              (
                catalogText(context, r.exercise.name),
                l.recordValue(fmt(context, r.after, decimals: 1), fmt(context, r.before, decimals: 1)),
                '+${fmt(context, r.after - r.before, decimals: 1)} ${l.unitKg}'
              ),
          ]),
        ],
        if (s.next.isNotEmpty) ...[
          SectionTitle(l.nextTime),
          _list([
            for (final (e, r) in s.next)
              (catalogText(context, e.name), recommendationText(context, r).$2, recommendationText(context, r).$1),
          ]),
        ],
      ]),
      bottomNavigationBar: SafeArea(
        minimum: rowPadding(context, top: 8, bottom: 16),
        child: FilledButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: Text(l.backToTraining)),
      ),
    );
  }

  Widget _list(List<(String, String, String)> rows) => Panel(
        padding: EdgeInsets.zero,
        child: Builder(
          builder: (context) => Column(children: [
            for (final (i, (title, sub, value)) in rows.indexed) ...[
              if (i > 0) const Divider(indent: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: context.text.bodyLarge),
                      Text(sub, style: context.text.bodySmall),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Text(value, style: numberStyle(18, color: context.colors.ink)),
                ]),
              ),
            ],
          ]),
        ),
      );
}
