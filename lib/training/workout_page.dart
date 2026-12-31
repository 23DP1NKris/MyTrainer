// The workout being done now (FP-37 – FP-42): sets with suggested values, one
// tap to mark a set as done, and the rest timer.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../l10n/app_localizations.dart';
import '../reminders/notifications.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'catalog_names.dart';
import 'exercise_picker.dart';
import 'labels.dart';
import 'summary_page.dart';
import 'training.dart';
import 'training_page.dart';
import 'voice_set.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  late final AppData _data = context.dataNow;
  late final ActiveWorkout? _w = _data.active;
  late final _notes = TextEditingController(text: _w?.notes);
  late String? _open = _w?.exercises.where((e) => !e.allDone).firstOrNull?.exerciseId;
  bool _finishing = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _save([VoidCallback? change]) {
    setState(change ?? () {});
    unawaited(_data.saveActive(_w!));
  }

  int get _rest => _data.restSeconds(context.profileNow.data?.profile.restSeconds ?? 90);

  void _toggle(ActiveExercise e, ActiveSet s) {
    final l = context.l10n;
    if (!s.done && (s.weight == null || s.reps == null)) {
      final field = s.weight == null ? l.weightKg : l.reps;
      showSnack(context,
          l.errField(field, s.weight == null ? l.ruleSetWeight : l.ruleIntRange(1, 100)));
      return;
    }
    HapticFeedback.selectionClick();
    _save(() {
      s.done = !s.done;
      if (s.done) {
        _w!.restUntil = _data.now().add(Duration(seconds: _rest));
        // The next set starts from what was just lifted (FP-39).
        final next = e.sets.where((x) => !x.done).firstOrNull;
        if (next != null) {
          next.weight ??= s.weight;
          next.reps ??= s.reps;
        }
        if (e.allDone) {
          _open = _w.exercises.where((x) => !x.allDone).firstOrNull?.exerciseId;
        }
      }
    });
    if (s.done) {
      unawaited(_scheduleRest(_w!.restUntil!, l));
    }
  }

  /// Fills the next sets with what was said and marks them as done.
  Future<void> _speak(ActiveExercise e) async {
    final x = _data.exercise(e.exerciseId);
    final next = e.sets.where((s) => !s.done).firstOrNull;
    final said = await askForSet(context,
        exercise: catalogText(context, x?.name ?? ''),
        weighted: x?.weighted ?? true,
        planned: next?.weight ?? e.sets.lastOrNull?.weight);
    if (said == null || !mounted) return;
    for (var i = 0; i < said.sets; i++) {
      var s = e.sets.where((s) => !s.done).firstOrNull;
      if (s == null) e.sets.add(s = ActiveSet(id: _data.newId()));
      s
        ..weight = said.weight
        ..reps = said.reps
        ..rpe = said.rpe ?? s.rpe;
      _toggle(e, s);
    }
  }

  Future<void> _scheduleRest(DateTime until, AppLocalizations l) async {
    // Asked once, when the first rest starts and it is clear what it is for.
    const asked = 'rest_permission_asked';
    if (_data.setting(asked) == null) {
      await _data.setSetting(asked, '1');
      await notifications.askPermission();
      if (!mounted || _w?.restUntil != until) return;
    }
    await notifications.scheduleRest(until, l.restOver, l.restOverText, l.restChannel);
  }

  void _stopRest() {
    _save(() => _w!.restUntil = null);
    unawaited(notifications.cancelRest());
  }

  Future<void> _addExercise() async {
    final e =
        await pickExercise(context, exclude: {for (final x in _w!.exercises) x.exerciseId});
    if (e == null || !mounted) return;
    _save(() {
      _w.exercises.add(_data.newActiveExercise(e.id));
      _open = e.id;
    });
  }

  Future<void> _discard() async {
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
    if (yes != true || !mounted) return;
    final data = _data;
    final saved = {..._w!.toJson(), 'rest_until': null};
    // The page has its own messages, which close together with it.
    showUndo(context, l.workoutDeleted,
        messenger: ScaffoldMessenger.of(Navigator.of(context).context), () {
      if (data.active == null) data.setActiveWorkout(saved);
    });
    Navigator.pop(context);
    unawaited(notifications.cancelRest());
    await data.setActiveWorkout(null);
  }

  Future<void> _finish() async {
    if (_finishing) return;
    if (_w!.exercises.every((e) => e.doneCount == 0)) {
      showSnack(context, context.l10n.errEmptyWorkout);
      return;
    }
    _finishing = true;
    _w.notes = _notes.text;
    unawaited(notifications.cancelRest());
    final summary = await _data.finishWorkout(_w);
    if (!mounted) return;
    await Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => SummaryPage(summary: summary)));
  }

  Future<void> _changeRest() async {
    final l = context.l10n;
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.restDuration, style: ctx.text.titleLarge),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(spacing: 8, runSpacing: 4, children: [
              for (final s in const [30, 45, 60, 90, 120, 150, 180, 240, 300])
                ChoiceChip(
                  label: Text(clock(Duration(seconds: s))),
                  labelStyle: TextStyle(color: s == _rest ? ctx.colors.surface : ctx.colors.ink),
                  selected: s == _rest,
                  onSelected: (_) => Navigator.pop(ctx, s),
                ),
            ]),
          ),
        ]),
      ),
    );
    if (picked == null || !mounted) return;
    await _data.setSetting('rest_seconds', '$picked');
    if (!mounted) return;
    setState(() {});
    // Also kept in the profile for other devices; fails quietly offline.
    context.profileNow.repository.setRestSeconds(picked).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final w = _w;
    if (w == null) return Scaffold(appBar: AppBar(), body: EmptyState(text: l.historyNone));
    return Scaffold(
      appBar: AppBar(
        title: Text(workoutName(context, _data, w.programId)),
        actions: [
          Elapsed(since: w.startedAt, style: numberStyle(20, color: context.colors.ink)),
          PopupMenuButton<int>(
            onSelected: (v) => switch (v) {
              0 => _changeRest(),
              1 => _data.setShowRpe(!_data.showRpe),
              _ => _discard(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text(l.restDuration)),
              CheckedPopupMenuItem(value: 1, checked: _data.showRpe, child: Text(l.showRpe)),
              PopupMenuItem(value: 2, child: Text(l.discardWorkout)),
            ],
          ),
        ],
      ),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
        if (w.exercises.isEmpty) EmptyState(text: l.noExercisesYet),
        for (final (i, e) in w.exercises.indexed)
          Padding(
            key: ValueKey(e.exerciseId),
            padding: const EdgeInsets.only(bottom: 8),
            child: ExercisePanel(
              number: i + 1,
              item: e,
              open: _open == e.exerciseId,
              onOpen: () =>
                  setState(() => _open = _open == e.exerciseId ? null : e.exerciseId),
              onToggle: (s) => _toggle(e, s),
              onSpeak: () => _speak(e),
              onChanged: _save,
              onRemove: () {
                _save(() => w.exercises.remove(e));
                showUndo(context, l.exerciseDeleted,
                    () => _save(() => w.exercises.insert(math.min(i, w.exercises.length), e)));
              },
              newId: _data.newId,
            ),
          ),
        OutlinedButton.icon(
          onPressed: _addExercise,
          icon: const Icon(Icons.add),
          label: Text(l.addExercise),
          style: OutlinedButton.styleFrom(backgroundColor: context.colors.surface),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _notes,
          maxLength: 300,
          maxLines: null,
          decoration: InputDecoration(labelText: l.workoutNotes),
          onChanged: (v) {
            w.notes = v;
            unawaited(_data.saveActive(w));
          },
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _finish, child: Text(l.finishWorkout)),
      ]),
      bottomNavigationBar: w.restUntil == null
          ? null
          : _RestBar(
              key: ValueKey(w.restUntil), until: w.restUntil!, total: _rest, onStop: _stopRest),
    );
  }
}

