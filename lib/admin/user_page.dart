// One user: role, blocking, profile data and deletion (FP-60 – FP-62).
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../moderation/moderation_page.dart' show askReason, confirm, loadError;
import '../profile/profile.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_form_page.dart';
import '../profile/profile_repository.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'admin_page.dart' show roleLabel;
import 'admin_repository.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key, required this.user, required this.repository});
  final UserSummary user;
  final AdminRepository repository;

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  Profile? _p;
  Object? _error;
  bool _busy = false;

  bool get _isMe => widget.user.id == widget.repository.myId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final p = await widget.repository.profile(widget.user.id);
      if (mounted) setState(() => _p = p);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showSnack(context, context.l10n.msgSaved);
      return true;
    } catch (e) {
      if (mounted) showSnack(context, loadError(context.l10n, e));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setRole(UserRole role) async {
    if (role == _p!.role) return;
    if (_isMe && role != UserRole.admin) {
      showSnack(context, context.l10n.errOwnRole);
      return;
    }
    await _run(() => widget.repository.updateProfile(widget.user.id, {'role': role.name}));
    await _load();
  }

  Future<void> _block() async {
    final l = context.l10n;
    final reason = await askReason(context, l.block, l.blockReason, l.blockReasonHint);
    if (reason == null) return;
    await _run(() => widget.repository
        .updateProfile(widget.user.id, {'status': 'blocked', 'block_reason': reason}));
    await _load();
  }

  Future<void> _unblock() async {
    await _run(() => widget.repository.updateProfile(widget.user.id, {'status': 'active'}));
    await _load();
  }

  Future<void> _edit() async {
    // Only holds the shown data; saving goes through the administrator's call.
    final controller = ProfileController(ProfileRepository())
      ..data = ProfileData(profile: _p!, email: widget.user.email);
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ProfileFormPage(
        controller: controller,
        onSave: (p) => widget.repository.updateProfile(p.id, p.toUpdateRow()),
      ),
    ));
    controller.dispose();
    if (mounted) await _load();
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final name = _p?.username ?? widget.user.email;
    if (!await confirm(context, l.deleteUserConfirm(name), l.delete) || !mounted) return;
    if (await _run(() => widget.repository.deleteUser(widget.user.id)) && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final p = _p;
    return Scaffold(
      appBar: AppBar(title: Text(p?.username ?? widget.user.username ?? l.notSet)),
      body: _error != null
          ? EmptyState(text: loadError(l, _error!), action: l.retry, onAction: _load)
          : p == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(padding: pagePadding(context, top: 0, bottom: 24), children: [
                  Text('${widget.user.email}\n${l.registeredOn(formatDate(widget.user.createdAt))}',
                      style: context.text.bodyMedium),
                  SectionTitle(l.role),
                  Wrap(spacing: 6, children: [
                    for (final r in UserRole.values)
                      ChoiceChip(
                        label: Text(roleLabel(l, r)),
                        labelStyle: TextStyle(color: r == p.role ? c.surface : c.ink),
                        selected: r == p.role,
                        onSelected: _busy ? null : (_) => _setRole(r),
                      ),
                  ]),
                  SectionTitle(l.status),
                  Panel(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.blocked ? l.statusBlocked : l.statusActive,
                          style: context.text.titleMedium
                              ?.copyWith(color: p.blocked ? c.error : c.ink)),
                      if (p.blocked)
                        Text(p.blockReason ?? '', style: context.text.bodyMedium),
                      if (!_isMe) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _busy ? null : (p.blocked ? _unblock : _block),
                          child: Text(p.blocked ? l.unblock : l.block),
                        ),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                      onPressed: _busy ? null : _edit, child: Text(l.editProfile)),
                  if (!_isMe) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : _delete,
                      child: Text(l.deleteUser, style: TextStyle(color: c.error)),
                    ),
                  ],
                ]),
    );
  }
}
