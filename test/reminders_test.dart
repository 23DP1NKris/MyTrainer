import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/l10n/app_localizations.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/reminders/notifications.dart';
import 'package:mytrainer/reminders/reminders.dart';
import 'package:mytrainer/reminders/reminders_page.dart';

import 'support/render.dart';
import 'support/sample.dart';

class _Denied extends Notifications {
  @override
  Future<bool> askPermission() async => false;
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
