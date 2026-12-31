// The third section: statistics for a chosen period (IZ-04) and the
// leaderboard with the discipline index (IZ-05).
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../data/tables.dart';
import '../nutrition/nutrition.dart';
import '../premium/ad_slot.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'analysis_page.dart';
import 'leaderboard.dart';
import 'leaderboard_view.dart';
import 'overload_page.dart';
import 'progress.dart';
import 'recap.dart';
import 'trend_chart.dart';
import '../training/catalog_names.dart';
import '../training/training.dart';
import 'weight_sheet.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key, this.repository, this.table = false});
  final LeaderboardRepository? repository;
  final bool table;

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  late bool _table = widget.table;
  int _days = 7;
  bool _failed = false;
  StatPeriod _period = StatPeriod.month;
  String? _exercise;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      await (widget.repository ?? LeaderboardRepository()).refresh(context.dataNow, _days);
      _failed = false;
    } catch (e) {
      debugPrint('Leaderboard not refreshed: $e');
      _failed = true;
    }
    if (mounted) setState(() {});
  }

  void _setDays(int days) {
    setState(() => _days = days);
    unawaited(_refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => Future.wait([data.sync(), _refresh()]),
        child: ListView(
          padding: pagePadding(context, top: 12),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(l.navProgress, style: context.text.headlineSmall),
            ),
            Row(children: [
              for (final (table, label) in [(false, l.statistics), (true, l.leaderboard)])
                Expanded(child: _Tab(label, _table == table, () => setState(() => _table = table))),
            ]),
            const SizedBox(height: 12),
            if (_table)
              LeaderboardView(
                table: LeaderboardRepository.saved(data, _days),
                days: _days,
                onDays: _setDays,
                failed: _failed,
                onChanged: _refresh,
              )
            else
              ..._statistics(context, data),
            const AdSlot(),
          ],
        ),
      ),
    );
  }

  List<Widget> _statistics(BuildContext context, AppData data) {
    final l = context.l10n;
    final c = context.colors;
    final from = data.periodStart(_period);
    String kg(double v) => fmt(context, v, decimals: 1, fixed: true);

    final weights = data.weights(_period);
    final volumes = data.weeklyVolume(_period);
    final exercises = data.trainedExercises();
    final chosen = exercises.where((e) => e.id == _exercise).firstOrNull ?? exercises.firstOrNull;
    final maxes = chosen == null ? const <Point>[] : data.oneRepMaxes(chosen.id, _period);
    final food = data.nutritionStats(_period);
    final goals = data.goalsOn(data.today);

    Widget change(List<Point> p) => Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 10,
          children: [
            Text.rich(
              TextSpan(children: [
                if (p.length > 1) ...[
                  TextSpan(text: kg(p.first.$2)),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Icon(Icons.arrow_forward, size: 20, color: c.muted),
                    ),
                  ),
                ],
                TextSpan(text: '${kg(p.last.$2)} ${context.l10n.unitKg}'),
              ]),
              style: numberStyle(28, color: c.ink),
            ),
            if (p.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(signed(context, p.last.$2 - p.first.$2),
                    style: context.text.titleSmall?.copyWith(color: c.muted)),
              ),
          ],
        );

    Widget line(String label, List<Point> p) => p.length < 2
        ? Padding(
            padding: EdgeInsets.only(top: p.isEmpty ? 0 : 8),
            child: Text(l.notEnoughData, style: context.text.bodySmall))
        : TrendChart(points: p, from: from, to: data.today, label: label);

    final weight = [
      SectionTitle(l.weight,
          trailing: TextButton.icon(
              onPressed: () => showWeightSheet(context),
              icon: const Icon(Icons.add),
              label: Text(l.enterWeight))),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (weights.isNotEmpty) change(weights),
          line(l.weight, weights),
        ]),
      ),
    ];
    final recap = data.weekRecap();
    // Empty charts tell a new user nothing.
    if (data.workoutHistory().isEmpty &&
        data.rows(T.food).isEmpty &&
        data.allWeights().length < 2) {
      return [
        FirstStep(
          glyph: Glyph.progress,
          title: l.firstProgress,
          text: l.firstProgressText,
          action: l.enterWeight,
          onAction: () => showWeightSheet(context),
        ),
        if (weights.isNotEmpty) ...weight,
      ];
    }

    return [
      if (recap != null) ...[RecapCard(recap), const SizedBox(height: 8)],
      IndexPanel(
        table: LeaderboardRepository.saved(data, 7),
        onTap: () => setState(() => _table = true),
      ),
      const SizedBox(height: 12),
      ChoiceRow<StatPeriod>(
        values: StatPeriod.values,
        selected: _period,
        label: (p) => switch (p) {
          StatPeriod.week => l.period7,
          StatPeriod.month => l.period30,
          StatPeriod.quarter => l.period90,
          StatPeriod.year => l.period12m,
        },
        onSelected: (p) => setState(() => _period = p),
      ),
      ...weight,
      SectionTitle(l.weeklyVolume),
      Panel(
        child: volumes.every((v) => v.$2 == 0)
            ? Text(l.notEnoughData, style: context.text.bodySmall)
            : TrendChart(
                points: volumes,
                from: from,
                to: data.today,
                label: l.weeklyVolume,
                bars: true,
                decimals: 0,
                pointLabel: (d) => l.weekOf(formatDate(d)),
              ),
      ),
      SectionTitle(l.oneRepMax),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (chosen != null) ...[
            DropdownButtonFormField<String>(
              key: ValueKey(chosen.id),
              initialValue: chosen.id,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.exercise),
              items: [
                for (final e in exercises)
                  DropdownMenuItem(
                      value: e.id, child: Text(catalogText(context, e.name), overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _exercise = v),
            ),
            const SizedBox(height: 14),
          ],
          if (maxes.isNotEmpty) change(maxes),
          line(l.oneRepMax, maxes),
        ]),
      ),
      PremiumCard(
          icon: Icons.stairs_outlined,
          title: l.ovTitle,
          text: l.ovTeaser,
          page: const OverloadPage()),
      PremiumCard(
          icon: Icons.insights,
          title: l.anaTitle,
          text: l.anaTeaser,
          page: const AnalysisPage()),
      SectionTitle(l.averagePerDay),
      Panel(
        child: food.loggedDays == 0
            ? Text(l.averageNone, style: context.text.bodySmall)
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('${fmt(context, food.average.kcal)} ${context.l10n.unitKcal}',
                    style: numberStyle(34, color: c.ink)),
                Text(l.goalReachedDays(food.onTarget, _period.days),
                    style: context.text.titleSmall),
                if (goals != null)
                  BeamScale(
                    value: food.average.kcal,
                    max: beamMax(food.average.kcal, goals.kcal),
                    minorStep: 100,
                    majorStep: 500,
                    goal: goals.kcal.toDouble(),
                    semanticsLabel: l.averagePerDay,
                  ),
                const SizedBox(height: 12),
                for (final (label, value, goal, color) in [
                  (l.protein, food.average.protein, goals?.proteinG, c.protein),
                  (l.carbs, food.average.carbs, goals?.carbsG, c.carbs),
                  (l.fat, food.average.fat, goals?.fatG, c.fat),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: NutrientBar(
                        label: label, value: value, goal: goal, unit: context.l10n.unitG, color: color),
                  ),
                Text(l.averageOverDays, style: context.text.bodySmall),
              ]),
      ),
    ];
  }
}

/// "−1,7 kg".
String signed(BuildContext context, double v) =>
    '${v > 0.04 ? '+' : v < -0.04 ? '−' : ''}${fmt(context, v.abs(), decimals: 1, fixed: true)} ${context.l10n.unitKg}';

/// Leaves room to the right of the goal, on a full 500.
double beamMax(double value, int goal) =>
    (([value, goal * 1.25].reduce((a, b) => a > b ? a : b)) / 500).ceil() * 500;

class _Tab extends StatelessWidget {
  const _Tab(this.label, this.selected, this.onTap);
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      color: selected ? c.plate : c.line, width: selected ? 3 : 1))),
          child: Text(label,
              textAlign: TextAlign.center,
              style: context.text.titleSmall?.copyWith(color: selected ? c.ink : c.muted)),
        ),
      ),
    );
  }
}
