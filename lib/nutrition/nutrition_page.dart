// The nutrition day view (IZ-01, FP-25 – FP-27).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../reminders/reminder_card.dart';
import '../premium/ad_slot.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'entry_page.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'product_search_page.dart';
import 'quick.dart';
import 'scan_page.dart';
import 'voice_food_page.dart';
import 'water_sheet.dart';
import 'basic_foods.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => NutritionPageState();
}

class NutritionPageState extends State<NutritionPage> {
  /// Null follows today, also past midnight.
  DateTime? _day;
  DateTime get day => _day ?? context.dataNow.today;

  void _show(DateTime d) {
    final today = context.dataNow.today;
    if (d.isAfter(today)) return;
    setState(() => _day = d == today ? null : d);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final s = data.summary(day);
    // FP-22: entries of the last 30 days can be changed.
    final editable = !day.isBefore(addDays(data.today, -30));
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: data.sync,
        child: ListView(
          padding: pagePadding(context, top: 4),
          children: [
            _DayHeader(day: day, today: data.today, onChange: _show),
            _WeekStrip(day: day, data: data, onSelect: _show),
            const SizedBox(height: 12),
            // One clear step for a new user; the rest can wait.
            if (data.rows(T.food).isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FirstStep(
                  glyph: Glyph.apple,
                  title: l.firstFood,
                  text: l.firstFoodText,
                  action: l.searchProducts,
                  onAction: () => openSearch(context, day: day),
                ),
              )
            else
              const ReminderCard(),
            _EnergyPanel(summary: s),
            const SizedBox(height: 8),
            _WaterPanel(summary: s, day: day, enabled: editable),
            const SizedBox(height: 8),
            if (editable) _SearchField(day: day),
            for (final m in Meal.values) _MealSection(meal: m, summary: s, day: day, editable: editable),
            const AdSlot(),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.today, required this.onChange});
  final DateTime day;
  final DateTime today;
  final ValueChanged<DateTime> onChange;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final name = day == today
        ? l.today
        : day == addDays(today, -1)
            ? l.yesterday
            : toBeginningOfSentenceCase(DateFormat.EEEE(locale).format(day));
    return Row(children: [
      Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () async {
            final d = await showDatePicker(
                context: context, initialDate: day, firstDate: DateTime(2020), lastDate: today);
            if (d != null) onChange(d);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              children: [
                Text(name, style: context.text.headlineSmall),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(formatDate(day),
                      style: context.text.bodyMedium?.copyWith(color: context.colors.muted)),
                ),
              ],
            ),
          ),
        ),
      ),
      IconButton(
          tooltip: l.previousDay,
          onPressed: () => onChange(addDays(day, -1)),
          icon: const Icon(Icons.chevron_left)),
      IconButton(
          tooltip: l.nextDay,
          onPressed: day == today ? null : () => onChange(addDays(day, 1)),
          icon: const Icon(Icons.chevron_right)),
    ]);
  }
}

/// The week of the chosen day; each day shows how much of the goal was eaten.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.day, required this.data, required this.onSelect});
  final DateTime day;
  final AppData data;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final monday = addDays(day, 1 - day.weekday);
    return Row(children: [
      for (var i = 0; i < 7; i++)
        Expanded(child: Builder(builder: (context) {
          final d = addDays(monday, i);
          final future = d.isAfter(data.today);
          final selected = d == day;
          final kcal = sumNutrients(data.foodOn(d)).kcal;
          final goal = data.goalsOn(d)?.kcal ?? 0;
          final share = goal == 0 ? 0.0 : (kcal / (goal * 1.1)).clamp(0.0, 1.0);
          final fg = selected ? c.surface : (future ? c.muted.withValues(alpha: 0.6) : c.ink);
          return Semantics(
            selected: selected,
            button: !future,
            label: '${DateFormat.EEEE(locale).format(d)}, ${formatDate(d)}, '
                '${fmt(context, kcal)} ${context.l10n.unitKcal}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: selected ? c.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: future ? null : () => onSelect(d),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Column(children: [
                      Text(context.l10n.weekdaysShort.split(',')[i],
                          maxLines: 1,
                          style: context.text.labelSmall!
                              .copyWith(color: selected ? c.surface : c.muted)),
                      Text('${d.day}', style: numberStyle(18, color: fg)),
                      const SizedBox(height: 5),
                      Container(
                        width: 26,
                        height: 4,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: future
                              ? Colors.transparent
                              : (selected ? c.surface.withValues(alpha: 0.3) : c.line),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: share,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                color: selected ? c.surface : c.ink),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          );
        })),
    ]);
  }
}

