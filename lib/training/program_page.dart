// One program: what it contains and the button to start it.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'labels.dart';
import 'own_program_page.dart';
import 'training.dart';
import 'training_page.dart';

class ProgramPage extends StatelessWidget {
  const ProgramPage({super.key, required this.programId});
  final String programId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final p = data.program(programId);
    if (p == null) return Scaffold(appBar: AppBar(), body: EmptyState(text: l.programsNone));
    return Scaffold(
      appBar: AppBar(actions: [
        if (p.own)
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              final deleted = await nav
                  .push(MaterialPageRoute<bool>(builder: (_) => OwnProgramPage(program: p)));
              if (deleted ?? false) nav.pop();
            },
            child: Text(l.edit),
          ),
        const SizedBox(width: 8),
      ]),
      body: ListView(padding: pagePadding(context, top: 0, bottom: 24), children: [
        Text(programName(context, p), style: context.text.headlineMedium),
        const SizedBox(height: 4),
        Text(programFacts(context, p), style: context.text.bodySmall),
        if (p.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(catalogText(context, p.description), style: context.text.bodyLarge),
        ],
        SectionTitle(l.exerciseCount(p.exercises.length)),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (i, e) in p.exercises.indexed) ...[
              if (i > 0) const Divider(indent: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(catalogText(context, data.exercise(e.exerciseId)?.name ?? ''), style: context.text.bodyLarge),
                      if (data.recommendation(e.exerciseId) case final r?)
                        Text('${l.suggestion}: ${recommendationText(context, r).$1}',
                            style: context.text.bodySmall),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Text(
                      '${e.sets} × ${e.repsMin == e.repsMax ? '${e.repsMin}' : '${e.repsMin}–${e.repsMax}'}',
                      style: numberStyle(18, color: context.colors.ink)),
                ]),
              ),
            ],
          ]),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        minimum: rowPadding(context, top: 8, bottom: 16),
        child: FilledButton(
            onPressed: p.exercises.isEmpty ? null : () => startWorkout(context, p), child: Text(l.startWorkout)),
      ),
    );
  }
}
