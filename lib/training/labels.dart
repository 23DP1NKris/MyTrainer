import 'package:flutter/widgets.dart';

import '../common/messages.dart';
import '../data/app_data.dart';
import '../data/local_store.dart';
import '../l10n/app_localizations.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'training.dart';

String muscleLabel(AppLocalizations l, MuscleGroup m) => switch (m) {
      MuscleGroup.chest => l.muscleChest,
      MuscleGroup.back => l.muscleBack,
      MuscleGroup.shoulders => l.muscleShoulders,
      MuscleGroup.arms => l.muscleArms,
      MuscleGroup.legs => l.muscleLegs,
      MuscleGroup.core => l.muscleCore,
      MuscleGroup.fullBody => l.muscleFullBody,
    };

String difficultyLabel(AppLocalizations l, Difficulty d) => switch (d) {
      Difficulty.beginner => l.diffBeginner,
      Difficulty.intermediate => l.diffIntermediate,
      Difficulty.advanced => l.diffAdvanced,
    };

/// Own names stay as they were written.
String programName(BuildContext context, Program p) =>
    p.own ? p.name : catalogText(context, p.name);

/// "Beginner · 50 min", or "≈ 30 min" for an own program.
String programFacts(BuildContext context, Program p) => switch (p.difficulty) {
      final d? => '${difficultyLabel(context.l10n, d)} · ${context.l10n.minutesShort(p.minutes)}',
      null => '≈ ${context.l10n.minutesShort(p.minutes)}',
    };

String workoutName(BuildContext context, AppData data, String? programId) =>
    switch (data.program(programId)) {
      final p? => programName(context, p),
      null => context.l10n.freeWorkout,
    };

String kg(BuildContext context, num v) => fmt(context, v, decimals: 2);

/// "1:15:09" or "42:15".
String clock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  return '${h > 0 ? '$h:' : ''}${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

/// "62,5 kg × 8" and the change against the last workout.
(String, String) recommendationText(BuildContext context, Rec r) {
  final l = context.l10n;
  final label = r['change_label'] as String? ?? '';
  return (
    l.suggestionValue(kg(context, r['recommended_weight'] as num), (r['recommended_reps'] as num).toInt()),
    label == 'bez izmaiņām'
        ? l.noChange
        : l.localeName == 'en'
            ? label.replaceAll(',', '.').replaceAll('−', '-')
            : label.replaceAll('kg', l.unitKg),
  );
}
