// Messages from the server, e.g. a moderator's decision (FP-32).
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../common/locale_controller.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../data/local_store.dart';
import '../l10n/app_localizations.dart';
import '../reminders/notifications.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';

final _approved = RegExp(r'^Jūsu pievienotais produkts "(.*)" ir apstiprināts\.$', dotAll: true);
final _rejected =
    RegExp(r'^Jūsu pievienotais produkts "(.*)" ir noraidīts\. Iemesls: (.*)$', dotAll: true);

/// The server writes in Latvian; known messages are shown in the app's language.
String notificationText(AppLocalizations l, String text) {
  if (_approved.firstMatch(text) case final m?) return l.notifApproved(m[1]!);
  if (_rejected.firstMatch(text) case final m?) return l.notifRejected(m[1]!, m[2]!);
  return text;
}

/// Shown as a mark on the profile tab.
final unreadMessages = ValueNotifier(0);

/// After a sync: counts unread messages and shows new ones on the phone.
Future<void> checkMessages(AppData data, [NotificationsRepository? repository]) async {
  const seen = 'message_shown';
  final unread = await (repository ?? NotificationsRepository()).unread();
  unreadMessages.value = unread.length;
  if (unread.isEmpty) return;
  // The newest comes first; several at once are one notification.
  final newest = unread.first;
  if (data.setting(seen) == newest['id']) return;
  await data.setSetting(seen, newest['id'] as String);
  final l = lookupAppLocalizations(appLocale.value);
  await notifications.showMessage(notificationText(l, newest['text'] as String), l.notificationsTitle);
}

class NotificationsRepository {
  NotificationsRepository([this._client]);
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;
  static const _limit = Duration(seconds: 15);

  Future<List<Rec>> load() => _db
      .from('notifications')
      .select()
      .order('created_at', ascending: false)
      .limit(100)
      .timeout(_limit);

  Future<List<Rec>> unread() => _db
      .from('notifications')
      .select()
      .eq('is_read', false)
      .order('created_at', ascending: false)
      .limit(20)
      .timeout(_limit);

  Future<void> markRead() =>
      _db.from('notifications').update({'is_read': true}).eq('is_read', false).timeout(_limit);

  Future<void> delete(String id) =>
      _db.from('notifications').delete().eq('id', id).timeout(_limit);
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.repository});
  final NotificationsRepository repository;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Rec>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.load();
      if (!mounted) return;
      setState(() {
        _items = items;
        _failed = false;
      });
      if (items.any((n) => n['is_read'] == false)) await widget.repository.markRead();
      unreadMessages.value = 0;
    } catch (_) {
      if (mounted && _items == null) setState(() => _failed = true);
    }
  }

  Future<void> _delete(Rec n) async {
    setState(() => _items!.remove(n));
    try {
      await widget.repository.delete(n['id'] as String);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, serverError(context.l10n, e));
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: _failed
          ? EmptyState(text: l.msgNeedsInternet, action: l.retry, onAction: _load)
          : items == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
                  if (items.isEmpty) EmptyState(text: l.notificationsNone),
                  for (final n in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Panel(
                        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(notificationText(l, n['text'] as String),
                                  style: n['is_read'] == true
                                      ? context.text.bodyLarge
                                      : context.text.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                  formatDate(DateTime.parse(n['created_at'] as String).toLocal()),
                                  style: context.text.bodySmall),
                            ]),
                          ),
                          IconButton(
                              tooltip: l.delete,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _delete(n)),
                        ]),
                      ),
                    ),
                ]),
    );
  }
}
