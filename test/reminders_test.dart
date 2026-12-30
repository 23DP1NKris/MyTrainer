import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/local_store.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/l10n/app_localizations.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/reminders/notifications.dart';
import 'package:mytrainer/profile/notifications_page.dart';
import 'package:mytrainer/reminders/reminder_card.dart';
import 'package:mytrainer/reminders/reminders.dart';
import 'package:mytrainer/reminders/reminders_page.dart';

import 'support/render.dart';
import 'support/sample.dart';

class _Denied extends Notifications {
  @override
  Future<bool> askPermission() async => false;
}

class _Phone extends Notifications {
  bool on = false;
  final shown = <String>[];

  @override
  Future<bool?> get allowed async => on;
  @override
  Future<bool> askPermission() async => on = true;
  @override
  Future<void> showTest(String text, String channel) async => shown.add(text);
  @override
  Future<void> showMessage(String text, String channel) async => shown.add(text);
}

class _Inbox extends NotificationsRepository {
  List<Rec> items = [
    {'id': 'b', 'text': 'Jūsu pievienotais produkts "Kefīrs" ir apstiprināts.', 'is_read': false},
    {'id': 'a', 'text': 'Vecāks', 'is_read': false},
  ];
  @override
  Future<List<Rec>> unread() async => items;
}

const all = {1, 2, 3, 4, 5, 6, 7};

