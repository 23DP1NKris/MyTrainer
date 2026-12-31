// The user's profile: personal data, nutrition goals, language and
// account actions (FP-11, FP-13, FP-14).
import 'package:flutter/material.dart';

import '../auth/intro_page.dart';
import '../admin/admin_page.dart';
import '../common/app_scope.dart';
import '../common/locale_controller.dart';
import '../common/messages.dart';
import '../moderation/moderation_page.dart';
import '../reminders/reminders.dart';
import '../reminders/reminders_page.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'change_password_page.dart';
import 'goals_page.dart';
import 'notifications_page.dart';
import 'nutrition_calculator.dart';
import '../premium/premium_page.dart';
import '../premium/subscription_page.dart';
import 'privacy_page.dart';
import 'sources_page.dart';
import 'profile.dart';
import 'profile_controller.dart';
import 'profile_form_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.controller});
  final ProfileController controller;

  Future<void> _deleteAccount(BuildContext context) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteAccountConfirm),
        content: Text(l.deleteAccountWarning),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await controller.repository.deleteAccount();
    } catch (e) {
      if (context.mounted) showSnack(context, serverError(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final data = controller.data!;
        final p = data.profile;
        final g = data.goals;
        final reminders = context.data.reminders().where((r) => r.enabled).length;
        final roleName = switch (p.role) {
          UserRole.user => null,
          UserRole.moderator => l.roleModerator,
          UserRole.admin => l.roleAdmin,
        };
        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: pagePadding(context, top: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(p.username ?? l.notSet, style: context.text.headlineMedium),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 2),
                  child: Text([data.email, ?roleName].join(' · '), style: context.text.bodySmall),
                ),
                const SizedBox(height: 14),
                Panel(
                  onTap: () => open(data.premium ? const SubscriptionPage() : const PremiumPage()),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('MyTrainer Premium', style: context.text.titleMedium),
                        Text(
                            data.premium
                                ? l.premiumUntil(formatDate(data.premiumUntil!.toLocal()))
                                : l.premiumTeaser,
                            style: context.text.bodySmall),
                      ]),
                    ),
                    Icon(Icons.chevron_right, color: c.muted),
                  ]),
                ),
                SectionTitle(l.nutritionGoals,
                    trailing: TextButton(
                        onPressed: () => open(const GoalsPage()), child: Text(l.edit))),
                Panel(
                  onTap: () => open(const GoalsPage()),
                  child: g == null
                      ? Text(l.nutritionGoalsNone, style: context.text.bodyMedium)
                      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${fmt(context, g.kcal)} ${l.unitKcal}',
                              style: numberStyle(38, color: c.ink)),
                          const SizedBox(height: 12),
                          Wrap(spacing: 22, runSpacing: 12, children: [
                            for (final (label, value, color) in [
                              (l.protein, '${g.proteinG} ${l.unitG}', c.protein),
                              (l.carbs, '${g.carbsG} ${l.unitG}', c.carbs),
                              (l.fat, '${g.fatG} ${l.unitG}', c.fat),
                              (l.water, '${fmt(context, g.waterMl)} ${l.unitMl}', c.water),
                            ])
                              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(value, style: numberStyle(20, color: c.ink)),
                                const SizedBox(height: 3),
                                Container(width: 28, height: 4, color: color),
                                const SizedBox(height: 3),
                                Text(label, style: context.text.bodySmall),
                              ]),
                          ]),
                        ]),
                ),
                SectionTitle(l.personalData,
                    trailing: TextButton(
                        onPressed: () => open(ProfileFormPage(controller: controller)),
                        child: Text(l.edit))),
                _Group([
                  _Value(l.gender, p.gender == null ? l.notSet : genderLabel(l, p.gender!)),
                  _Value(
                      l.birthDate,
                      p.birthDate == null
                          ? l.notSet
                          : '${formatDate(p.birthDate!)} · '
                              '${l.ageYears(ageOn(p.birthDate!, DateTime.now()))}'),
                  _Value(l.height, p.heightCm == null ? l.notSet : '${p.heightCm} ${l.unitCm}'),
                  _Value(
                      l.weight,
                      data.weightKg == null
                          ? l.notSet
                          : '${formatWeight(context, data.weightKg!)} ${l.unitKg}'),
                  _Value(l.activityLevel,
                      p.activityLevel == null ? l.notSet : activityLabel(l, p.activityLevel!)),
                  _Value(l.weightGoal,
                      p.weightGoal == null ? l.notSet : goalLabel(l, p.weightGoal!)),
                  _Value(l.workoutsPerWeek, p.workoutsPerWeek?.toString() ?? l.notSet),
                  _Value(l.leaderboardConsent, p.leaderboardConsent ? l.yes : l.no),
                ]),
                if (p.role != UserRole.user) ...[
                  const SizedBox(height: 24),
                  _Group([
                    if (p.role == UserRole.moderator)
                      _Link(l.moderation, () => open(ModerationPage())),
                    if (p.role == UserRole.admin)
                      _Link(l.administration, () => open(AdminPage())),
                  ]),
                ],
                SectionTitle(l.settings),
                _Group([
                  _Link(l.reminders, () => open(const RemindersPage()),
                      value: reminders == 0 ? null : '$reminders'),
                  ValueListenableBuilder(
                    valueListenable: unreadMessages,
                    builder: (context, n, _) => _Link(l.notificationsTitle,
                        () => open(NotificationsPage(repository: NotificationsRepository())),
                        value: n == 0 ? null : '$n'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                    child: Row(children: [
                      Expanded(child: Text(l.language, style: context.text.bodyLarge)),
                      ValueListenableBuilder<Locale>(
                        valueListenable: appLocale,
                        builder: (context, locale, _) => SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: 'lv', label: Text('LV')),
                            ButtonSegment(value: 'en', label: Text('EN')),
                            ButtonSegment(value: 'ru', label: Text('RU')),
                          ],
                          selected: {locale.languageCode},
                          onSelectionChanged: (s) => appLocale.set(Locale(s.first)),
                        ),
                      ),
                    ]),
                  ),
                ]),
                SectionTitle(l.account),
                _Group([
                  _Link(l.subManage, () => open(const SubscriptionPage())),
                  _Link(l.changePassword,
                      () => open(ChangePasswordPage(repository: controller.repository))),
                  _Link(
                      l.introTitle,
                      () => open(
                          Builder(builder: (c) => IntroPage(onDone: () => Navigator.pop(c))))),
                  _Link(l.privacyTitle, () => open(const PrivacyPage())),
                  _Link(l.sourcesTitle, () => open(const SourcesPage())),
                  _Link(l.signOut, controller.repository.signOut, arrow: false),
                  _Link(l.deleteAccount, () => _deleteAccount(context),
                      arrow: false, color: c.error),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Rows on one surface with lines between them.
class _Group extends StatelessWidget {
  const _Group(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Panel(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(indent: 16),
            r,
          ],
        ]),
      );
}

class _Value extends StatelessWidget {
  const _Value(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: context.text.bodyMedium?.copyWith(color: context.colors.muted))),
          const SizedBox(width: 12),
          Expanded(
              child: Text(value, textAlign: TextAlign.end, style: context.text.titleSmall)),
        ]),
      );
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap, {this.value, this.arrow = true, this.color});
  final String label;
  final VoidCallback onTap;
  final String? value;
  final bool arrow;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(children: [
          Expanded(
              child: Text(label, style: context.text.bodyLarge?.copyWith(color: color ?? c.ink))),
          if (value != null) Text(value!, style: numberStyle(18, color: c.muted)),
          if (arrow) Icon(Icons.chevron_right, color: c.muted),
        ]),
      ),
    );
  }
}
