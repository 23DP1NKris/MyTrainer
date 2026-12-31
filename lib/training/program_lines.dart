// The exercises of a program while it is being edited: sets and repetitions,
// their order, adding and removing. Used for own and for built-in programs.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../l10n/app_localizations.dart';
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'exercise_picker.dart';
import 'training.dart';

const maxProgramExercises = 15;

class ProgramLine {
  ProgramLine(this.exerciseId, int sets, int from, int to)
      : sets = TextEditingController(text: '$sets'),
        from = TextEditingController(text: '$from'),
        to = TextEditingController(text: '$to');
  final String exerciseId;
  final TextEditingController sets, from, to;

  Rec toRow() => {
        'exercise_id': exerciseId,
        'sets': int.parse(sets.text.trim()),
        'reps_min': int.parse(from.text.trim()),
        'reps_max': int.parse(to.text.trim()),
      };

  void dispose() {
    sets.dispose();
    from.dispose();
    to.dispose();
  }
}

List<ProgramLine> linesOf(Program? p) => [
      for (final e in p?.exercises ?? const <PlannedExercise>[])
        ProgramLine(e.exerciseId, e.sets, e.repsMin, e.repsMax)
    ];

/// What is wrong with the list; [valid] when every number is in its range.
String? checkLines(AppLocalizations l, List<ProgramLine> lines, {required bool valid}) {
  if (lines.isEmpty || lines.length > maxProgramExercises) {
    return l.errField(l.programExercises, l.ruleProgramExercises);
  }
  if (!valid) return null;
  final rows = lines.map((x) => x.toRow());
  return rows.any((r) => (r['reps_min'] as int) > (r['reps_max'] as int))
      ? l.errField(l.programExercises, l.ruleRepsRange)
      : null;
}

/// Goes inside a [Form], which checks the numbers.
class ProgramLines extends StatelessWidget {
  const ProgramLines({super.key, required this.lines, required this.onChanged, this.error});
  final List<ProgramLine> lines;

  /// Runs the change inside the page's setState.
  final void Function(VoidCallback change) onChanged;
  final String? error;

  Future<void> _add(BuildContext context) async {
    final e = await pickExercise(context);
    if (e != null && context.mounted) {
      onChanged(() => lines.add(ProgramLine(e.id, 3, PlannedExercise.defaultMin, 12)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    Widget number(TextEditingController ctl, String label, int max) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextFormField(
              controller: ctl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: numberStyle(19, color: c.ink),
              decoration: InputDecoration(labelText: label, errorStyle: const TextStyle(height: 0.01)),
              validator: (v) => checkIntRange(v ?? '', 1, max) == null ? null : '',
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, x) in lines.indexed)
        Padding(
          key: ObjectKey(x),
          padding: const EdgeInsets.only(bottom: 8),
          child: Panel(
            padding: const EdgeInsets.fromLTRB(16, 4, 4, 14),
            child: Column(children: [
              Row(children: [
                Expanded(
                    child: Text(
                        '${i + 1}. ${catalogText(context, context.data.exercise(x.exerciseId)?.name ?? '')}',
                        style: context.text.titleMedium)),
                if (i > 0)
                  IconButton(
                      tooltip: l.moveUp,
                      icon: const Icon(Icons.arrow_upward),
                      onPressed: () =>
                          onChanged(() => lines.insert(i - 1, lines.removeAt(i)))),
                IconButton(
                    tooltip: l.removeExercise,
                    icon: const Icon(Icons.close),
                    onPressed: () => onChanged(() => lines.removeAt(i).dispose())),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                number(x.sets, l.setsCount, 10),
                number(x.from, l.repsFrom, 30),
                number(x.to, l.repsTo, 30),
              ]),
            ]),
          ),
        ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(error!, style: context.text.bodySmall?.copyWith(color: c.error)),
        ),
      OutlinedButton.icon(
          onPressed: lines.length >= maxProgramExercises ? null : () => _add(context),
          icon: const Icon(Icons.add),
          label: Text(l.addExercise)),
    ]);
  }
}