// The sample "now" is Thursday 17.12.2026 15:20.
void main() {
  setUpAll(loadFonts);
  final l = lookupAppLocalizations(const Locale('lv'));
  List<PlannedNotification> plan(AppData d) => d.planNotifications(l, workoutsPerWeek: 4);

  Future<AppData> withGoal() async {
    final d = await emptyData();
    await d.put(T.goals, [
      {'id': 'g', 'valid_from': '2026-01-01', 'kcal': 2200, 'protein_g': 1, 'carbs_g': 1, 'fat_g': 1, 'water_ml': 2500}
    ]);
    return d;
  }

  test('water repeats until 22:00 and shows the progress (IZ-07)', () async {
    final d = await withGoal();
    await d.saveReminder(const Reminder(
        id: 'r', type: ReminderType.water, minutes: 600, weekdays: all, intervalHours: 2));
    await d.addWater(1250, d.today);
    final today = plan(d).where((p) => p.at.day == 17).toList();
    expect(today.map((p) => p.at.hour), [16, 18, 20, 22]);
    expect(today.first.text, 'Laiks padzerties ūdeni! Šodien izdzerti 1 250 no 2 500 ml.');
  });

  test('left out today once the goal is reached (FP-53)', () async {
    final d = await withGoal();
    await d.saveReminder(const Reminder(
        id: 'r', type: ReminderType.water, minutes: 600, weekdays: all, intervalHours: 2));
    await d.addWater(1500, d.today);
    await d.addWater(1000, d.today);
    expect(plan(d).first.at, DateTime(2026, 12, 18, 10));
  });

  test('food reminder is left out within 3 hours of an entry', () async {
    final d = await withGoal();
    for (final (id, h) in [('a', 17), ('b', 19)]) {
      await d.saveReminder(
          Reminder(id: id, type: ReminderType.nutrition, minutes: h * 60, weekdays: all));
    }
    await d.saveProductEntry(
        product: banana, amount: 100, portions: false, meal: Meal.snack, day: d.today);
    expect(plan(d).first.at, DateTime(2026, 12, 17, 19));
  });

  test('workout reminder: chosen days, skipped after a workout, off when disabled', () async {
    final d = await withGoal();
    const r = Reminder(id: 'w', type: ReminderType.workout, minutes: 1110, weekdays: {4, 6});
    await d.saveReminder(r);
    expect(plan(d).map((p) => p.at.day), [17, 19, 24, 26]);
    await d.put(T.workouts, [
      {
        'id': 'x',
        'started_at': DateTime(2026, 12, 17, 9).toUtc().toIso8601String(),
        'ended_at': DateTime(2026, 12, 17, 10).toUtc().toIso8601String()
      }
    ]);
    final p = plan(d);
    expect(p.first.at.day, 19);
    expect(p.first.text, contains('1 no 4'));
    expect(p[1].text, contains('0 no 4'));
    await d.saveReminder(const Reminder(
        id: 'w', type: ReminderType.workout, minutes: 1110, weekdays: {4, 6}, enabled: false));
    expect(plan(d), isEmpty);
  });

  test('never more alarms than Android allows, each with its own number', () async {
    final d = await withGoal();
    for (var i = 0; i < 10; i++) {
      await d.saveReminder(Reminder(
          id: '$i', type: ReminderType.water, minutes: 300 + i, weekdays: all, intervalHours: 1));
    }
    final p = plan(d);
    expect(p, hasLength(400));
    expect(p.map((x) => x.id).toSet(), hasLength(400));
  });

  test('suggested reminders follow the planned workouts and pass the limit', () {
    var n = 0;
    final r = suggestedReminders(() => '${n++}', 4);
    expect(r, hasLength(lessThanOrEqualTo(maxReminders)));
    expect(r.map((x) => x.id).toSet(), hasLength(r.length));
    expect(r.singleWhere((x) => x.type == ReminderType.workout).weekdays, {1, 2, 4, 5});
    expect(r.first.times, [600, 780, 960, 1140, 1320]);
    for (var w = 1; w <= 7; w++) {
      final days = suggestedReminders(() => '', w).singleWhere((x) => x.type == ReminderType.workout);
      expect(days.weekdays, hasLength(w));
    }
  });

  test("a moderator's decision is shown on the phone once", () async {
    final phone = _Phone();
    notifications = phone;
    addTearDown(() => notifications = Notifications());
    final d = await emptyData();
    final inbox = _Inbox();
    await checkMessages(d, inbox);
    await checkMessages(d, inbox);
    expect(phone.shown, hasLength(1));
    expect(phone.shown.single, contains('Kefīrs'));
    expect(unreadMessages.value, 2);
    inbox.items = [];
    await checkMessages(d, inbox);
    expect(unreadMessages.value, 0);
  });

  testWidgets('the card asks for permission and adds reminders', (tester) async {
    final phone = _Phone();
    notifications = phone;
    addTearDown(() => notifications = Notifications());
    final d = await withGoal();
    await show(tester, 'reminder_card', app(const Scaffold(body: ReminderCard()), d));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(d.reminders(), hasLength(4));
    expect(find.byType(FilledButton), findsNothing);
    // Reminders are set but the phone blocks them.
    phone.on = false;
    await show(tester, 'reminder_card_blocked', app(ReminderCard(key: UniqueKey()), d));
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('the test button shows a notification', (tester) async {
    final phone = _Phone();
    notifications = phone;
    addTearDown(() => notifications = Notifications());
    await show(tester, 'reminders_empty', app(const RemindersPage(), await withGoal()));
    await tester.tap(find.text(l.notifTest));
    await tester.pumpAndSettle();
    expect(phone.shown, [l.notifTestText]);
  });

  testWidgets('list and form', (tester) async {
    final d = await withGoal();
    await d.saveReminder(const Reminder(
        id: 'r', type: ReminderType.water, minutes: 600, weekdays: all, intervalHours: 2));
    await d.saveReminder(
        const Reminder(id: 'w', type: ReminderType.workout, minutes: 1110, weekdays: {1, 3, 5}));
    await show(tester, 'reminders_lv', app(const RemindersPage(), d));
    expect(find.text('18:30'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(d.reminders().first.enabled, isFalse);
  });

  testWidgets('a weekday is required; notifications off shows PZ-05', (tester) async {
    notifications = _Denied();
    final d = await withGoal();
    await show(tester, 'reminder_form', app(const ReminderFormPage(), d),
        size: const Size(360, 760), textScale: 1.3);
    await tester.scrollUntilVisible(find.byType(FilledButton), 200);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('jāizvēlas vismaz viena diena'), findsOneWidget);
    await tester.tap(find.text('Katru dienu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(FilledButton), 200);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Paziņojumi ir izslēgti'), findsOneWidget);
    expect(d.reminders(), hasLength(1));
  });
}
