// The Premium plan. There is no real payment yet: the button says that it is a
// demonstration, and the server turns the plan on for a month.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';

/// Euros a month.
const premiumPrice = 19;

/// What each plan allows a day; administrators can change it.
class PlanLimits {
  const PlanLimits(
      {this.photos = 3, this.premiumPhotos = 30, this.texts = 10, this.premiumTexts = 100});
  final int photos;
  final int premiumPhotos;
  final int texts;
  final int premiumTexts;
}

void openPremium(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const PremiumPage()));

/// Says that today's requests are used up and, in the free plan, how to get more.
void showAiLimit(BuildContext context, int? limit) {
  final l = context.l10n;
  final nav = Navigator.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(l.errAiLimit('${limit ?? ''}')),
      persist: false,
      action: context.profileNow.data?.premium ?? true
          ? null
          : SnackBarAction(
              label: 'Premium',
              onPressed: () =>
                  nav.push(MaterialPageRoute<void>(builder: (_) => const PremiumPage()))),
    ));
}

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  PlanLimits _limits = const PlanLimits();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final limits = await context.profileNow.repository.planLimits();
      if (mounted) setState(() => _limits = limits);
    } catch (_) {
      // Offline the usual limits are shown.
    }
  }

  Future<void> _change(bool start) async {
    final l = context.l10n;
    final profile = context.profileNow;
    setState(() => _busy = true);
    try {
      await profile.setDemoPremium(start);
      if (mounted) showSnack(context, start ? l.premiumStarted : l.premiumEnded);
    } catch (e) {
      if (mounted) showSnack(context, serverError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.profileNow;
    return ListenableBuilder(
      listenable: profile,
      builder: (context, _) {
        final l = context.l10n;
        final c = context.colors;
        final until = profile.data?.premiumUntil;
        final premium = profile.data?.premium ?? false;
        final head = context.text.labelMedium!.copyWith(color: c.muted);
        Widget cell(Object v, {bool strong = false}) => SizedBox(
              width: 84,
              child: switch (v) {
                final bool b => Icon(b ? Icons.check : Icons.remove,
                    color: b ? c.ink : c.muted, semanticLabel: b ? l.yes : l.no),
                _ => Text('$v',
                    textAlign: TextAlign.center,
                    style: numberStyle(20, color: strong ? c.ink : c.muted)),
              },
            );
        return Scaffold(
          appBar: AppBar(title: const Text('MyTrainer Premium')),
          body: ListView(padding: pagePadding(context, top: 4, bottom: 24), children: [
            if (premium)
              Text(l.premiumUntil(formatDate(until!.toLocal())), style: context.text.titleLarge)
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$premiumPrice €', style: numberStyle(56, color: c.ink)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l.premiumPerMonth, style: context.text.titleMedium)),
                ],
              ),
            const SizedBox(height: 14),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
                  child: Row(children: [
                    const Spacer(),
                    SizedBox(
                        width: 84,
                        child: FittedBox(
                            fit: BoxFit.scaleDown, child: Text(l.planFree, style: head))),
                    SizedBox(
                        width: 84,
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Premium', style: head.copyWith(color: c.ink)))),
                  ]),
                ),
                for (final (label, free, paid) in <(String, Object, Object)>[
                  (l.planPhotos, _limits.photos, _limits.premiumPhotos),
                  (l.planTexts, _limits.texts, _limits.premiumTexts),
                  (l.planNoAds, false, true),
                  (l.planSearch, true, true),
                  (l.planTraining, true, true),
                ]) ...[
                  const Divider(indent: 16),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                    child: Row(children: [
                      Expanded(child: Text(label, style: context.text.bodyLarge)),
                      cell(free),
                      cell(paid, strong: true),
                    ]),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 16),
            Text(l.premiumDemo, style: context.text.bodyMedium),
            const SizedBox(height: 16),
            if (premium)
              OutlinedButton(
                  onPressed: _busy ? null : () => _change(false), child: Text(l.premiumEnd))
            else
              FilledButton(
                  onPressed: _busy ? null : () => _change(true), child: Text(l.premiumStart)),
          ]),
        );
      },
    );
  }
}
