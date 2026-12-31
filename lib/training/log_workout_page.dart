// Writing down a workout that is already over: by hand, or as text that the
// app reads itself ("bench press 3x8 80 kg, squats 5x5 100"). What it can't
// read goes to the AI.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../nutrition/entry_page.dart' show DayField;
import '../nutrition/nutrition.dart' show Diary, dayOnly;
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import '../voice/spoken_workout.dart';
import '../voice/voice_sheet.dart';
import 'exercise_picker.dart';
import 'exercise_words.dart';
import 'summary_page.dart';
import 'training.dart';
import 'workout_ai.dart';
import 'workout_page.dart';

class LogWorkoutPage extends StatefulWidget {
  const LogWorkoutPage({super.key});

  @override
  State<LogWorkoutPage> createState() => _LogWorkoutPageState();
}

class _LogWorkoutPageState extends State<LogWorkoutPage> {
  final _text = TextEditingController();
  final _minutes = TextEditingController(text: '60');
  final _notes = TextEditingController();
  final _exercises = <ActiveExercise>[];

  /// Read from the text, but the catalogue has no clear match.
  final _unknown = <WrittenExercise>[];
  late DateTime _day = context.dataNow.today;
  String? _open;
  String? _minutesError;
  bool _saving = false;
  bool _reading = false;

  @override
  void dispose() {
    _text.dispose();
    _minutes.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    final l = context.l10n;
    final said = await askByVoice(context, title: l.logWorkout, example: l.logTextExample);
    if (said == null || !mounted) return;
    _text.text = [_text.text.trim(), said].where((t) => t.isNotEmpty).join('\n');
    await _read();
  }

  Future<void> _read() async {
    if (_reading) return;
    final all = context.dataNow.findExercises();
    final found = writtenWorkout(_text.text,
        weighted: (name) => exerciseFor(name, all)?.weighted ?? true);
    var read = [for (final w in found) (exerciseFor(w.name, all), w)];
    FocusScope.of(context).unfocus();
    if (read.isEmpty || read.any((r) => r.$1 == null || r.$2.sets.any((s) => s.reps == null))) {
      setState(() => _reading = true);
      try {
        final heard =
            await workoutAi.read(_text.text, Localizations.localeOf(context).languageCode);
        read = [
          for (final h in heard)
            (
              all.where((e) => e.id == h.id).firstOrNull ?? exerciseFor(h.written.name, all),
              h.written
            )
        ];
      } catch (e) {
        // What the app read itself stays.
        debugPrint('Workout not read by the AI: $e');
      }
      if (!mounted) return;
      setState(() => _reading = false);
    }
    if (read.isEmpty) return showSnack(context, context.l10n.logTextUnclear);
    setState(() {
      for (final (e, w) in read) {
        e == null ? _unknown.add(w) : _add(e, w.sets);
      }
      _text.clear();
    });
  }

  void _add(Exercise e, List<WrittenSet> sets) {
    final data = context.dataNow;
    var item = _exercises.where((x) => x.exerciseId == e.id).firstOrNull;
    if (item == null) _exercises.add(item = ActiveExercise(e.id, []));
    for (final s in sets) {
      item.sets.add(ActiveSet(
          id: data.newId(), weight: s.weight ?? (e.weighted ? null : 0), reps: s.reps, rpe: s.rpe));
    }
    // What is missing is shown at once.
    if (_open == null || item.sets.any((s) => s.weight == null || s.reps == null)) _open = e.id;
  }

  Future<void> _choose(WrittenExercise w) async {
    final e = await pickExercise(context);
    if (e == null || !mounted) return;
    setState(() {
      _unknown.remove(w);
      _add(e, w.sets);
    });
  }

