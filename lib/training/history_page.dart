// Workout history (FP-45) and corrections up to 7 days later (FP-41).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'labels.dart';
import 'training.dart';
import 'workout_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.data.workoutHistory();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.history)),
      body: history.isEmpty
          ? EmptyState(text: context.l10n.historyNone)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => WorkoutList(workouts: [history[i]]),
            ),
    );
  }
}

class WorkoutList extends StatelessWidget {
  const WorkoutList({super.key, required this.workouts});
  final List<Rec> workouts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (final (i, w) in workouts.indexed) ...[
          if (i > 0) const Divider(indent: 16),
          Builder(builder: (context) {
            final sets = data.setsOf(w['id'] as String);
            return InkWell(
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => WorkoutDetailPage(id: w['id'] as String))),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(workoutName(context, data, programIdOf(w)),
                          style: context.text.bodyLarge),
                      Text('${formatDate(startOf(w))} · ${l.setCount(sets.length)}',
                          style: context.text.bodySmall),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Text(l.volumeKg(fmt(context, volumeOf(sets.map(SetResult.fromRow)))),
                      style: numberStyle(18, color: context.colors.ink)),
                ]),
              ),
            );
          }),
        ],
      ]),
    );
  }
}

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final w = data.workoutHistory().where((w) => w['id'] == id).firstOrNull;
    if (w == null) return Scaffold(appBar: AppBar(), body: EmptyState(text: l.historyNone));
    final editable = data.canEdit(w);
    final byExercise = <String, List<Rec>>{};
    for (final s in data.setsOf(id)) {
      (byExercise[s['exercise_id'] as String] ??= []).add(s);
    }
    final duration = DateTime.parse(w['ended_at'] as String)
        .difference(DateTime.parse(w['started_at'] as String));
    return Scaffold(
      appBar: AppBar(title: Text(formatDate(startOf(w))), actions: [
        if (editable)
          IconButton(
            tooltip: l.deleteWorkout,
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              final sets = data.setsOf(id);
              data.deleteWorkout(w);
              showUndo(context, l.workoutDeleted, () => data.restoreWorkout(w, sets));
              Navigator.pop(context);
            },
          ),
      ]),
      body: ListView(padding: pagePadding(context, top: 0, bottom: 24), children: [
        Text(workoutName(context, data, programIdOf(w)),
            style: context.text.headlineSmall),
        Text(
            '${clock(duration)} · ${l.volumeKg(fmt(context, volumeOf(byExercise.values.expand((s) => s).map(SetResult.fromRow))))}',
            style: context.text.bodySmall),
        if (w['notes'] != null) ...[
          const SizedBox(height: 12),
          Text(w['notes'] as String, style: context.text.bodyLarge),
        ],
        for (final e in byExercise.entries) ...[
          SectionTitle(catalogText(context, data.exercise(e.key)?.name ?? '')),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(children: [
              for (final (i, s) in e.value.indexed) ...[
                if (i > 0) const Divider(indent: 16),
                InkWell(
                  onTap: editable ? () => _edit(context, s) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    child: Row(children: [
                      SizedBox(
                          width: 32,
                          child: Text('${i + 1}',
                              style: numberStyle(18, color: context.colors.muted))),
                      Expanded(
                          child: Text(
                              l.suggestionValue(
                                  kg(context, s['weight_kg'] as num), (s['reps'] as num).toInt()),
                              style: numberStyle(20, color: context.colors.ink))),
                      if (s['rpe'] != null) Text('RPE ${s['rpe']}', style: context.text.bodySmall),
                      if (editable) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.edit_outlined, size: 18, color: context.colors.muted),
                      ],
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ],
        const SizedBox(height: 16),
        Text(l.historyLocked, style: context.text.bodySmall, textAlign: TextAlign.center),
      ]),
    );
  }

  Future<void> _edit(BuildContext context, Rec set) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _EditSet(set: set),
      );
}

class _EditSet extends StatefulWidget {
  const _EditSet({required this.set});
  final Rec set;

  @override
  State<_EditSet> createState() => _EditSetState();
}

class _EditSetState extends State<_EditSet> {
  final _weight = TextEditingController();
  late final _reps = TextEditingController(text: '${widget.set['reps']}');
  late int? _rpe = (widget.set['rpe'] as num?)?.toInt();
  String? _weightError;
  String? _repsError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_weight.text.isEmpty) _weight.text = kg(context, widget.set['weight_kg'] as num);
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _save() {
    final l = context.l10n;
    final w = parseSetWeight(_weight.text);
    setState(() {
      _weightError = w == null ? l.errField(l.weightKg, l.ruleSetWeight) : null;
      _repsError = fieldError(l, l.reps, checkIntRange(_reps.text, 1, 100));
    });
    if (_weightError != null || _repsError != null) return;
    context.dataNow.changeSet(widget.set, SetResult(w!, int.parse(_reps.text.trim()), _rpe));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: sheetPadding(context),
      child: SafeArea(
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.editSet, style: context.text.titleLarge),
              const SizedBox(height: 14),
              TextField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.weightKg, errorText: _weightError),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reps,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.reps, errorText: _repsError),
              ),
              if (context.data.showRpe || widget.set['rpe'] != null) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () async {
                    final v = await showRpePicker(context, _rpe);
                    if (v != null && mounted) setState(() => _rpe = v == 0 ? null : v);
                  },
                  child: Text('${l.rpe}: ${_rpe ?? l.notSet}'),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: Text(l.saveChanges)),
              TextButton(
                onPressed: () {
                  final data = context.dataNow;
                  final set = widget.set;
                  final workout = data.row(T.workouts, set['workout_id'] as String)!;
                  data.deleteSet(set);
                  showUndo(context, l.setDeleted, () => data.restoreWorkout(workout, [set]));
                  Navigator.pop(context);
                },
                child: Text(l.removeSet, style: TextStyle(color: context.colors.error)),
              ),
            ]),
      ),
    );
  }
}
