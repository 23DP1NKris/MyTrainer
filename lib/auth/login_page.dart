// Sign-in (FP-05, FP-07) and password reset request (FP-10).
import 'package:flutter/material.dart';

import '../common/language_menu.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../profile/privacy_page.dart';
import '../profile/profile_repository.dart';
import '../profile/validators.dart';
import 'barbell_header.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.repository});
  final ProfileRepository repository;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _showPassword = false;
  bool _google = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.repository.googleEnabled().then((on) {
      if (mounted && on) setState(() => _google = true);
    });
  }

  /// Accepting the policy comes first: signing in may create the account.
  Future<void> _signInGoogle() async {
    if (!await askPrivacy(context) || !mounted) return;
    try {
      await widget.repository.signInWithGoogle();
    } catch (e) {
      if (mounted) setState(() => _error = serverError(context.l10n, e));
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.signIn(_email.text, _password.text);
      // AuthGate switches to the app when the session arrives.
    } catch (e) {
      if (mounted) setState(() => _error = serverError(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => _ResetPasswordDialog(
        repository: widget.repository,
        initialEmail: _email.text,
      ),
    );
    if (sent == true && mounted) showSnack(context, context.l10n.msgResetSent);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            const SizedBox(width: double.infinity, child: BarbellHeader()),
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top,
              end: 4,
              child: IconTheme(
                  data: IconThemeData(color: context.colors.onRubber),
                  child: const LanguageMenuButton()),
            ),
          ]),
          Padding(
            padding: pagePadding(context, top: 24, bottom: 24),
            child: Form(
              key: _form,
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
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: l.password,
                      suffixIcon: IconButton(
                        tooltip: _showPassword ? l.hidePassword : l.showPassword,
                        icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    obscureText: !_showPassword,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _signIn(),
                    // Only "required" here: KĻ-03 must not say which field is wrong.
                    validator: (v) => (v ?? '').isEmpty
                        ? fieldError(l, l.password, const RuleError(FieldRule.required))
                        : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: _resetPassword, child: Text(l.forgotPassword)),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!,
                          style: TextStyle(color: theme.colorScheme.error),
                          textAlign: TextAlign.center),
                    ),
                  FilledButton(
                    onPressed: _busy ? null : _signIn,
                    child: _busy
                        ? const SizedBox(
                            height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(l.signIn),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => RegisterPage(repository: widget.repository))),
                    child: Text(l.noAccount),
                  ),
                  if (_google)
                    OutlinedButton(
                        onPressed: _busy ? null : _signInGoogle, child: Text(l.signInGoogle)),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.repository, required this.initialEmail});
  final ProfileRepository repository;
  final String initialEmail;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.sendPasswordReset(_email.text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = serverError(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.resetPasswordTitle),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.resetPasswordIntro),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: InputDecoration(labelText: l.email, errorMaxLines: 3),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => fieldError(l, l.email, checkEmail(v ?? '')),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
        FilledButton(onPressed: _busy ? null : _send, child: Text(l.sendResetLink)),
      ],
    );
  }
}
