// All workout programs, by level (FP-36).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/layout.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'labels.dart';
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
    final c = context.colors;
    final programs = context.data.programs(_difficulty);
    return Scaffold(
      appBar: AppBar(title: Text(l.programs)),
      body: ListView(
        padding: pagePadding(context, top: 4),
        children: [
          ChoiceRow<Difficulty?>(
            values: const [null, ...Difficulty.values],
            selected: _difficulty,
            label: (d) => d == null ? l.allLevels : difficultyLabel(l, d),
            onSelected: (d) => setState(() => _difficulty = d),
          ),
          const SizedBox(height: 8),
          if (programs.isEmpty)
            EmptyState(text: _difficulty == null ? l.programsNone : l.programsNoneFilter),
          for (final p in programs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => ProgramPage(programId: p.id))),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(catalogText(context, p.name), style: context.text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${difficultyLabel(l, p.difficulty)} · ${l.minutesShort(p.minutes)} · '
                        '${l.exerciseCount(p.exercises.length)}',
                        style: context.text.bodySmall,
                      ),
                    ]),
                  ),
                  Icon(Icons.chevron_right, color: c.muted),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
