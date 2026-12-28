// Registration (FP-01 – FP-03). After sign-up AuthGate opens the profile
// form, which must be saved before the rest of the app opens (FP-04).
import 'package:flutter/material.dart';

import '../common/language_menu.dart';
import '../common/messages.dart';
import '../profile/privacy_page.dart';
import '../profile/profile_repository.dart';
import '../profile/validators.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.repository});
  final ProfileRepository repository;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  final _username = TextEditingController();
  bool _busy = false;
  bool _showPassword = false;
  bool _privacy = false;
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _repeat.dispose();
    _username.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() => _submitted = true);
    if (!_form.currentState!.validate() || !_privacy) return;
    final l = context.l10n;
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!await widget.repository.usernameAvailable(_username.text)) {
        setState(() => _error = l.errTaken);
        return;
      }
      final res =
          await widget.repository.signUp(_email.text, _password.text, _username.text);
      if (!mounted) return;
      if (res.session == null) {
        // Email confirmation is on in Supabase: the user signs in after confirming.
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            content: Text(l.signUpCheckEmail),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close)),
            ],
          ),
        );
      }
      // With a session AuthGate has already closed this screen and shows the
      // profile form.
      if (mounted) navigator.pop();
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
      appBar: AppBar(title: Text(l.createAccount), actions: const [LanguageMenuButton()]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  decoration: InputDecoration(labelText: l.email, errorMaxLines: 3),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: (v) => fieldError(l, l.email, checkEmail(v ?? '')),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _username,
                  decoration: InputDecoration(labelText: l.username, errorMaxLines: 3),
                  autofillHints: const [AutofillHints.newUsername],
                  textInputAction: TextInputAction.next,
                  maxLength: 20,
                  validator: (v) => fieldError(l, l.username, checkUsername(v ?? '')),
                ),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _password,
                  decoration: InputDecoration(
                    labelText: l.password,
                    errorMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: _showPassword ? l.hidePassword : l.showPassword,
                      icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  obscureText: !_showPassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  validator: (v) => fieldError(l, l.password, checkPassword(v ?? '')),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _repeat,
                  decoration: InputDecoration(labelText: l.passwordRepeat, errorMaxLines: 3),
                  obscureText: !_showPassword,
                  onFieldSubmitted: (_) => _register(),
                  validator: (v) =>
                      fieldError(l, l.passwordRepeat, checkPasswordRepeat(v ?? '', _password.text)),
                ),
                const SizedBox(height: 12),
                PrivacyCheck(
                  value: _privacy,
                  error: _submitted && !_privacy,
                  onChanged: (v) => setState(() => _privacy = v),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                        textAlign: TextAlign.center),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _register,
                  child: _busy
                      ? const SizedBox(
                          height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l.signUp),
                ),
                TextButton(
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  child: Text(l.haveAccount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
