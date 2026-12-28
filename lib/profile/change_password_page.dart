// FP-11: password change; the current password is required.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../common/messages.dart';
import 'profile_repository.dart';
import 'validators.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, required this.repository});
  final ProfileRepository repository;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  bool _show = false;
  String? _currentError;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() {
      _currentError = null;
      _error = null;
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.repository.changePassword(_current.text, _new.text);
      if (!mounted) return;
      showSnack(context, l.passwordChanged);
      Navigator.of(context).pop();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.code == 'invalid_credentials') {
          _currentError = l.errField(l.currentPassword, l.ruleCurrentPassword);
        } else if (e.code == 'same_password' || e.code == 'weak_password') {
          _error = l.errField(l.newPassword, l.rulePassword);
        } else {
          _error = serverError(l, e);
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = serverError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.changePassword),
        actions: [
          IconButton(
            icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _show = !_show),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _current,
                obscureText: !_show,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                    labelText: l.currentPassword, errorText: _currentError, errorMaxLines: 3),
                validator: (v) => (v ?? '').isEmpty
                    ? fieldError(l, l.currentPassword, const RuleError(FieldRule.required))
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _new,
                obscureText: !_show,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(labelText: l.newPassword, errorMaxLines: 3),
                validator: (v) => fieldError(l, l.newPassword, checkPassword(v ?? '')),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _repeat,
                obscureText: !_show,
                decoration: InputDecoration(labelText: l.passwordRepeat, errorMaxLines: 3),
                validator: (v) =>
                    fieldError(l, l.passwordRepeat, checkPasswordRepeat(v ?? '', _new.text)),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                      textAlign: TextAlign.center),
                ),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
