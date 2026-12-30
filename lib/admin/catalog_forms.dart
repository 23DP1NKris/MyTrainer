// Forms for exercises (6.6.–6.9.) and programs (6.1.–6.5.).
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import '../moderation/moderation_page.dart' show confirm, loadError;
import '../nutrition/labels.dart' show parseIn;
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import '../training/catalog_names.dart';
import '../training/exercise_picker.dart';
import '../training/labels.dart';
import '../training/training.dart';
import 'admin_repository.dart';

String? _checkName(AppLocalizations l, String label, String? v) {
  final n = (v ?? '').trim().length;
  if (n == 0) return l.errField(label, l.ruleRequired);
  return n < 3 || n > 60 ? l.errField(label, l.ruleLength(3, 60)) : null;
}

/// Saves on the server, then brings the new catalogue to this phone.
mixin _CatalogSaving<W extends StatefulWidget> on State<W> {
  bool busy = false;

  Future<void> send(Future<void> Function() action, {String? inUse}) async {
    final l = context.l10n;
    final data = context.dataNow;
    setState(() => busy = true);
    try {
      await action();
      await data.sync();
      if (!mounted) return;
      showSnack(context, l.msgSaved);
      Navigator.pop(context);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      showSnack(
          context,
          switch (e.code) {
            '23505' => l.errNameTaken,
            '23503' when inUse != null => inUse,
            _ => serverError(l, e),
          });
    } catch (e) {
      if (mounted) showSnack(context, loadError(l, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

class ExerciseFormPage extends StatefulWidget {
  const ExerciseFormPage({super.key, required this.repository, this.exercise});
  final AdminRepository repository;
  final Exercise? exercise;

  @override
  State<ExerciseFormPage> createState() => _ExerciseFormPageState();
}

class _ExerciseFormPageState extends State<ExerciseFormPage> with _CatalogSaving {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.exercise?.name);
  final _step = TextEditingController();
  late MuscleGroup? _muscle = widget.exercise?.muscle;
  late bool _weighted = widget.exercise?.weighted ?? true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_step.text.isEmpty) {
      _step.text = fmt(context, widget.exercise?.step ?? 2.5, decimals: 1);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _step.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final id = widget.exercise?.id ?? context.dataNow.newId();
    send(() => widget.repository.saveExercise({
          'id': id,
          'name': _name.text.trim(),
          'muscle_group': _muscle!.db,
          'type': _weighted ? 'weighted' : 'bodyweight',
          'weight_step': _weighted ? parseIn(_step.text, 0.5, 10) : null,
        }));
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final id = widget.exercise!.id;
    if (context.dataNow.rows(T.programExercises).any((r) => r['exercise_id'] == id)) {
      showSnack(context, l.errExerciseUsed);
      return;
    }
    if (!await confirm(context, l.deleteExerciseConfirm, l.delete)) return;
    await send(() => widget.repository.delete(T.exercises, id), inUse: l.errExerciseInWorkouts);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise == null ? l.newExercise : l.editExercise)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: pagePadding(context, top: 8, bottom: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: _name,
              maxLength: 60,
              decoration: InputDecoration(labelText: l.exerciseName, errorMaxLines: 3),
              validator: (v) => _checkName(l, l.exerciseName, v),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<MuscleGroup>(
              initialValue: _muscle,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.muscleGroup, errorMaxLines: 3),
              items: [
                for (final m in MuscleGroup.values)
                  DropdownMenuItem(value: m, child: Text(muscleLabel(l, m))),
              ],
              onChanged: (v) => _muscle = v,
              validator: (v) => v == null ? l.errField(l.muscleGroup, l.ruleRequired) : null,
            ),
            SectionTitle(l.exerciseType),
            Wrap(spacing: 6, children: [
              for (final w in [true, false])
                ChoiceChip(
                  label: Text(w ? l.weighted : l.bodyweight),
                  labelStyle: TextStyle(color: w == _weighted ? c.surface : c.ink),
                  selected: w == _weighted,
                  onSelected: (_) => setState(() => _weighted = w),
                ),
            ]),
            if (_weighted) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _step,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.weightStep, errorMaxLines: 3),
                validator: (v) => parseIn(v ?? '', 0.5, 10) == null
                    ? l.errField(l.weightStep,
                        l.ruleDecimal(fmt(context, 0.5, decimals: 1), fmt(context, 10)))
                    : null,
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: busy ? null : _save, child: Text(l.save)),
            if (widget.exercise != null)
              TextButton(
                  onPressed: busy ? null : _delete,
                  child: Text(l.deleteExercise, style: TextStyle(color: c.error))),
          ]),
        ),
      ),
    );
  }
}