  Future<void> _pick() async {
    final e = await pickExercise(context, exclude: {for (final x in _exercises) x.exerciseId});
    if (e == null || !mounted) return;
    setState(() {
      _exercises.add(context.dataNow.newActiveExercise(e.id));
      _open = e.id;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final l = context.l10n;
    final data = context.dataNow;
    _exercises.removeWhere((e) => e.sets.isEmpty);
    final wrong = _exercises
        .where((e) => e.sets.any((s) => s.weight == null || s.reps == null))
        .firstOrNull;
    setState(() {
      _minutesError = fieldError(l, l.logDuration, checkIntRange(_minutes.text, 1, 600));
      if (wrong != null) _open = wrong.exerciseId;
    });
    if (_exercises.isEmpty) return showSnack(context, l.errEmptyWorkout);
    if (_unknown.isNotEmpty) return showSnack(context, l.logUnknown);
    if (wrong != null) {
      final noWeight = wrong.sets.any((s) => s.weight == null);
      return showSnack(context,
          l.errField(noWeight ? l.weightKg : l.reps, noWeight ? l.ruleSetWeight : l.ruleIntRange(1, 100)));
    }
    if (_minutesError != null) return;
    _saving = true;
    final length = Duration(minutes: int.parse(_minutes.text.trim()));
    final now = data.now();
    // A workout of today ended just now; the time of an earlier one is unknown.
    var start = _day == dayOnly(now)
        ? now.subtract(length)
        : DateTime(_day.year, _day.month, _day.day, 12);
    if (start.isBefore(_day)) start = _day;
    for (final s in _exercises.expand((e) => e.sets)) {
      s.done = true;
    }
    final summary = await data.finishWorkout(
        ActiveWorkout(
            id: data.newId(), startedAt: start, exercises: _exercises, notes: _notes.text),
        endedAt: start.add(length));
    if (!mounted) return;
    await Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => SummaryPage(summary: summary)));
  }

  Future<void> _leave() async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.discardWorkoutConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ctx.colors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.delete)),
        ],
      ),
    );
    if (yes == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return PopScope(
      canPop: _exercises.isEmpty && _unknown.isEmpty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_saving) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.logWorkout), actions: [
          PopupMenuButton<void>(
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                  checked: context.dataNow.showRpe,
                  onTap: () => context.dataNow.setShowRpe(!context.dataNow.showRpe),
                  child: Text(l.showRpe)),
            ],
          ),
        ]),
        body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(
                controller: _text,
                readOnly: _reading,
                minLines: 2,
                maxLines: 8,
                maxLength: 1000,
                decoration: InputDecoration(
                    labelText: l.logText,
                    hintText: l.logTextExample,
                    hintMaxLines: 3,
                    counterText: '',
                    alignLabelWithHint: true,
                    floatingLabelBehavior: FloatingLabelBehavior.always),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Row(children: [
                IconButton.outlined(
                    tooltip: l.voiceSet, onPressed: _reading ? null : _speak, icon: const Icon(Icons.mic)),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                      onPressed: _reading || _text.text.trim().isEmpty ? null : _read,
                      child: Text(_reading ? l.voiceAsking : l.logRead)),
                ),
              ]),
            ]),
          ),
          SectionTitle(l.exercisesTitle),
          for (final w in _unknown)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: () => _choose(w),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('“${w.name}”', style: context.text.titleMedium),
                      Text(l.logChoose, style: context.text.bodySmall?.copyWith(color: c.error)),
                    ]),
                  ),
                  Text(l.setCount(w.sets.length), style: numberStyle(16, color: c.muted)),
                  IconButton(
                      tooltip: l.delete,
                      onPressed: () => setState(() => _unknown.remove(w)),
                      icon: const Icon(Icons.close)),
                ]),
              ),
            ),
          for (final (i, e) in _exercises.indexed)
            Padding(
              key: ValueKey(e.exerciseId),
              padding: const EdgeInsets.only(bottom: 8),
              child: ExercisePanel(
                number: i + 1,
                item: e,
                open: _open == e.exerciseId,
                onOpen: () =>
                    setState(() => _open = _open == e.exerciseId ? null : e.exerciseId),
                onChanged: ([change]) => setState(change ?? () {}),
                onRemove: () {
                  final at = _exercises.indexOf(e);
                  setState(() => _exercises.remove(e));
                  showUndo(
                      context,
                      l.exerciseDeleted,
                      () => setState(
                          () => _exercises.insert(math.min(at, _exercises.length), e)));
                },
                newId: context.dataNow.newId,
              ),
            ),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.add),
            label: Text(l.addExercise),
            style: OutlinedButton.styleFrom(backgroundColor: c.surface),
          ),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: DayField(day: _day, onChanged: (d) => setState(() => _day = d))),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    labelText: l.logDuration, errorText: _minutesError, errorMaxLines: 3),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLength: 300,
            maxLines: null,
            decoration: InputDecoration(labelText: l.workoutNotes),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: Text(l.logSave)),
        ]),
      ),
    );
  }
}
