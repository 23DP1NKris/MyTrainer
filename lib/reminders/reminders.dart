// Reminders (FP-51 – FP-54, IZ-07). The phone can't check a goal while the app
// is closed, so exact notifications are planned two weeks ahead and planned
// again after every change of the data; today's are left out once the goal is
// reached.
import 'dart:async';

import '../common/locale_controller.dart';
import '../data/app_data.dart';
import '../data/local_store.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import '../nutrition/nutrition.dart';
import '../profile/profile.dart';
import '../training/training.dart';
import 'notifications.dart';

enum ReminderType {
  workout,
  nutrition,
  water;

  static ReminderType of(Object? v) => values.byName(v as String);
}

class Reminder {
  const Reminder({
    required this.id,
    required this.type,
    required this.minutes,
    required this.weekdays,
    this.intervalHours,
    this.enabled = true,
  });

  final String id;
  final ReminderType type;

  /// Minutes after midnight.
  final int minutes;

  /// 1 = Monday.
  final Set<int> weekdays;
  final int? intervalHours;
  final bool enabled;

  factory Reminder.fromRow(Rec r) {
    final t = (r['remind_at'] as String).split(':');
    return Reminder(
      id: r['id'] as String,
      type: ReminderType.of(r['type']),
      minutes: int.parse(t[0]) * 60 + int.parse(t[1]),
      weekdays: {for (final d in r['weekdays'] as List) (d as num).toInt()},
      intervalHours: (r['interval_hours'] as num?)?.toInt(),
      enabled: r['enabled'] as bool,
    );
  }

  Rec toRow() => {
        'id': id,
        'type': type.name,
        'remind_at': '${timeText(minutes)}:00',
        'weekdays': weekdays.toList()..sort(),
        'interval_hours': type == ReminderType.water ? intervalHours ?? 2 : null,
        'enabled': enabled,
      };

  /// Water repeats until 22:00 (7.4.).
  List<int> get times => [
        minutes,
        if (type == ReminderType.water)
          for (var m = minutes + (intervalHours ?? 2) * 60; m <= 22 * 60; m += (intervalHours ?? 2) * 60) m,
      ];
}

String timeText(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

const maxReminders = 10;

/// Smaller numbers belong to the app's other notifications.
const firstReminderId = 100;

/// A start for users without reminders: two meals, water every three hours and
/// as many training days as planned.
List<Reminder> suggestedReminders(String Function() newId, int workoutsPerWeek) {
  const everyDay = {1, 2, 3, 4, 5, 6, 7};
  const days = [
    {3}, {1, 4}, {1, 3, 5}, {1, 2, 4, 5}, {1, 2, 3, 4, 5}, {1, 2, 3, 4, 5, 6}, everyDay, //
  ];
  Reminder r(ReminderType type, int hour, Set<int> weekdays, [int? interval]) => Reminder(
      id: newId(), type: type, minutes: hour * 60, weekdays: weekdays, intervalHours: interval);
  return [
    r(ReminderType.water, 10, everyDay, 3),
    r(ReminderType.nutrition, 13, everyDay),
    r(ReminderType.workout, 18, days[(workoutsPerWeek - 1).clamp(0, 6)]),
    r(ReminderType.nutrition, 20, everyDay),
  ];
}

class PlannedNotification {
  const PlannedNotification(this.at, this.type, this.text);
  final DateTime at;
  final ReminderType type;
  final String text;

  /// The same moment and kind always get the same number.
  int get id => firstReminderId + (at.millisecondsSinceEpoch ~/ 60000 * 3 + type.index) % 0x3fffffff;
}

extension Reminders on AppData {
  List<Reminder> reminders() => rows(T.reminders).map(Reminder.fromRow).toList()
    ..sort((a, b) => a.minutes.compareTo(b.minutes));

  Future<void> saveReminder(Reminder r) => put(T.reminders, [r.toRow()]);

  List<PlannedNotification> planNotifications(AppLocalizations l, {required int workoutsPerWeek}) {
    const horizon = 14;
    // Android allows an app 500 alarms.
    const limit = 400;
    final start = now();
    final day0 = today;
    final goals = goalsOn(day0);
    final waterNow = summary(day0).waterMl;
    final kcalNow = summary(day0).eaten.kcal;
    final trainedToday = workoutHistory().any((w) => dayOnly(startOf(w)) == day0);
    final doneThisWeek = workoutsInWeek(day0);
    final lastFood = rows(T.food)
        .where((r) => r['entry_date'] == dbDate(day0))
        .map((r) => DateTime.parse(r['created_at'] as String).toLocal())
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    String n(num v) {
      final s = v.round().toString();
      return s.length > 3 ? '${s.substring(0, s.length - 3)} ${s.substring(s.length - 3)}' : s;
    }

    final planned = <int, PlannedNotification>{};
    for (final r in reminders().where((r) => r.enabled)) {
      for (var i = 0; i < horizon; i++) {
        final day = addDays(day0, i);
        if (!r.weekdays.contains(day.weekday)) continue;
        final isToday = i == 0;
        for (final m in r.times) {
          final at = DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
          if (!at.isAfter(start)) continue;
          final String text;
          switch (r.type) {
            case ReminderType.workout:
              if (isToday && trainedToday) continue;
              final sameWeek = i <= 7 - day0.weekday;
              text = l.notifWorkout(sameWeek ? doneThisWeek : 0, workoutsPerWeek);
            case ReminderType.nutrition:
              if (lastFood != null && at.difference(lastFood) < const Duration(hours: 3)) continue;
              final kcal = n(isToday ? kcalNow : 0);
              text = goals == null
                  ? l.notifNutritionNoGoal(kcal)
                  : l.notifNutrition(kcal, n(goals.kcal));
            case ReminderType.water:
              if (isToday && goals != null && waterNow >= goals.waterMl) continue;
              final ml = n(isToday ? waterNow : 0);
              text = goals == null ? l.notifWaterNoGoal(ml) : l.notifWater(ml, n(goals.waterMl));
          }
          final p = PlannedNotification(at, r.type, text);
          planned[p.id] = p;
        }
      }
    }
    final all = planned.values.toList()..sort((a, b) => a.at.compareTo(b.at));
    return all.take(limit).toList();
  }
}

/// Keeps the phone's scheduled notifications equal to the plan.
class ReminderScheduler {
  ReminderScheduler(this.data, this.workoutsPerWeek) {
    data.addListener(_later);
    appLocale.addListener(_later);
    _later();
  }

  final AppData data;
  final int Function() workoutsPerWeek;
  Timer? _timer;
  bool _stopped = false;

  // Several changes in a row (a sync, a finished workout) are handled once.
  void _later() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 1), () => unawaited(_apply()));
  }

  Future<void> _apply() async {
    if (_stopped) return;
    final l = lookupAppLocalizations(appLocale.value);
    await notifications.replaceReminders(
        data.planNotifications(l, workoutsPerWeek: workoutsPerWeek()), l.reminders);
  }

  /// On signing out the previous user's reminders must not appear.
  void stop() {
    _stopped = true;
    _timer?.cancel();
    data.removeListener(_later);
    appLocale.removeListener(_later);
    unawaited(notifications.replaceReminders(const [], ''));
  }
}
