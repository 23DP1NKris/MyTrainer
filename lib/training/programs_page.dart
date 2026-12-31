// The user's own programs and the built-in ones by level (FP-36).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/layout.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'labels.dart';
import 'own_program_page.dart';
import 'program_page.dart';
import 'training.dart';

class ProgramsPage extends StatefulWidget {
  const ProgramsPage({super.key});

  @override
  State<ProgramsPage> createState() => _ProgramsPageState();
}

class _ProgramsPageState extends State<ProgramsPage> {
  Difficulty? _difficulty;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final programs = context.data.programs(_difficulty);
    final own = context.data.ownPrograms();
    return Scaffold(
      appBar: AppBar(title: Text(l.programs)),
      body: ListView(
        padding: pagePadding(context, top: 4),
        children: [
          SectionTitle(l.ownPrograms),
          for (final p in own) _ProgramRow(p),
          if (own.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(l.ownProgramsNone, style: context.text.bodyMedium),
            ),
          OutlinedButton.icon(
            onPressed: own.length >= maxOwnPrograms
                ? () => showSnack(context, l.ownProgramsFull)
                : () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const OwnProgramPage())),
            icon: const Icon(Icons.add),
            label: Text(l.ownProgramAdd),
            style: OutlinedButton.styleFrom(backgroundColor: context.colors.surface),
          ),
          SectionTitle(l.readyPrograms),
          ChoiceRow<Difficulty?>(
            values: const [null, ...Difficulty.values],
            selected: _difficulty,
            label: (d) => d == null ? l.allLevels : difficultyLabel(l, d),
            onSelected: (d) => setState(() => _difficulty = d),
          ),
          const SizedBox(height: 8),
          if (programs.isEmpty)
            EmptyState(text: _difficulty == null ? l.programsNone : l.programsNoneFilter),
          for (final p in programs) _ProgramRow(p),
        ],
      ),
    );
  }
}

class _ProgramRow extends StatelessWidget {
  const _ProgramRow(this.program);
  final Program program;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Panel(
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => ProgramPage(programId: program.id))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(programName(context, program), style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                    [
                      programFacts(context, program),
                      context.l10n.exerciseCount(program.exercises.length)
                    ].join(' · '),
                    style: context.text.bodySmall),
              ]),
            ),
            Icon(Icons.chevron_right, color: context.colors.muted),
          ]),
        ),
      );
}
