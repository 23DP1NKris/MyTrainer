// The Premium training analysis, its card among the statistics and the example
// on the Premium page.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../premium/premium_page.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import '../training/catalog_names.dart';
import '../training/labels.dart';
import '../training/training.dart';
import 'analysis.dart';
import 'progress_page.dart';

/// Opens a Premium page, or shows the free plan what it would get.
class PremiumCard extends StatelessWidget {
  const PremiumCard(
      {super.key,
      required this.icon,
      required this.title,
      required this.text,
      required this.page});
  final IconData icon;
  final String title, text;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    final profile = AppScope.of(context).profile;
    if (profile == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: profile,
      builder: (context, _) {
        final c = context.colors;
        final premium = profile.data?.premium ?? false;
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Panel(
            onTap: () => premium
                ? Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => page))
                : openPremium(context),
            child: Row(children: [
              Icon(icon, color: c.plate, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(text, style: context.text.bodySmall),
                  if (!premium) ...[
                    const SizedBox(height: 6),
                    Text('Premium', style: context.text.titleSmall?.copyWith(color: c.plate)),
                  ],
                ]),
              ),
              Icon(Icons.chevron_right, color: c.muted),
            ]),
          ),
        );
      },
    );
  }
}

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final loads = data.muscleLoads();
    final gains = data.gains();
    final best = data.bestSets();
    final trained = loads.any((m) => m.now > 0 || m.before > 0);
    return Scaffold(
      appBar: AppBar(title: Text(l.anaTitle)),
      body: !trained && best.isEmpty
          ? EmptyState(text: l.anaNone)
          : ListView(padding: pagePadding(context, top: 4), children: [
              if (trained)
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    MuscleBars(loads),
                    const SizedBox(height: 10),
                    Text(l.anaMusclesHint, style: context.text.bodySmall),
                  ]),
                ),
              if (gains.isNotEmpty) ...[
                SectionTitle(l.anaGains),
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final g in gains) GainRow(g),
                    Text(l.anaGainsHint, style: context.text.bodySmall),
                  ]),
                ),
              ],
              if (best.isNotEmpty) ...[
                SectionTitle(l.anaRecords),
                Panel(
                  child: Column(children: [
                    for (final (i, b) in best.indexed) ...[
                      if (i > 0) const Divider(height: 21),
                      _Line(
                        name: catalogText(context, b.exercise),
                        note: formatDate(b.day),
                        value: '${kg(context, b.set.weight)} ${l.unitKg} × ${b.set.reps}',
                      ),
                    ],
                  ]),
                ),
              ],
            ]),
    );
  }
}

/// A bar for each muscle group, with a mark where it was before.
class MuscleBars extends StatelessWidget {
  const MuscleBars(this.loads, {super.key});
  final List<MuscleLoad> loads;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final most = loads.fold(1.0, (m, x) => math.max(m, math.max(x.now, x.before)));
    final parts = loads.where((x) => x.muscle != MuscleGroup.fullBody);
    final low = parts.map((x) => x.now).reduce(math.min);
    final least = [
      for (final x in parts)
        if (x.now == low) muscleLabel(l, x.muscle)
    ];
    String n(double v) => fmt(context, v, decimals: v == v.roundToDouble() ? 0 : 1);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l.anaMuscles, style: context.text.titleMedium),
      if (least.length < parts.length)
        Text(l.anaLeast(least.join(', ')), style: context.text.bodyMedium),
      const SizedBox(height: 12),
      for (final x in loads)
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Text(muscleLabel(l, x.muscle), style: context.text.bodyMedium)),
                Text(n(x.now), style: numberStyle(19, color: c.ink)),
              ]),
              const SizedBox(height: 3),
              ExcludeSemantics(
                child: SizedBox(
                  height: 14,
                  child: Stack(alignment: Alignment.centerLeft, children: [
                    Container(
                        height: 8,
                        decoration: BoxDecoration(
                            color: c.sunken, borderRadius: BorderRadius.circular(4))),
                    if (x.now > 0)
                      FractionallySizedBox(
                        widthFactor: x.now / most,
                        child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                                color: c.plate, borderRadius: BorderRadius.circular(4))),
                      ),
                    if (x.before > 0)
                      Align(
                        alignment: Alignment(2 * x.before / most - 1, 0),
                        child: Container(
                            width: 3,
                            height: 14,
                            decoration: BoxDecoration(
                                color: c.ink, borderRadius: BorderRadius.circular(1.5))),
                      ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
    ]);
  }
}

class GainRow extends StatelessWidget {
  const GainRow(this.gain, {super.key});
  final Gain gain;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _Line(
          name: catalogText(context, gain.exercise),
          note: '${fmt(context, gain.from, decimals: 1, fixed: true)} – '
              '${fmt(context, gain.to, decimals: 1, fixed: true)} ${context.l10n.unitKg}',
          value: signed(context, gain.to - gain.from),
        ),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.name, required this.note, required this.value});
  final String name, note, value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: context.text.bodyLarge),
              Text(note, style: context.text.bodySmall),
            ]),
          ),
          const SizedBox(width: 12),
          Text(value, style: numberStyle(22, color: context.colors.ink)),
        ]),
      );
}

/// Made-up numbers, always shown under the word "Example".
class AnalysisExample extends StatelessWidget {
  const AnalysisExample({super.key});

  static const _loads = <MuscleLoad>[
    (muscle: MuscleGroup.chest, now: 12, before: 9),
    (muscle: MuscleGroup.back, now: 14, before: 10),
    (muscle: MuscleGroup.shoulders, now: 8, before: 8),
    (muscle: MuscleGroup.legs, now: 5, before: 7),
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const ExampleTag(),
        const SizedBox(height: 10),
        const MuscleBars(_loads),
        const Divider(height: 17),
        const SizedBox(height: 4),
        Text(l.anaGains, style: context.text.titleMedium),
        const SizedBox(height: 8),
        const GainRow((exercise: 'Spiešana guļus', from: 82.5, to: 90)),
        const GainRow((exercise: 'Pietupieni', from: 105, to: 117.5)),
      ]),
    );
  }
}

class ExampleTag extends StatelessWidget {
  const ExampleTag({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: context.colors.sunken, borderRadius: BorderRadius.circular(6)),
          child: Text(context.l10n.anaSample, style: context.text.labelMedium),
        ),
      );
}