class _EnergyPanel extends StatelessWidget {
  const _EnergyPanel({required this.summary});
  final DaySummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final g = summary.goals;
    final eaten = summary.eaten;
    final goal = g?.kcal ?? 2000;
    final left = goal - eaten.kcal;
    // Room for the target zone, and for the value when it goes past it.
    final max = [goal * 1.25, eaten.kcal * 1.05].reduce((a, b) => a > b ? a : b);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 12,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(fmt(context, left.abs()), style: numberStyle(52, color: c.ink)),
                const SizedBox(width: 6),
                Text(left >= 0 ? l.kcalLeft : l.kcalOver, style: context.text.titleSmall),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Text(
                  summary.onTarget
                      ? l.inTargetZone
                      : l.eatenOfGoal(fmt(context, eaten.kcal), fmt(context, goal)),
                  style: context.text.bodySmall),
            ),
          ],
        ),
        const SizedBox(height: 6),
        BeamScale(
          value: eaten.kcal,
          max: max,
          goal: goal.toDouble(),
          minorStep: max > 5000 ? 200 : 100,
          majorStep: max > 5000 ? 1000 : 500,
          semanticsLabel: l.eatenOfGoal(fmt(context, eaten.kcal), fmt(context, goal)),
        ),
        const SizedBox(height: 14),
        NutrientBar(
            label: l.protein, value: eaten.protein, goal: g?.proteinG, unit: l.unitG, color: c.protein),
        const SizedBox(height: 12),
        NutrientBar(label: l.carbs, value: eaten.carbs, goal: g?.carbsG, unit: l.unitG, color: c.carbs),
        const SizedBox(height: 12),
        NutrientBar(label: l.fat, value: eaten.fat, goal: g?.fatG, unit: l.unitG, color: c.fat),
      ]),
    );
  }
}

class _WaterPanel extends StatelessWidget {
  const _WaterPanel({required this.summary, required this.day, required this.enabled});
  final DaySummary summary;
  final DateTime day;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Panel(
      onTap: () => showWaterSheet(context, day),
      child: Row(children: [
        Expanded(
          child: NutrientBar(
            label: l.water,
            value: summary.waterMl.toDouble(),
            goal: summary.goals?.waterMl,
            unit: l.unitMl,
            color: context.colors.water,
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: enabled ? () => context.dataNow.addWater(250, day) : null,
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
          child: Text(l.addWaterQuick),
        ),
      ]),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Row(children: [
        Expanded(
          child: InkWell(
            onTap: () => openSearch(context, day: day),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(children: [
                Icon(Icons.search, color: c.muted),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(l.searchProducts,
                        style: context.text.bodyLarge?.copyWith(color: c.muted))),
              ]),
            ),
          ),
        ),
        IconButton(
          tooltip: l.voiceFood,
          onPressed: () => logFoodByVoice(context, day: day),
          icon: const Icon(Icons.mic),
        ),
        IconButton(
          tooltip: l.scanBarcode,
          onPressed: () => openScanner(context, day: day, barcode: true),
          icon: const Icon(Icons.qr_code_scanner),
        ),
        const SizedBox(width: 6),
      ]),
    );
  }
}

class _MealSection extends StatelessWidget {
  const _MealSection(
      {required this.meal, required this.summary, required this.day, required this.editable});
  final Meal meal;
  final DaySummary summary;
  final DateTime day;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final entries = summary.meals[meal]!;
    final name = mealLabel(l, meal);
    final data = context.data;
    final before = entries.isEmpty && editable
        ? data.mealOn(addDays(day, -1), meal)
        : const <Rec>[];
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const SizedBox(width: 4),
          Expanded(
              child: Semantics(header: true, child: Text(name, style: context.text.titleMedium))),
          if (entries.isNotEmpty)
            Text('${fmt(context, summary.mealKcal(meal))} ${context.l10n.unitKcal}',
                style: numberStyle(16, color: c.ink)),
          if (editable)
            IconButton(
              tooltip: l.addTo(name),
              onPressed: () => openSearch(context, day: day, meal: meal),
              icon: const Icon(Icons.add),
            )
          else
            const SizedBox(height: 48),
        ]),
        if (entries.isNotEmpty)
          Material(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (final (i, e) in entries.indexed) ...[
                if (i > 0) const Divider(indent: 16),
                _EntryRow(entry: e, day: day, editable: editable),
              ],
            ]),
          )
        else if (before.isNotEmpty)
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            onTap: () => logAgain(context, before, l.quickAdded(name), day: day, meal: meal),
            child: Row(children: [
              Icon(Icons.replay, size: 20, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(day == data.today ? l.sameAsYesterday : l.sameAsDayBefore,
                      style: context.text.bodyLarge?.copyWith(color: c.muted))),
              const SizedBox(width: 12),
              Text(fmt(context, sumNutrients(before).kcal), style: numberStyle(18, color: c.muted)),
            ]),
          )
        else
          Divider(color: c.line, height: 1),
      ]),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.day, required this.editable});
  final Rec entry;
  final DateTime day;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final portion = entry['unit'] == 'portion';
    final amount = fmt(context, entry['amount'] as num, decimals: 1);
    final row = InkWell(
      onTap: editable ? () => openEntry(context, entry) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(foodName(context, entry['name'] as String), style: context.text.bodyLarge),
              Text('$amount ${portion ? l.portionsShort : l.unitG}', style: context.text.bodySmall),
            ]),
          ),
          const SizedBox(width: 12),
          Text(fmt(context, entry['kcal'] as num), style: numberStyle(18, color: c.ink)),
        ]),
      ),
    );
    if (!editable) return row;
    return Dismissible(
      key: ValueKey(entry['id']),
      direction: DismissDirection.endToStart,
      background: Container(
        color: c.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete_outline, color: c.surface),
      ),
      onDismissed: (_) => deleteEntry(context, entry),
      child: row,
    );
  }
}

/// Deletes with a way back instead of a question.
void deleteEntry(BuildContext context, Rec entry) {
  final data = context.dataNow;
  data.delete(T.food, entry['id'] as String);
  showUndo(
      context,
      context.l10n.entryDeleted,
      () => data.put(T.food, [
            {...entry, 'deleted_at': null}
          ]));
}
