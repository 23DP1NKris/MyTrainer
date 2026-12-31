// The week in three numbers and the best lift.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../nutrition/nutrition.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import '../training/catalog_names.dart';
import '../training/labels.dart';
import '../training/training.dart';
import 'progress.dart';

class WeekRecap {
  const WeekRecap(this.monday, this.workouts, this.food, this.lift, this.best, {this.record = false});
  final DateTime monday;
  final int workouts;
  final NutritionStats food;
  final Exercise? lift;
  final SetResult? best;

  /// [best] beats everything before that week.
  final bool record;

  bool get isEmpty => workouts == 0 && food.loggedDays == 0;
}

extension Recaps on AppData {
  /// Last week, or this one while there is nothing from the last.
  WeekRecap? weekRecap() {
    final monday = mondayOf(today);
    return [addDays(monday, -7), monday].map(recapOf).where((r) => !r.isEmpty).firstOrNull;
  }

  WeekRecap recapOf(DateTime monday) {
    final next = addDays(monday, 7);
    bool inWeek(DateTime t) => !t.isBefore(monday) && t.isBefore(next);
    // A new record that grew the most counts more than the heaviest lift.
    (double, Exercise, SetResult, bool)? top;
    for (final x in trainedExercises()) {
      SetResult? best;
      var before = 0.0;
      for (final (w, sets) in exerciseHistory(x.id)) {
        if (startOf(w).isBefore(monday)) {
          final b = bestOneRepMax(sets);
          if (b > before) before = b;
        } else if (inWeek(startOf(w))) {
          for (final s in sets) {
            if (best == null || oneRepMax(s.weight, s.reps) > oneRepMax(best.weight, best.reps)) {
              best = s;
            }
          }
        }
      }
      if (best == null) continue;
      final max = oneRepMax(best.weight, best.reps);
      final record = before > 0 && max > before + 1e-9;
      final rank = record ? max / before : max;
      if (top == null || (record && !top.$4) || (record == top.$4 && rank > top.$1)) {
        top = (rank, x, best, record);
      }
    }
    return WeekRecap(
      monday,
      workoutHistory().where((w) => inWeek(startOf(w))).length,
      foodStats(monday, addDays(monday, 6)),
      top?.$2,
      top?.$3,
      record: top?.$4 ?? false,
    );
  }
}

class RecapCard extends StatelessWidget {
  const RecapCard(this.recap, {super.key});
  final WeekRecap recap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final r = recap;
    final plan = AppScope.of(context).profile?.data?.profile.workoutsPerWeek ?? 3;
    final current = r.monday == mondayOf(context.data.today);
    String day(DateTime d) => DateFormat('dd.MM.').format(d);
    Widget number(String value, String label) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(
                fit: BoxFit.scaleDown, child: Text(value, style: numberStyle(34, color: c.ink))),
            Text(label, style: context.text.bodySmall),
          ]),
        );
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 12,
          children: [
            Text(current ? l.recapThis : l.recapLast, style: context.text.titleMedium),
            Text('${day(r.monday)} – ${day(addDays(r.monday, 6))}', style: context.text.bodySmall),
          ],
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          number('${r.workouts} / $plan', l.recapWorkouts),
          const SizedBox(width: 12),
          number(r.food.loggedDays == 0 ? '–' : fmt(context, r.food.average.kcal), l.recapKcal),
          const SizedBox(width: 12),
          number('${r.food.onTarget} / 7', l.recapOnTarget),
        ]),
        if (r.lift case final x?) ...[
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.record ? l.recapRecord : l.recapBest,
                    style: context.text.labelMedium
                        ?.copyWith(color: r.record ? c.plate : c.muted)),
                Text(catalogText(context, x.name), style: context.text.bodyLarge),
              ]),
            ),
            const SizedBox(width: 12),
            Text(l.suggestionValue(kg(context, r.best!.weight), r.best!.reps),
                style: numberStyle(24, color: c.ink)),
          ]),
        ],
      ]),
    );
  }
}
