// The training section: this week, programs (FP-36), starting a workout
// (FP-37) and the latest workouts (FP-45).
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../nutrition/nutrition.dart';
import '../shell/app_shell.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'history_page.dart';
import 'labels.dart';
import 'program_page.dart';
import 'training.dart';
import 'workout_page.dart';

class TrainingPage extends StatefulWidget {
  const TrainingPage({super.key});

  @override
  State<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> {
  Difficulty? _difficulty;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final c = context.colors;
    final active = data.active;
    final programs = data.programs(_difficulty);
    final history = data.workoutHistory();
    final done = data.workoutsInWeek(data.today);
    final plan = AppScope.of(context).profile?.data?.profile.workoutsPerWeek ?? 3;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: data.sync,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, navClearance(context)),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(l.trainingTitle, style: context.text.headlineSmall),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.workoutsOfPlan(done, plan), style: numberStyle(34, color: c.ink)),
                Text(l.workoutsThisWeek, style: context.text.bodySmall),
                BeamScale(
                  value: done.toDouble(),
                  max: done > 7 ? done.toDouble() : 7,
                  minorStep: 1,
                  majorStep: 1,
                  goal: plan.toDouble(),
                  // A narrow mark at the planned number of workouts.
                  tolerance: 0.12 / plan,
                  semanticsLabel: l.workoutsOfPlan(done, plan),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            if (active != null)
              _ActivePanel(workout: active)
            else
              OutlinedButton.icon(
                onPressed: () => startWorkout(context, null),
                icon: const Icon(Icons.play_arrow),
                label: Text(l.startFreeWorkout),
                style: OutlinedButton.styleFrom(backgroundColor: c.surface),
              ),
            SectionTitle(l.programs),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(16) + 34,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final d in [null, ...Difficulty.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(d == null ? l.allLevels : difficultyLabel(l, d)),
                      labelStyle: TextStyle(color: d == _difficulty ? c.surface : c.ink),
                      selected: d == _difficulty,
                      onSelected: (_) => setState(() => _difficulty = d),
                    ),
                  ),
              ]),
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
            SectionTitle(
              l.history,
              trailing: history.length > 3
                  ? TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const HistoryPage())),
                      child: Text(l.historyAll))
                  : null,
            ),
            if (history.isEmpty)
              EmptyState(text: l.historyNone)
            else
              WorkoutList(workouts: history.take(3).toList()),
          ],
        ),
      ),
    );
  }
}

/// Starts a workout; asks first when another one isn't finished.
Future<void> startWorkout(BuildContext context, Program? program) async {
  final l = context.l10n;
  final data = context.dataNow;
  if (data.active != null) {
    final replace = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.replaceWorkoutTitle),
        content: Text(l.replaceWorkoutText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.discardAndStart)),
          FilledButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.continueWorkout)),
        ],
      ),
    );
    if (replace == null) return;
    if (replace) await data.startWorkout(program);
  } else {
    await data.startWorkout(program);
  }
  if (context.mounted) openWorkout(context);
}

void openWorkout(BuildContext context) => Navigator.of(context)
    .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WorkoutPage()), (r) => r.isFirst);

class _ActivePanel extends StatelessWidget {
  const _ActivePanel({required this.workout});
  final ActiveWorkout workout;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Material(
      color: c.ink,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openWorkout(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(workoutName(context, context.data, workout.programId),
                    style: context.text.titleMedium?.copyWith(color: c.surface)),
                Text(l.continueWorkout,
                    style: context.text.bodyMedium?.copyWith(color: c.surface)),
              ]),
            ),
            Elapsed(since: workout.startedAt, style: numberStyle(26, color: c.surface)),
          ]),
        ),
      ),
    );
  }
}

/// Running time since [since].
class Elapsed extends StatefulWidget {
  const Elapsed({super.key, required this.since, required this.style});
  final DateTime since;
  final TextStyle style;

  @override
  State<Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends State<Elapsed> {
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer.isActive;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = context.dataNow.now().difference(widget.since);
    return Text(clock(d.isNegative ? Duration.zero : d), style: widget.style);
  }
}
