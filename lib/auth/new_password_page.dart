// A new password after opening the reset link (FP-10).
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../profile/profile_repository.dart';
import '../profile/validators.dart';
import '../theme/layout.dart';

class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key, required this.repository});
  final ProfileRepository repository;

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      await widget.repository.setNewPassword(_password.text);
      if (!mounted) return;
      showSnack(context, l.passwordChanged);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, serverError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.newPasswordTitle)),
      body: Form(
        key: _form,
        child: ListView(padding: pagePadding(context, top: 16, bottom: 16), children: [
          TextFormField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(labelText: l.newPassword, errorMaxLines: 3),
            validator: (v) => fieldError(l, l.newPassword, checkPassword(v ?? '')),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _repeat,
            obscureText: true,
            decoration: InputDecoration(labelText: l.passwordRepeat, errorMaxLines: 3),
            validator: (v) =>
                fieldError(l, l.passwordRepeat, checkPasswordRepeat(v ?? '', _password.text)),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
        ]),
      ),
    );
  }
}