class _Line {
  _Line(this.exerciseId, int sets, int from, int to)
      : sets = TextEditingController(text: '$sets'),
        from = TextEditingController(text: '$from'),
        to = TextEditingController(text: '$to');
  final String exerciseId;
  final TextEditingController sets, from, to;

  void dispose() {
    sets.dispose();
    from.dispose();
    to.dispose();
  }
}

class ProgramFormPage extends StatefulWidget {
  const ProgramFormPage({super.key, required this.repository, this.program});
  final AdminRepository repository;
  final Program? program;

  @override
  State<ProgramFormPage> createState() => _ProgramFormPageState();
}

class _ProgramFormPageState extends State<ProgramFormPage> with _CatalogSaving {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.program?.name);
  late final _description = TextEditingController(text: widget.program?.description);
  late final _minutes = TextEditingController(text: widget.program?.minutes.toString());
  late Difficulty? _difficulty = widget.program?.difficulty;
  late final List<_Line> _lines = [
    for (final e in widget.program?.exercises ?? const <PlannedExercise>[])
      _Line(e.exerciseId, e.sets, e.repsMin, e.repsMax)
  ];
  String? _linesError;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _minutes.dispose();
    for (final x in _lines) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    final e = await pickExercise(context);
    if (e != null && mounted) {
      setState(() {
        _lines.add(_Line(e.id, 3, PlannedExercise.defaultMin, 12));
        _linesError = null;
      });
    }
  }

  void _save() {
    final l = context.l10n;
    final valid = _form.currentState!.validate();
    int n(TextEditingController c) => int.parse(c.text.trim());
    String? error;
    if (_lines.isEmpty || _lines.length > 15) {
      error = l.errField(l.programExercises, l.ruleProgramExercises);
    } else if (valid && _lines.any((x) => n(x.from) > n(x.to))) {
      error = l.errField(l.programExercises, l.ruleRepsRange);
    }
    setState(() => _linesError = error);
    if (!valid || error != null) return;
    final id = widget.program?.id ?? context.dataNow.newId();
    final Rec row = {
      'id': id,
      'name': _name.text.trim(),
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'duration_min': n(_minutes),
      'difficulty': _difficulty!.name,
    };
    send(() => widget.repository.saveProgram(row, [
          for (final x in _lines)
            {
              'exercise_id': x.exerciseId,
              'sets': n(x.sets),
              'reps_min': n(x.from),
              'reps_max': n(x.to),
            }
        ]));
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (!await confirm(context, l.deleteProgramConfirm, l.delete)) return;
    await send(() => widget.repository.delete(T.programs, widget.program!.id));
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.program == null ? l.newProgram : l.editProgram)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: pagePadding(context, top: 8, bottom: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: _name,
              maxLength: 60,
              decoration: InputDecoration(labelText: l.programName, errorMaxLines: 3),
              validator: (v) => _checkName(l, l.programName, v),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _description,
              maxLength: 500,
              minLines: 2,
              maxLines: 6,
              decoration:
                  InputDecoration(labelText: l.programDescription, helperText: l.optionalField),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _minutes,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.programMinutes, errorMaxLines: 3),
              validator: (v) => fieldError(l, l.programMinutes, checkIntRange(v ?? '', 10, 240)),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Difficulty>(
              initialValue: _difficulty,
              decoration: InputDecoration(labelText: l.difficulty, errorMaxLines: 3),
              items: [
                for (final d in Difficulty.values)
                  DropdownMenuItem(value: d, child: Text(difficultyLabel(l, d))),
              ],
              onChanged: (v) => _difficulty = v,
              validator: (v) => v == null ? l.errField(l.difficulty, l.ruleRequired) : null,
            ),
            SectionTitle(l.programExercises),
            for (final (i, x) in _lines.indexed)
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
                                setState(() => _lines.insert(i - 1, _lines.removeAt(i)))),
                      IconButton(
                          tooltip: l.removeExercise,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _lines.removeAt(i).dispose())),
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
            if (_linesError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(_linesError!,
                    style: context.text.bodySmall?.copyWith(color: c.error)),
              ),
            OutlinedButton.icon(
                onPressed: _lines.length >= 15 ? null : _add,
                icon: const Icon(Icons.add),
                label: Text(l.addExercise)),
            const SizedBox(height: 20),
            FilledButton(onPressed: busy ? null : _save, child: Text(l.save)),
            if (widget.program != null)
              TextButton(
                  onPressed: busy ? null : _delete,
                  child: Text(l.deleteProgram, style: TextStyle(color: c.error))),
          ]),
        ),
      ),
    );
  }
}
