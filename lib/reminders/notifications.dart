// Notifications shown by the phone itself: rest timer and reminders. They
// work without internet and with the app closed.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminders.dart';

/// Replaced in tests.
Notifications notifications = Notifications();

class Notifications {
  static const _restId = 1;
  static const _testId = 2;
  static const _messageId = 3;

  /// What a tap on a moderator's decision opens.
  static const messages = 'messages';

  final _plugin = FlutterLocalNotificationsPlugin();

  /// What the user tapped: the name of a [ReminderType] or [messages]. The app
  /// opens its section (IZ-07).
  final opened = ValueNotifier<String?>(null);

  void _open(String? payload) => opened.value = payload ?? opened.value;

  Future<bool>? _ready;

  /// False where notifications aren't available (tests, unsupported systems).
  Future<bool> _init() => _ready ??= () async {
        if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
        try {
          tzdata.initializeTimeZones();
          tz.setLocalLocation(
              tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
          await _plugin.initialize(
              settings: const InitializationSettings(
                  android: AndroidInitializationSettings('ic_notification')),
              onDidReceiveNotificationResponse: (r) => _open(r.payload));
          final launch = await _plugin.getNotificationAppLaunchDetails();
          if (launch?.didNotificationLaunchApp ?? false) {
            _open(launch!.notificationResponse?.payload);
          }
          return true;
        } on MissingPluginException {
          return false;
        } on PlatformException {
          return false;
        } on tz.LocationNotFoundException {
          return true; // Times are then given in UTC, which is the same moment.
        }
      }();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Asks for permission when the system needs it (Android 13+).
  Future<bool> askPermission() async =>
      await _init() && (await _android?.requestNotificationsPermission() ?? false);

  /// Null where the app can't show notifications at all.
  Future<bool?> get allowed async =>
      await _init() ? await _android?.areNotificationsEnabled() ?? false : null;

  Future<void> _show(int id, String text, String channelId, String channel, [String? payload]) async {
    if (!await _init()) return;
    try {
      await _plugin.show(
        id: id,
        title: 'MyTrainer',
        body: text,
        payload: payload,
        notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(channelId, channel,
                importance: Importance.high, priority: Priority.high)),
      );
    } on PlatformException catch (e) {
      debugPrint('Notification not shown: ${e.code}');
    }
  }

  Future<void> showTest(String text, String channel) =>
      _show(_testId, text, 'reminders', channel);

  Future<void> showMessage(String text, String channel) =>
      _show(_messageId, text, 'messages', channel, messages);

  Future<void> scheduleRest(DateTime at, String title, String text, String channel) => schedule(
      _restId,
      at,
      title,
      text,
      AndroidNotificationDetails('rest', channel,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm));

  Future<void> cancelRest() => cancel(_restId);

  Future<void> schedule(int id, DateTime at, String title, String text,
      AndroidNotificationDetails details, [String? payload]) async {
    if (!await _init()) return;
    // Exact only if the user has allowed it; otherwise the system may shift it.
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    try {
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        title: title,
        body: text,
        payload: payload,
        notificationDetails: NotificationDetails(android: details),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on ArgumentError {
      // The moment has already passed.
    } on PlatformException catch (e) {
      debugPrint('Notification not scheduled: ${e.code}');
    }
  }

  Future<void> cancel(int id) async {
    if (await _init()) await _plugin.cancel(id: id);
  }

  /// What is scheduled now, by number.
  Map<int, String>? _scheduled;
  Future<void> _queue = Future.value();

  Future<void> replaceReminders(List<PlannedNotification> plan, String channel) =>
      _queue = _queue.then((_) => _replace(plan, channel)).catchError((Object e) {
        debugPrint('Reminders not updated: $e');
      });

  Future<void> _replace(List<PlannedNotification> plan, String channel) async {
    if (!await _init()) return;
    final before = _scheduled ??= {
      for (final p in await _plugin.pendingNotificationRequests())
        if (p.id >= firstReminderId) p.id: p.body ?? '',
    };
    final wanted = {for (final p in plan) p.id: p};
    for (final id in before.keys.toList()) {
      if (!wanted.containsKey(id)) {
        await _plugin.cancel(id: id);
        before.remove(id);
      }
    }
    final details = AndroidNotificationDetails('reminders', channel,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder);
    for (final p in plan) {
      if (before[p.id] == p.text) continue;
      await schedule(p.id, p.at, 'MyTrainer', p.text, details, p.type.name);
      before[p.id] = p.text;
    }
  }
}
