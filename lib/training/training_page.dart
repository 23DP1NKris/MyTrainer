// The training section: this week, starting a workout (FP-37) or writing one
// down, the programs and the latest workouts (FP-45).
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../nutrition/nutrition.dart';
import '../premium/ad_slot.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'history_page.dart';
import 'labels.dart';
import 'log_workout_page.dart';
import 'program_page.dart';
import 'programs_page.dart';
import 'training.dart';
import 'workout_page.dart';

class TrainingPage extends StatelessWidget {
  const TrainingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final c = context.colors;
    final active = data.active;
    final history = data.workoutHistory();
    final done = data.workoutsInWeek(data.today);
    final plan = AppScope.of(context).profile?.data?.profile.workoutsPerWeek ?? 3;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: data.sync,
        child: ListView(
          padding: pagePadding(context, top: 12),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(l.trainingTitle, style: context.text.headlineSmall),
            ),
            if (history.isEmpty && active == null) ...[
              FirstStep(
                glyph: Glyph.dumbbell,
                title: l.firstWorkout,
                text: l.firstWorkoutText,
                action: l.firstWorkoutAction,
                onAction: () {
                  final easy = data.programs(Difficulty.beginner).firstOrNull;
                  Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) =>
                          easy == null ? const ProgramsPage() : ProgramPage(programId: easy.id)));
                },
              ),
              const SizedBox(height: 8),
            ],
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
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(
                      builder: (_) => const ScaffoldMessenger(child: LogWorkoutPage()))),
              icon: const Icon(Icons.edit_note),
              label: Text(l.logWorkout),
              style: OutlinedButton.styleFrom(backgroundColor: c.surface),
            ),
            const SizedBox(height: 8),
            Panel(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const ProgramsPage())),
              child: Row(children: [
                Icon(Icons.list_alt, color: c.ink),
                const SizedBox(width: 12),
                Expanded(child: Text(l.programs, style: context.text.titleMedium)),
                Text('${data.programs().length + data.ownPrograms().length}', style: numberStyle(20, color: c.muted)),
                Icon(Icons.chevron_right, color: c.muted),
              ]),
            ),
            if (history.isNotEmpty) ...[
              SectionTitle(
                l.history,
                trailing: history.length > 3
                    ? TextButton(
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const HistoryPage())),
                        child: Text(l.historyAll))
                    : null,
              ),
              WorkoutList(workouts: history.take(3).toList()),
            ],
            const AdSlot(),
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
    .pushAndRemoveUntil(MaterialPageRoute(
        builder: (_) => const ScaffoldMessenger(child: WorkoutPage())), (r) => r.isFirst);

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
