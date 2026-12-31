// The Premium plan of progressive overload: the next workouts of every weighted
// exercise, and the example of it on the Premium page.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import '../training/catalog_names.dart';
import '../training/labels.dart';
import '../training/overload.dart';
import '../training/training.dart';

class OverloadPage extends StatelessWidget {
  const OverloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plans = context.data.overloadPlans();
    return Scaffold(
      appBar: AppBar(title: Text(l.ovTitle)),
      body: plans.isEmpty
          ? EmptyState(text: l.ovNone)
          : ListView(padding: pagePadding(context, top: 4), children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(l.ovHint, style: context.text.bodyMedium),
              ),
              for (final p in plans)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(child: OverloadLadder(p)),
                ),
            ]),
    );
  }
}

/// The next workouts side by side; a red edge marks a heavier one.
class OverloadLadder extends StatelessWidget {
  const OverloadLadder(this.plan, {super.key});
  final OverloadPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(catalogText(context, plan.exercise), style: context.text.titleMedium),
      const SizedBox(height: 2),
      Text(
          switch (plan.advice) {
            OverloadAdvice.up => l.ovUp,
            OverloadAdvice.grow => l.ovGrow,
            OverloadAdvice.stalled => l.ovStalled,
            OverloadAdvice.stalledKeep => l.ovStalledKeep,
            OverloadAdvice.lighter => l.ovLighter,
          },
          style: context.text.bodyMedium),
      const SizedBox(height: 12),
      Row(children: [
        for (final (i, s) in plan.steps.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              label: '${l.ovStep(i + 1)}: ${plan.sets} × ${s.reps}, ${kg(context, s.weight)} ${l.unitKg}',
              excludeSemantics: true,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration:
                    BoxDecoration(color: c.sunken, borderRadius: BorderRadius.circular(8)),
                child: Column(children: [
                  Container(height: 4, color: s.change == LoadChange.up ? c.plate : c.sunken),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 9),
                    child: Column(children: [
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('${kg(context, s.weight)} ${l.unitKg}',
                              style: numberStyle(22, color: c.ink))),
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('${plan.sets} × ${s.reps}',
                              style: context.text.bodyMedium)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ]),
    ]);
  }
}

/// Made-up numbers, always shown under the word "Example".
const overloadExample = OverloadPlan('Spiešana guļus', OverloadAdvice.grow, 3, [
  Recommendation(80, 11, LoadChange.same, 2.5),
  Recommendation(80, 12, LoadChange.same, 2.5),
  Recommendation(82.5, 8, LoadChange.up, 2.5),
  Recommendation(82.5, 9, LoadChange.same, 2.5),
]);
