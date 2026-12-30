// Offers reminders on the first screen, and tells when the phone doesn't show
// the ones that are set.
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'notifications.dart';
import 'reminders.dart';

/// Asks for permission; PZ-05 opens the settings when the phone refuses (FP-54).
Future<bool> askForNotifications(BuildContext context) async {
  final l = context.l10n;
  final allowed = await notifications.askPermission();
  if (allowed || !context.mounted) return allowed;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(l.msgNotificationsOff),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close)),
        FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: Text(l.openSettings)),
      ],
    ),
  );
  return false;
}

Future<void> addSuggestedReminders(BuildContext context) async {
  final data = context.dataNow;
  final plan = context.profileNow.data?.profile.workoutsPerWeek ?? 3;
  for (final r in suggestedReminders(data.newId, plan)) {
    await data.saveReminder(r);
  }
}

/// Rebuilds with whether the phone shows notifications, also after the user
/// returns from the settings. Null while unknown or not supported.
class NotificationsAllowed extends StatefulWidget {
  const NotificationsAllowed({super.key, required this.builder});
  final Widget Function(BuildContext context, bool? allowed, VoidCallback refresh) builder;

  @override
  State<NotificationsAllowed> createState() => _NotificationsAllowedState();
}

class _NotificationsAllowedState extends State<NotificationsAllowed> {
  late final _life = AppLifecycleListener(onResume: _refresh);
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    _life;
    _refresh();
  }

  Future<void> _refresh() async {
    final allowed = await notifications.allowed;
    if (mounted && allowed != _allowed) setState(() => _allowed = allowed);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _allowed, _refresh);
}

class ReminderCard extends StatelessWidget {
  const ReminderCard({super.key});
  static const _hidden = 'reminder_card_hidden';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final all = data.reminders();
    final blocked = all.any((r) => r.enabled);
    return NotificationsAllowed(builder: (context, allowed, refresh) {
      final hidden = data.setting(_hidden) != null ||
          allowed == null ||
          (blocked ? allowed : all.isNotEmpty);
      if (hidden) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Panel(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(blocked ? l.notifBlocked : l.notifOffer, style: context.text.bodyLarge),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              FilledButton(
                onPressed: () async {
                  final ok = await askForNotifications(context);
                  if (ok && !blocked && context.mounted) await addSuggestedReminders(context);
                  refresh();
                },
                child: Text(blocked ? l.notifAllow : l.notifTurnOn),
              ),
              TextButton(
                  onPressed: () => data.setSetting(_hidden, '1'), child: Text(l.notifNotNow)),
            ]),
          ]),
        ),
      );
    });
  }
}
