// Choosing an exercise from the catalogue (FP-38).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'labels.dart';
import 'training.dart';

Future<Exercise?> pickExercise(BuildContext context, {Set<String> exclude = const {}}) =>
    Navigator.of(context)
        .push(MaterialPageRoute<Exercise>(builder: (_) => ExercisePicker(exclude: exclude)));

class ExercisePicker extends StatefulWidget {
  const ExercisePicker({super.key, this.exclude = const {}});
  final Set<String> exclude;

  @override
  State<ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<ExercisePicker> {
  String _query = '';
  MuscleGroup? _muscle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final found = context.data
        .findExercises(_query, _muscle, (name) => catalogText(context, name))
        .where((e) => !widget.exclude.contains(e.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.exercisesTitle)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            maxLength: 50,
            decoration: InputDecoration(
                hintText: l.searchExercises, counterText: '', prefixIcon: const Icon(Icons.search)),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(16) + 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final m in [null, ...MuscleGroup.values])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(m == null ? l.allMuscles : muscleLabel(l, m)),
                    labelStyle: TextStyle(color: m == _muscle ? c.surface : c.ink),
                    selected: m == _muscle,
                    onSelected: (_) => setState(() => _muscle = m),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            if (found.isEmpty) EmptyState(text: l.exerciseNotFound),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(children: [
                for (final (i, e) in found.indexed) ...[
                  if (i > 0) const Divider(indent: 16),
                  ListTile(
                    title: Text(catalogText(context, e.name), style: context.text.bodyLarge),
                    subtitle: Text(
                        '${muscleLabel(l, e.muscle)}${e.weighted ? '' : ' · ${l.bodyweight}'}',
                        style: context.text.bodySmall),
                    onTap: () => Navigator.pop(context, e),
                  ),
                ],
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
