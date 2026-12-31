// The Premium plan. There is no real payment yet: the page says that it is a
// demonstration, and the server turns the plan on for a month.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/barbell.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'subscription_page.dart';

/// Euros a month.
const premiumPrice = 9.99;

String premiumPriceText(BuildContext context) =>
    '${fmt(context, premiumPrice, decimals: 2, fixed: true)} €';

/// Food photos a day in each plan; administrators can change them.
class PlanLimits {
  const PlanLimits({this.photos = 2, this.premiumPhotos = 30});
  final int photos;
  final int premiumPhotos;
}

void openPremium(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const PremiumPage()));

/// Says that today's photos are used up and, in the free plan, how to get more.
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
  bool _showPremium = true;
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

  Future<void> _start() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      await context.profileNow.setDemoPremium(true);
      if (!mounted) return;
      setState(() => _showPremium = true);
      showSnack(context, l.premiumStarted);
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
        return Scaffold(
          body: ListView(padding: EdgeInsets.zero, children: [
                _Hero(until: premium ? until : null),
                Padding(
                  padding: pagePadding(context, top: 16).copyWith(bottom: 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: false, label: Text(l.planFree)),
                        const ButtonSegment(value: true, label: Text('Premium')),
                      ],
                      selected: {_showPremium},
                      onSelectionChanged: (s) => setState(() => _showPremium = s.first),
                    ),
                    const SizedBox(height: 12),
                    _PlanPanel(limits: _limits, premium: _showPremium),
                    SectionTitle(l.planBoth),
                    for (final (icon, text) in [
                      (Icons.mic, l.planTexts),
                      (Icons.qr_code_scanner, l.planSearch),
                      (Icons.fitness_center, l.planTraining),
                    ])
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(icon, size: 22, color: c.muted),
                          const SizedBox(width: 14),
                          Expanded(child: Text(text, style: context.text.bodyLarge)),
                        ]),
                      ),
                  ]),
                ),
              ]),
          bottomNavigationBar: Material(
              color: c.surface,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: rowPadding(context, top: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (premium)
                        OutlinedButton(
                            onPressed: () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                    builder: (_) => const SubscriptionPage())),
                            child: Text(l.subManage))
                      else
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: c.plate,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(48, 56)),
                          onPressed: _busy ? null : _start,
                          child: Text(l.premiumStart),
                        ),
                      const SizedBox(height: 8),
                      Text(l.premiumDemo,
                          textAlign: TextAlign.center, style: context.text.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
        );
      },
    );
  }
}

/// The loaded bar from the sign-in screen: its plates slide on, and the price
/// is set like the weight on the scoreboard.
class _Hero extends StatelessWidget {
  const _Hero({required this.until});
  final DateTime? until;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    final side = pagePadding(context).left + 4;
    return ColoredBox(
      color: c.rubber,
      child: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BackButton(color: c.onRubber),
          ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: still ? Duration.zero : const Duration(milliseconds: 900),
              builder: (_, v, _) => CustomPaint(
                  size: const Size(double.infinity, 112), painter: BarbellPainter(c, load: v)),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(side, 18, side, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MyTrainer Premium',
                  style: context.text.titleLarge?.copyWith(color: c.onRubber)),
              const SizedBox(height: 4),
              if (until case final d?)
                Text('${l.subUntil} ${formatDate(d.toLocal())}',
                    style: numberStyle(40, color: c.onRubber))
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(premiumPriceText(context), style: numberStyle(76, color: c.onRubber)),
                      const SizedBox(width: 10),
                      Text(l.premiumPerMonth,
                          style: context.text.titleMedium
                              ?.copyWith(color: c.onRubber.withValues(alpha: 0.75))),
                    ],
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// What changes between the plans; the pointer moves when the plan is switched.
class _PlanPanel extends StatelessWidget {
  const _PlanPanel({required this.limits, required this.premium});
  final PlanLimits limits;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final n = premium ? limits.premiumPhotos : limits.photos;
    final most = math.max(limits.premiumPhotos, limits.photos);
    final major = most <= 10 ? 5.0 : (most / 30).ceil() * 10.0;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$n', style: numberStyle(56, color: c.ink)),
              const SizedBox(width: 10),
              Expanded(child: Text(l.planPhotos, style: context.text.titleMedium)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: BeamScale(
              value: n.toDouble(),
              max: (most / major).ceil() * major,
              minorStep: major / 5,
              majorStep: major),
        ),
        const Divider(height: 25),
        Row(children: [
          Icon(premium ? Icons.check_circle : Icons.campaign_outlined,
              color: premium ? c.fat : c.muted),
          const SizedBox(width: 12),
          Expanded(
              child: Text(premium ? l.planNoAds : l.planAds, style: context.text.bodyLarge)),
        ]),
      ]),
    );
  }
}
