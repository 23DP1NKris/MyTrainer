// The user's own program: a name and exercises. Kept on the phone first, so it
// works without a connection.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/tables.dart';
import '../moderation/moderation_page.dart' show confirm;
import '../theme/layout.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'program_lines.dart';
import 'training.dart';

/// Returns true when the program was deleted.
class OwnProgramPage extends StatefulWidget {
  const OwnProgramPage({super.key, this.program});
  final Program? program;

  @override
  State<OwnProgramPage> createState() => _OwnProgramPageState();
}

class _OwnProgramPageState extends State<OwnProgramPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.program?.name);
  late final _lines = linesOf(widget.program);
  String? _linesError;
  bool _changed = false;

  @override
  void dispose() {
    _name.dispose();
    for (final x in _lines) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final valid = _form.currentState!.validate();
    setState(() => _linesError = checkLines(l, _lines, valid: valid));
    if (!valid || _linesError != null) return;
    final data = context.dataNow;
    await data.put(T.ownPrograms, [
      {
        'id': widget.program?.id ?? data.newId(),
        'name': _name.text.trim(),
        'exercises': [for (final x in _lines) x.toRow()],
      }
    ]);
    if (!mounted) return;
    showSnack(context, l.msgSaved);
    Navigator.pop(context, false);
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (!await confirm(context, l.deleteProgramConfirm, l.delete) || !mounted) return;
    await context.dataNow.delete(T.ownPrograms, widget.program!.id);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _leave() async {
    final l = context.l10n;
    if (await confirm(context, l.discardChanges, l.discard) && mounted) {
      Navigator.pop(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopScope<bool>(
      canPop: !_changed,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.program == null ? l.newProgram : l.editProgram)),
        body: Form(
          key: _form,
          onChanged: () => setState(() => _changed = true),
          child: SingleChildScrollView(
            padding: pagePadding(context, top: 8, bottom: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(
                controller: _name,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.programName, errorMaxLines: 3),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? l.errField(l.programName, l.ruleRequired)
                    : null,
              ),
              SectionTitle(l.programExercises),
              ProgramLines(
                lines: _lines,
                error: _linesError,
                onChanged: (change) => setState(() {
                  change();
                  _changed = true;
                  _linesError = null;
                }),
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: Text(l.save)),
              if (widget.program != null)
                TextButton(
                    onPressed: _delete,
                    child: Text(l.deleteProgram, style: TextStyle(color: context.colors.error))),
            ]),
          ),
        ),
      ),
    );
  }
}
