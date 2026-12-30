// Administration (FP-59 – FP-65): users, programs, exercises and the daily
// limit of food recognition.
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../l10n/app_localizations.dart';
import '../moderation/moderation_page.dart' show loadError;
import '../profile/profile.dart';
import '../profile/validators.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import '../training/catalog_names.dart';
import '../training/labels.dart';
import '../training/training.dart';
import 'admin_repository.dart';
import 'catalog_forms.dart';
import 'user_page.dart';

String roleLabel(AppLocalizations l, UserRole r) => switch (r) {
      UserRole.user => l.roleUser,
      UserRole.moderator => l.roleModerator,
      UserRole.admin => l.roleAdmin,
    };

class AdminPage extends StatefulWidget {
  AdminPage({super.key, AdminRepository? repository, this.section = 0})
      : repository = repository ?? AdminRepository();
  final AdminRepository repository;
  final int section;

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late int _section = widget.section;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(l.administration)),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
        Wrap(spacing: 6, children: [
          for (final (i, label)
              in [l.users, l.programs, l.exercisesTitle, l.settings].indexed)
            ChoiceChip(
              label: Text(label),
              labelStyle: TextStyle(color: i == _section ? c.surface : c.ink),
              selected: i == _section,
              onSelected: (_) => setState(() => _section = i),
            ),
        ]),
        const SizedBox(height: 10),
        switch (_section) {
          0 => _Users(widget.repository),
          1 => _Programs(widget.repository),
          2 => _Exercises(widget.repository),
          _ => _Settings(widget.repository),
        },
      ]),
    );
  }
}

class _Users extends StatefulWidget {
  const _Users(this.repository);
  final AdminRepository repository;

  @override
  State<_Users> createState() => _UsersState();
}

class _UsersState extends State<_Users> {
  String _query = '';
  Timer? _typing;
  List<UserSummary>? _items;
  Object? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() => _error = null);
    try {
      final items = await widget.repository.users(_query);
      if (mounted && request == _request) setState(() => _items = items);
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final items = _items;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        maxLength: 50,
        decoration: InputDecoration(
            hintText: l.searchUsers, counterText: '', prefixIcon: const Icon(Icons.search)),
        onChanged: (v) {
          _query = v;
          _typing?.cancel();
          _typing = Timer(const Duration(milliseconds: 350), _load);
        },
      ),
      const SizedBox(height: 10),
      if (_error != null)
        EmptyState(text: loadError(l, _error!), action: l.retry, onAction: _load)
      else if (items == null)
        const Padding(
            padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
      else if (items.isEmpty)
        EmptyState(text: l.usersNone)
      else
        Panel(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (i, u) in items.indexed) ...[
              if (i > 0) const Divider(indent: 16),
              ListTile(
                title: Text(u.username ?? l.notSet, style: context.text.titleMedium),
                subtitle: Text(
                    '${u.email}\n${roleLabel(l, u.role)} · ${l.registeredOn(formatDate(u.createdAt))}',
                    style: context.text.bodySmall),
                isThreeLine: true,
                trailing: u.blocked
                    ? Text(l.statusBlocked,
                        style: context.text.titleSmall?.copyWith(color: c.error))
                    : Icon(Icons.chevron_right, color: c.muted),
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => UserPage(user: u, repository: widget.repository)));
                  if (mounted) await _load();
                },
              ),
            ],
          ]),
        ),
    ]);
  }
}

class _Programs extends StatelessWidget {
  const _Programs(this.repository);
  final AdminRepository repository;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _CatalogList(
      add: l.newProgram,
      items: [
        for (final p in context.data.programs())
          (catalogText(context, p.name), '${difficultyLabel(l, p.difficulty)} · ${l.exerciseCount(p.exercises.length)}',
              ProgramFormPage(repository: repository, program: p)),
      ],
      form: ProgramFormPage(repository: repository),
    );
  }
}

class _Exercises extends StatelessWidget {
  const _Exercises(this.repository);
  final AdminRepository repository;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _CatalogList(
      add: l.newExercise,
      items: [
        for (final e in context.data.findExercises())
          (catalogText(context, e.name), '${muscleLabel(l, e.muscle)} · ${e.weighted ? l.weighted : l.bodyweight}',
              ExerciseFormPage(repository: repository, exercise: e)),
      ],
      form: ExerciseFormPage(repository: repository),
    );
  }
}

class _CatalogList extends StatelessWidget {
  const _CatalogList({required this.add, required this.items, required this.form});
  final String add;
  final List<(String, String, Widget)> items;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton.icon(
          onPressed: () => open(form), icon: const Icon(Icons.add), label: Text(add)),
      const SizedBox(height: 10),
      if (items.isNotEmpty)
        Panel(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (i, (title, sub, page)) in items.indexed) ...[
              if (i > 0) const Divider(indent: 16),
              ListTile(
                title: Text(title, style: context.text.bodyLarge),
                subtitle: Text(sub, style: context.text.bodySmall),
                trailing: Icon(Icons.chevron_right, color: context.colors.muted),
                onTap: () => open(page),
              ),
            ],
          ]),
        ),
    ]);
  }
}

class _Settings extends StatefulWidget {
  const _Settings(this.repository);
  final AdminRepository repository;

  @override
  State<_Settings> createState() => _SettingsState();
}

class _SettingsState extends State<_Settings> {
  final _limit = TextEditingController();
  String? _error;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final v = await widget.repository.aiLimit();
      if (mounted) setState(() => _limit.text = '$v');
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _save() async {
    final l = context.l10n;
    final e = fieldError(l, l.aiLimit, checkIntRange(_limit.text, 0, 100));
    setState(() => _error = e);
    if (e != null) return;
    try {
      await widget.repository.setAiLimit(int.parse(_limit.text.trim()));
      if (mounted) showSnack(context, l.msgSaved);
    } catch (e) {
      if (mounted) showSnack(context, loadError(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_loadError != null) {
      return EmptyState(text: loadError(l, _loadError!), action: l.retry, onAction: _load);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: _limit,
        keyboardType: TextInputType.number,
        style: numberStyle(28, color: context.colors.ink),
        decoration: InputDecoration(
            labelText: l.aiLimit,
            helperText: l.aiLimitHint,
            helperMaxLines: 3,
            errorText: _error,
            errorMaxLines: 3),
      ),
      const SizedBox(height: 14),
      FilledButton(onPressed: _save, child: Text(l.save)),
    ]);
  }
}
