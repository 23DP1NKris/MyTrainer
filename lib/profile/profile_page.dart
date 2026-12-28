// The user's profile: personal data, nutrition goals, language and
// account actions (FP-11, FP-13, FP-14).
import 'package:flutter/material.dart';

import '../common/locale_controller.dart';
import '../common/messages.dart';
import 'change_password_page.dart';
import 'nutrition_calculator.dart';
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
        icon: const Icon(Icons.warning_amber_rounded),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l.profile),
        actions: [
          IconButton(
            tooltip: l.editProfile,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProfileFormPage(controller: controller))),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final data = controller.data!;
          final p = data.profile;
          final theme = Theme.of(context);
          String or(String? v) => v ?? l.notSet;
          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const SizedBox(height: 24),
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    child: Text(
                      (p.username ?? '?').characters.first.toUpperCase(),
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(child: Text(or(p.username), style: theme.textTheme.titleLarge)),
                Center(child: Text(data.email, style: theme.textTheme.bodyMedium)),
                if (p.role != UserRole.user)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Center(
                      child: Chip(
                        avatar: const Icon(Icons.verified_user_outlined, size: 18),
                        label: Text(p.role == UserRole.admin ? l.roleAdmin : l.roleModerator),
                      ),
                    ),
                  ),
                _Section(l.personalData),
                _Row(Icons.wc, l.gender, p.gender == null ? l.notSet : genderLabel(l, p.gender!)),
                _Row(
                  Icons.cake_outlined,
                  l.birthDate,
                  p.birthDate == null
                      ? l.notSet
                      : '${formatDate(p.birthDate!)} · '
                          '${l.ageYears(ageOn(p.birthDate!, DateTime.now()))}',
                ),
                _Row(Icons.height, l.height,
                    p.heightCm == null ? l.notSet : '${p.heightCm} ${l.unitCm}'),
                _Row(Icons.monitor_weight_outlined, l.weight,
                    data.weightKg == null ? l.notSet : '${formatWeight(context, data.weightKg!)} ${l.unitKg}'),
                _Row(Icons.directions_run, l.activityLevel,
                    p.activityLevel == null ? l.notSet : activityLabel(l, p.activityLevel!)),
                _Row(Icons.flag_outlined, l.weightGoal,
                    p.weightGoal == null ? l.notSet : goalLabel(l, p.weightGoal!)),
                _Row(Icons.event_repeat, l.workoutsPerWeek, or(p.workoutsPerWeek?.toString())),
                _Row(Icons.leaderboard_outlined, l.leaderboardConsent,
                    p.leaderboardConsent ? l.yes : l.no),
                _Section(l.nutritionGoals),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: NutritionGoalsCard(goals: data.goals),
                ),
                _Section(l.settings),
                ValueListenableBuilder<Locale>(
                  valueListenable: appLocale,
                  builder: (context, locale, _) => ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(l.language),
                    trailing: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 'lv', label: Text('LV')),
                        ButtonSegment(value: 'en', label: Text('EN')),
                      ],
                      selected: {locale.languageCode},
                      onSelectionChanged: (s) => appLocale.set(Locale(s.first)),
                    ),
                  ),
                ),
                _Section(l.account),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l.editProfile),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ProfileFormPage(controller: controller))),
                ),
                ListTile(
                  leading: const Icon(Icons.password),
                  title: Text(l.changePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ChangePasswordPage(repository: controller.repository))),
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(l.signOut),
                  onTap: controller.repository.signOut,
                ),
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
                  title: Text(l.deleteAccount, style: TextStyle(color: theme.colorScheme.error)),
                  onTap: () => _deleteAccount(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The current daily nutrition goals (FP-15), also used on the home screen.
class NutritionGoalsCard extends StatelessWidget {
  const NutritionGoalsCard({super.key, required this.goals});
  final NutritionGoals? goals;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final g = goals;
    if (g == null) {
      return Card(child: ListTile(title: Text(l.nutritionGoalsNone)));
    }
    Widget item(String label, String value) => Expanded(
          child: Column(
            children: [
              Text(value, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(l.kcalValue(g.kcal),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600)),
            Text(l.energy, style: theme.textTheme.bodySmall),
            const Divider(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                item(l.protein, l.gramsValue(g.proteinG)),
                item(l.carbs, l.gramsValue(g.carbsG)),
                item(l.fat, l.gramsValue(g.fatG)),
                item(l.water, l.mlValue(g.waterMl)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: Icon(icon),
        title: Text(label),
        trailing: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
          child: Text(value,
              textAlign: TextAlign.end, style: Theme.of(context).textTheme.bodyLarge),
        ),
      );
}
