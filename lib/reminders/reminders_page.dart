// The list of reminders and the form for one of them (7.1.–7.5.).
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'notifications.dart';
import 'reminder_card.dart';
import 'reminders.dart';

String reminderLabel(AppLocalizations l, ReminderType t) => switch (t) {
      ReminderType.workout => l.remWorkout,
      ReminderType.nutrition => l.remNutrition,
      ReminderType.water => l.remWater,
    };

String weekdaysText(AppLocalizations l, Set<int> days) {
  if (days.length == 7) return l.everyDay;
  final names = l.weekdaysShort.split(',');
  return [for (var d = 1; d <= 7; d++) if (days.contains(d)) names[d - 1]].join(', ');
}

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  void _open(BuildContext context, [Reminder? r]) {
    if (r == null && context.dataNow.reminders().length >= maxReminders) {
      showSnack(context, context.l10n.remindersFull);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReminderFormPage(reminder: r)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = context.data;
    final all = data.reminders();
    return Scaffold(
      appBar: AppBar(title: Text(l.reminders)),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
        NotificationsAllowed(
          builder: (context, allowed, refresh) => allowed != false || all.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.notifBlocked, style: context.text.bodyLarge),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () async {
                          await askForNotifications(context);
                          refresh();
                        },
                        child: Text(l.notifAllow),
                      ),
                    ]),
                  ),
                ),
        ),
        if (all.isEmpty)
          EmptyState(
            text: l.remindersNone,
            action: l.remindersSuggested,
            onAction: () async {
              await addSuggestedReminders(context);
              if (context.mounted) await askForNotifications(context);
            },
          ),
        for (final r in all)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              onTap: () => _open(context, r),
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(timeText(r.minutes),
                        style: numberStyle(34,
                            color: r.enabled ? context.colors.ink : context.colors.muted)),
                    Text(reminderLabel(l, r.type), style: context.text.titleSmall),
                    Text(
                        [
                          weekdaysText(l, r.weekdays),
                          if (r.intervalHours != null) l.everyHours(r.intervalHours!),
                        ].join(' · '),
                        style: context.text.bodySmall),
                  ]),
                ),
                Semantics(
                  label: '${reminderLabel(l, r.type)} ${timeText(r.minutes)}',
                  child: Switch(
                    value: r.enabled,
                    onChanged: (v) => data.saveReminder(Reminder(
                        id: r.id,
                        type: r.type,
                        minutes: r.minutes,
                        weekdays: r.weekdays,
                        intervalHours: r.intervalHours,
                        enabled: v)),
                  ),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () async {
              if (await askForNotifications(context)) {
                await notifications.showTest(l.notifTestText, l.reminders);
              }
            },
            child: Text(l.notifTest),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          child: Text(l.notifAutostart, style: context.text.bodySmall),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: openAppSettings, child: Text(l.openSettings)),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        minimum: rowPadding(context, top: 8, bottom: 16),
        child: FilledButton(onPressed: () => _open(context), child: Text(l.newReminder)),
      ),
    );
  }
}

class ReminderFormPage extends StatefulWidget {
  const ReminderFormPage({super.key, this.reminder});
  final Reminder? reminder;

  @override
  State<ReminderFormPage> createState() => _ReminderFormPageState();
}

class _ReminderFormPageState extends State<ReminderFormPage> {
  late ReminderType _type = widget.reminder?.type ?? ReminderType.workout;
  late int _minutes = widget.reminder?.minutes ?? 18 * 60;
  late final Set<int> _days = {...?widget.reminder?.weekdays};
  late int _interval = widget.reminder?.intervalHours ?? 2;
  bool _dayError = false;

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60),
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (t != null) setState(() => _minutes = t.hour * 60 + t.minute);
  }

  Future<void> _save() async {
    if (_days.isEmpty) {
      setState(() => _dayError = true);
      return;
    }
    final data = context.dataNow;
    final nav = Navigator.of(context);
    await data.saveReminder(Reminder(
      id: widget.reminder?.id ?? data.newId(),
      type: _type,
      minutes: _minutes,
      weekdays: _days,
      intervalHours: _type == ReminderType.water ? _interval : null,
      enabled: widget.reminder?.enabled ?? true,
    ));
    // FP-54: the reminder is saved either way.
    if (mounted) await askForNotifications(context);
    if (mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final names = l.weekdaysShort.split(',');
    Widget chip(String label, bool on, VoidCallback tap) => ChoiceChip(
          label: Text(label),
          labelStyle: TextStyle(color: on ? c.surface : c.ink),
          selected: on,
          onSelected: (_) => setState(tap),
        );
    final old = widget.reminder;
    return Scaffold(
      appBar: AppBar(title: Text(old == null ? l.newReminder : l.editReminder)),
      body: ListView(padding: pagePadding(context, top: 0, bottom: 24), children: [
        SectionTitle(l.reminderType),
        Wrap(spacing: 6, children: [
          for (final t in ReminderType.values)
            chip(reminderLabel(l, t), t == _type, () => _type = t),
        ]),
        SectionTitle(_type == ReminderType.water ? l.reminderFirstTime : l.reminderTime),
        Panel(
          onTap: _pickTime,
          child: Row(children: [
            Expanded(child: Text(timeText(_minutes), style: numberStyle(52, color: c.ink))),
            Icon(Icons.edit_outlined, color: c.muted),
          ]),
        ),
        SectionTitle(l.weekdays,
            trailing: TextButton(
                onPressed: () => setState(() {
                      _days.addAll([1, 2, 3, 4, 5, 6, 7]);
                      _dayError = false;
                    }),
                child: Text(l.everyDay))),
        Row(children: [
          for (var d = 1; d <= 7; d++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Semantics(
                  selected: _days.contains(d),
                  button: true,
                  child: Material(
                    color: _days.contains(d) ? c.ink : c.surface,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() {
                        _days.contains(d) ? _days.remove(d) : _days.add(d);
                        _dayError = false;
                      }),
                      child: SizedBox(
                        height: 52,
                        child: Center(
                          child: Text(names[d - 1],
                              maxLines: 1,
                              style: numberStyle(18,
                                  color: _days.contains(d) ? c.surface : c.ink)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
        if (_dayError)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(l.errField(l.weekdays, l.ruleWeekday),
                style: context.text.bodySmall?.copyWith(color: c.error)),
          ),
        if (_type == ReminderType.water) ...[
          SectionTitle(l.interval),
          Wrap(spacing: 6, children: [
            for (var h = 1; h <= 4; h++)
              chip(l.hoursShort(h), h == _interval, () => _interval = h),
          ]),
        ],
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: Text(l.save)),
        if (old != null)
          TextButton(
            onPressed: () {
              context.dataNow.delete(T.reminders, old.id);
              Navigator.pop(context);
            },
            child: Text(l.deleteReminder, style: TextStyle(color: c.error)),
          ),
      ]),
    );
  }
}
