// The four main sections and the raised camera button (the project's sketch).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/app_data.dart';
import '../nutrition/nutrition_page.dart';
import '../nutrition/scan_page.dart';
import '../profile/notifications_page.dart';
import '../profile/profile_page.dart';
import '../progress/progress_page.dart';
import '../reminders/notifications.dart';
import '../reminders/reminders.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';
import '../training/training_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  late int _tab = widget.initialTab;
  late final Set<int> _opened = {_tab};
  final _nutrition = GlobalKey<NutritionPageState>();

  @override
  void initState() {
    super.initState();
    notifications.opened.addListener(_fromNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fromNotification());
  }

  @override
  void dispose() {
    notifications.opened.removeListener(_fromNotification);
    super.dispose();
  }

  void _fromNotification() {
    final type = notifications.opened.value;
    if (type == null || !mounted) return;
    notifications.opened.value = null;
    Navigator.of(context).popUntil((r) => r.isFirst);
    if (type == Notifications.messages) {
      select(3);
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => NotificationsPage(repository: NotificationsRepository())));
      return;
    }
    select(type == ReminderType.workout.name ? 1 : 0);
  }

  void select(int i) => setState(() {
        _tab = i;
        _opened.add(i);
      });

  @override
  Widget build(BuildContext context) {
    final offline = context.data.syncState == SyncState.offline;
    Widget page(int i, Widget child) => _opened.contains(i) ? child : const SizedBox.shrink();
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) select(0);
      },
      child: Scaffold(
        extendBody: true,
        body: Column(children: [
          if (offline)
            Material(
              color: context.colors.rubber,
              child: SafeArea(
                bottom: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                  child: Text(context.l10n.offline,
                      textAlign: TextAlign.center,
                      style: context.text.labelMedium?.copyWith(color: context.colors.onRubber)),
                ),
              ),
            ),
          Expanded(
            // The scaffold's own context: its bottom space includes the bar.
            child: Builder(
              builder: (context) => MediaQuery.removePadding(
                context: context,
                removeTop: offline,
                child: IndexedStack(index: _tab, children: [
                  NutritionPage(key: _nutrition),
                  page(1, const TrainingPage()),
                  page(2, const ProgressPage()),
                  page(3, ProfilePage(controller: AppScope.of(context).profile!)),
                ]),
              ),
            ),
          ),
        ]),
        bottomNavigationBar: _NavBar(
          selected: _tab,
          onSelect: select,
          onScan: () => openScanner(context,
              day: _tab == 0 ? _nutrition.currentState?.day : null),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.selected, required this.onSelect, required this.onScan});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  static const _plate = 68.0;
  static const _raise = 22.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    // Labels grow with the system font up to 130 % (NFP-15).
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final barHeight = 50 + scaler.scale(14);

    Widget item(int i, Glyph g, String label) {
      final on = i == selected;
      final color = on ? c.onRubber : c.onRubber.withValues(alpha: 0.66);
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: InkResponse(
            onTap: () => onSelect(i),
            radius: 40,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              i == 3
                  ? ValueListenableBuilder(
                      valueListenable: unreadMessages,
                      builder: (_, n, child) => Badge(isLabelVisible: n > 0, child: child),
                      child: GlyphIcon(g, color: color, filled: on),
                    )
                  : GlyphIcon(g, color: color, filled: on),
              const SizedBox(height: 4),
              Text(label,
                  maxLines: 1,
                  textScaler: scaler,
                  style: context.text.labelSmall!.copyWith(
                      height: 1.1,
                      color: color,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500)),
            ]),
          ),
        ),
      );
    }

    return SizedBox(
      height: barHeight + _raise + bottom,
      child: Stack(children: [
        Positioned.fill(
          top: _raise,
          child: Material(
            color: c.rubber,
            child: Padding(
              padding: EdgeInsets.only(bottom: bottom),
              child: Row(children: [
                item(0, Glyph.apple, l.navNutrition),
                item(1, Glyph.dumbbell, l.navTraining),
                const SizedBox(width: _plate + 8),
                item(2, Glyph.progress, l.navProgress),
                item(3, Glyph.person, l.profile),
              ]),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Semantics(
            button: true,
            label: l.navScan,
            child: _PlateButton(size: _plate, onTap: onScan),
          ),
        ),
      ]),
    );
  }
}

/// The camera button: a weight plate seen from the front.
class _PlateButton extends StatelessWidget {
  const _PlateButton({required this.size, required this.onTap});
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.rubber),
      padding: const EdgeInsets.all(4),
      child: Material(
        color: c.plate,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.5),
            ),
            child: const Center(child: GlyphIcon(Glyph.camera, color: Colors.white, size: 28)),
          ),
        ),
      ),
    );
  }
}