/// An exercise with its sets. Without [onToggle] the workout is already over
/// and the sets are only written down.
class ExercisePanel extends StatelessWidget {
  const ExercisePanel({
    super.key,
    required this.number,
    required this.item,
    required this.open,
    required this.onOpen,
    this.onToggle,
    this.onSpeak,
    required this.onChanged,
    required this.onRemove,
    required this.newId,
  });
  final int number;
  final ActiveExercise item;
  final bool open;
  final VoidCallback onOpen;
  final ValueChanged<ActiveSet>? onToggle;
  final VoidCallback? onSpeak;
  final void Function([VoidCallback?]) onChanged;
  final VoidCallback onRemove;
  final String Function() newId;

  /// The last set that isn't done yet, or the last one. An exercise keeps at
  /// least one set; the whole exercise is removed with its own button.
  void _removeSet(BuildContext context) => _remove(
      context, item.sets.lastWhere((s) => !s.done, orElse: () => item.sets.last));

  void _remove(BuildContext context, ActiveSet s) {
    if (item.sets.length < 2) return;
    final at = item.sets.indexOf(s);
    onChanged(() => item.sets.remove(s));
    showUndo(context, context.l10n.setDeleted,
        () => onChanged(() => item.sets.insert(math.min(at, item.sets.length), s)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final data = context.data;
    final x = data.exercise(item.exerciseId);
    final rec = data.recommendation(item.exerciseId);
    final showRpe = data.showRpe;
    final head = context.text.labelSmall!.copyWith(color: c.muted);
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(children: [
              Expanded(child: Text('$number. ${catalogText(context, x?.name ?? '')}', style: context.text.titleMedium)),
              const SizedBox(width: 8),
              Text(
                  onToggle == null
                      ? l.setCount(item.sets.length)
                      : l.setsDoneOf(item.doneCount, item.sets.length),
                  style: numberStyle(16, color: item.allDone ? c.ink : c.muted)),
              const SizedBox(width: 6),
              Icon(item.allDone ? Icons.check : (open ? Icons.expand_less : Icons.expand_more),
                  color: item.allDone ? c.ink : c.muted),
            ]),
          ),
        ),
        if (open) ...[
          if (rec != null && onToggle != null)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration:
                  BoxDecoration(color: c.sunken, borderRadius: BorderRadius.circular(8)),
              child: Builder(builder: (context) {
                final (value, change) = recommendationText(context, rec);
                return Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(l.suggestion, style: context.text.bodySmall),
                      Text(value, style: numberStyle(19, color: c.ink)),
                      Text(change, style: context.text.labelMedium),
                    ]);
              }),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              SizedBox(width: 30, child: Text(l.setNr, style: head, textAlign: TextAlign.center)),
              Expanded(
                  flex: 5, child: Text(l.weightKg, style: head, textAlign: TextAlign.center)),
              Expanded(flex: 4, child: Text(l.reps, style: head, textAlign: TextAlign.center)),
              if (showRpe)
                SizedBox(width: 52, child: Text(l.rpe, style: head, textAlign: TextAlign.center)),
              if (onToggle != null) const SizedBox(width: 56),
            ]),
          ),
          for (final (i, s) in item.sets.indexed)
            Dismissible(
              key: ValueKey(s.id),
              direction: item.sets.length > 1
                  ? DismissDirection.endToStart
                  : DismissDirection.none,
              background: Container(
                color: c.error,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: Icon(Icons.delete_outline, color: c.surface),
              ),
              onDismissed: (_) => _remove(context, s),
              child: _SetRow(
                  number: i + 1,
                  set: s,
                  showRpe: showRpe,
                  onToggle: onToggle == null ? null : () => onToggle!(s),
                  onChanged: onChanged),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
            child: Wrap(alignment: WrapAlignment.spaceBetween, children: [
              TextButton.icon(
                onPressed: () => onChanged(() {
                  final last = item.sets.lastOrNull;
                  item.sets.add(ActiveSet(
                      id: newId(),
                      weight: last?.weight ?? (x?.weighted ?? true ? null : 0),
                      reps: last?.reps ?? PlannedExercise.defaultMin));
                }),
                icon: const Icon(Icons.add),
                label: Text(l.addSet),
              ),
              TextButton.icon(
                onPressed: item.sets.length > 1 ? () => _removeSet(context) : null,
                icon: const Icon(Icons.remove),
                label: Text(l.removeSetShort, semanticsLabel: l.removeSet),
              ),
              if (onSpeak != null)
                TextButton.icon(
                  onPressed: onSpeak,
                  icon: const Icon(Icons.mic),
                  label: Text(l.voiceSet),
                ),
              if (item.doneCount == 0)
                TextButton(
                    onPressed: onRemove,
                    style: TextButton.styleFrom(foregroundColor: c.muted),
                    child: Text(l.removeExercise)),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow(
      {required this.number,
      required this.set,
      required this.showRpe,
      this.onToggle,
      required this.onChanged});
  final int number;
  final ActiveSet set;
  final bool showRpe;
  final VoidCallback? onToggle;
  final void Function([VoidCallback?]) onChanged;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  final _weight = TextEditingController();
  final _reps = TextEditingController();
  final _weightFocus = FocusNode();
  final _repsFocus = FocusNode();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fill();
  }

  @override
  void didUpdateWidget(_SetRow old) {
    super.didUpdateWidget(old);
    _fill();
  }

  /// Values can also come from the previous set; never while typing.
  void _fill() {
    final s = widget.set;
    if (!_weightFocus.hasFocus && s.weight != null) _weight.text = kg(context, s.weight!);
    if (!_repsFocus.hasFocus && s.reps != null) _reps.text = '${s.reps}';
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    super.dispose();
  }

  Future<void> _pickRpe() async {
    final v = await showRpePicker(context, widget.set.rpe);
    if (v != null) widget.onChanged(() => widget.set.rpe = v == 0 ? null : v);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final s = widget.set;
    Widget field(TextEditingController ctl, FocusNode focus, String label, bool wrong,
            bool decimal, ValueChanged<String> onChanged) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Semantics(
            label: '$label, ${l.setNr} ${widget.number}',
            child: TextField(
              controller: ctl,
              focusNode: focus,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.numberWithOptions(decimal: decimal),
              style: numberStyle(21, color: c.ink),
              onTap: () =>
                  ctl.selection = TextSelection(baseOffset: 0, extentOffset: ctl.text.length),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: s.done ? c.sunken : c.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                        color: wrong ? c.error : (s.done ? c.sunken : c.line))),
              ),
              onChanged: onChanged,
            ),
          ),
        );
    return ColoredBox(
      color: c.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(children: [
          SizedBox(
              width: 30,
              child: Text('${widget.number}',
                  textAlign: TextAlign.center, style: numberStyle(18, color: c.muted))),
          Expanded(
            flex: 5,
            child: field(_weight, _weightFocus, l.weightKg,
                _weight.text.isNotEmpty && s.weight == null, true, (v) {
              widget.onChanged(() {
                s.weight = parseSetWeight(v);
                if (s.weight == null) s.done = false;
              });
            }),
          ),
          Expanded(
            flex: 4,
            child: field(
                _reps, _repsFocus, l.reps, _reps.text.isNotEmpty && s.reps == null, false, (v) {
              widget.onChanged(() {
                final n = int.tryParse(v.trim());
                s.reps = n == null || n < 1 || n > 100 ? null : n;
                if (s.reps == null) s.done = false;
              });
            }),
          ),
          if (widget.showRpe)
          SizedBox(
            width: 52,
            height: 48,
            child: TextButton(
              onPressed: _pickRpe,
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(s.rpe == null ? '–' : '${s.rpe}',
                  semanticsLabel: '${l.rpe} ${s.rpe ?? l.notSet}',
                  style: numberStyle(18, color: s.rpe == null ? c.muted : c.ink)),
            ),
          ),
          if (widget.onToggle != null) ...[
            const SizedBox(width: 6),
            Semantics(
              checked: s.done,
              label: '${l.done}, ${l.setNr} ${widget.number}',
              child: Material(
                color: s.done ? c.ink : c.surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: s.done ? c.ink : c.muted, width: 1.5)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: widget.onToggle,
                  child: SizedBox(
                      width: 50,
                      height: 48,
                      child: s.done ? Icon(Icons.check, color: c.surface) : null),
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

/// 1–10, 0 for "leave empty", null when closed without a choice.
Future<int?> showRpePicker(BuildContext context, int? current) => showModalBottomSheet<int>(
      context: context,
      builder: (ctx) {
        final l = ctx.l10n;
        final c = ctx.colors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(l.rpeTitle, style: ctx.text.titleLarge),
              const SizedBox(height: 4),
              Text(l.rpeHint, style: ctx.text.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              for (final from in [1, 6])
                Row(children: [
                  for (var v = from; v < from + 5; v++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Material(
                          color: v == current ? c.ink : c.sunken,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => Navigator.pop(ctx, v),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Text('$v',
                                  textAlign: TextAlign.center,
                                  style:
                                      numberStyle(22, color: v == current ? c.surface : c.ink)),
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
              const SizedBox(height: 6),
              TextButton(onPressed: () => Navigator.pop(ctx, 0), child: Text(l.rpeClear)),
            ]),
          ),
        );
      },
    );

/// Time left to rest; vibrates at the end (FP-40).
class _RestBar extends StatefulWidget {
  const _RestBar({super.key, required this.until, required this.total, required this.onStop});
  final DateTime until;
  final int total;
  final VoidCallback onStop;

  @override
  State<_RestBar> createState() => _RestBarState();
}

class _RestBarState extends State<_RestBar> {
  Timer? _timer;

  Duration get _left => widget.until.difference(context.dataNow.now());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_left <= Duration.zero) {
        _timer?.cancel();
        // Not when the app is reopened long after the rest was over.
        if (_left > const Duration(seconds: -3)) HapticFeedback.vibrate();
        widget.onStop();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final left = _left.isNegative ? Duration.zero : _left;
    final shown = Duration(seconds: (left.inMilliseconds / 1000).ceil());
    return Material(
      color: c.rubber,
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (left.inMilliseconds / (widget.total * 1000)).clamp(0.0, 1.0),
              child: Container(height: 4, color: c.plate),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(children: [
              Text(l.restTimer, style: context.text.titleSmall?.copyWith(color: c.onRubber)),
              const SizedBox(width: 12),
              Expanded(child: Text(clock(shown), style: numberStyle(30, color: c.onRubber))),
              TextButton(
                onPressed: widget.onStop,
                style: TextButton.styleFrom(foregroundColor: c.onRubber),
                child: Text(l.restSkip),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
