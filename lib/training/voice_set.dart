// A set said aloud: "80 kilos, 8 reps". It is shown large for checking before
// it counts as done.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../voice/spoken_set.dart';
import '../voice/voice_sheet.dart';
import 'labels.dart';
import 'workout_ai.dart';

/// The confirmed set, or null. [planned] is the weight of the next set, used
/// when only the repetitions are said.
Future<SpokenSet?> askForSet(BuildContext context,
    {required String exercise, required bool weighted, double? planned}) async {
  final l = context.l10n;
  String? text;
  while (true) {
    if (!context.mounted) return null;
    text = await askByVoice(context, title: exercise, example: l.voiceSetExample, text: text);
    if (text == null || !context.mounted) return null;
    var said = spokenSet(text, weighted: weighted);
    if (said == null) {
      final language = Localizations.localeOf(context).languageCode;
      said = await showDialog<SpokenSet>(
          context: context, builder: (_) => _Asking(workoutAi.readSet(exercise, text!, language)));
      if (!context.mounted) return null;
    }
    final weight = said?.weight ?? planned ?? (weighted ? null : 0.0);
    final set = said == null || weight == null
        ? null
        : SpokenSet(weight: weight, reps: said.reps, sets: said.sets, rpe: said.rpe);
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => _SetCheck(exercise: exercise, text: text!, set: set),
    );
    if (yes == null) return null;
    if (yes) return set;
    text = set == null ? text : null;
  }
}

/// Waits for the AI; going back stops waiting.
class _Asking extends StatefulWidget {
  const _Asking(this.answer);
  final Future<SpokenSet?> answer;

  @override
  State<_Asking> createState() => _AskingState();
}

class _AskingState extends State<_Asking> {
  @override
  void initState() {
    super.initState();
    widget.answer.then((s) {
      if (mounted && ModalRoute.of(context)!.isActive) Navigator.pop(context, s);
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        content: Row(children: [
          const SizedBox.square(
              dimension: 24, child: CircularProgressIndicator(strokeWidth: 3)),
          const SizedBox(width: 18),
          Expanded(child: Text(context.l10n.voiceAsking)),
        ]),
      );
}

class _SetCheck extends StatelessWidget {
  const _SetCheck({required this.exercise, required this.text, required this.set});
  final String exercise;
  final String text;
  final SpokenSet? set;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final s = set;
    return AlertDialog(
      title: Text(exercise),
      content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (s == null)
              Text(l.voiceSetUnclear)
            else ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                    '${s.sets > 1 ? '${s.sets} × ' : ''}${kg(context, s.weight!)} ${l.unitKg} × ${s.reps}',
                    style: numberStyle(40, color: c.ink)),
              ),
              if (s.rpe != null) Text('${l.rpe} ${s.rpe}', style: context.text.titleMedium),
            ],
            const SizedBox(height: 8),
            Text('${l.voiceHeard} $text', style: context.text.bodySmall),
          ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.retry)),
        if (s != null)
          FilledButton(
              onPressed: () => Navigator.pop(context, true), child: Text(l.voiceMarkDone)),
      ],
    );
  }
}
