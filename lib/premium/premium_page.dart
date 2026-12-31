// The Premium plan. There is no real payment yet: the page says that it is a
// demonstration, and the server turns the plan on for a month.
import 'dart:async';

import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../common/sounds.dart';
import '../progress/analysis_page.dart';
import '../progress/overload_page.dart';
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
                    Text(l.ovTitle, style: context.text.headlineSmall),
                    const SizedBox(height: 4),
                    Text(l.ovTeaser, style: context.text.bodyLarge),
                    const SizedBox(height: 14),
                    const Panel(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        ExampleTag(),
                        SizedBox(height: 10),
                        OverloadLadder(overloadExample),
                      ]),
                    ),
                    const SizedBox(height: 24),
                    Text(l.anaTitle, style: context.text.headlineSmall),
                    const SizedBox(height: 4),
                    Text(l.anaTeaser, style: context.text.bodyLarge),
                    const SizedBox(height: 14),
                    const AnalysisExample(),
                    const SizedBox(height: 24),
                    _PlanTable(limits: _limits),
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
    final side = pagePadding(context).left + 4;
    return ColoredBox(
      color: c.rubber,
      child: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BackButton(color: c.onRubber),
          ExcludeSemantics(
            child: _Plates(c),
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
              if (until == null)
                Text(
                    l.premiumPerDay('${fmt(context, premiumPrice / 30, decimals: 2, fixed: true)} €'),
                    style: context.text.bodyMedium
                        ?.copyWith(color: c.onRubber.withValues(alpha: 0.75))),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The plates slide on once, with a quiet clank as each one lands.
class _Plates extends StatefulWidget {
  const _Plates(this.colors);
  final AppColors colors;

  @override
  State<_Plates> createState() => _PlatesState();
}

class _PlatesState extends State<_Plates> with SingleTickerProviderStateMixin {
  // The clanks in plates.wav are timed to this length.
  late final _load =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _load.value = 1 : unawaited(_start());
  }

  Future<void> _start() async {
    // The plates don't wait long for a slow phone.
    await sounds
        .prepare()
        .timeout(const Duration(milliseconds: 400), onTimeout: () {});
    if (!mounted) return;
    unawaited(sounds.plates());
    unawaited(_load.forward());
  }

  @override
  void dispose() {
    unawaited(sounds.stop());
    _load.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _load,
        builder: (_, _) => CustomPaint(
            size: const Size(double.infinity, 112),
            painter: BarbellPainter(widget.colors, load: _load.value)),
      );
}

/// Everything in both plans, side by side.
class _PlanTable extends StatelessWidget {
  const _PlanTable({required this.limits});
  final PlanLimits limits;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    Widget number(int n) => Text('$n', style: numberStyle(26, color: c.ink));
    Widget word(String s) =>
        Text(s, textAlign: TextAlign.center, style: context.text.titleSmall);
    final yes = Icon(Icons.check_circle, color: c.fat, semanticLabel: l.planIncluded);
    final no = Icon(Icons.remove, color: c.muted, semanticLabel: l.planNotIncluded);
    final head = context.text.titleSmall!;
    TableRow row(String label, Widget free, Widget premium) => TableRow(
          children: [
            Container(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Text(label, style: context.text.bodyMedium),
            ),
            for (final (w, mine) in [(free, false), (premium, true)])
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.fill,
                child: Container(
                    decoration: BoxDecoration(
                        color: mine ? c.sunken : null,
                        border: Border(top: BorderSide(color: c.line))),
                    alignment: Alignment.center,
                    child: w),
              ),
          ],
        );
    return Panel(
      padding: EdgeInsets.zero,
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(5),
          1: FlexColumnWidth(3),
          2: FlexColumnWidth(3),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(children: [
            const SizedBox(height: 48),
            for (final (t, mine) in [(l.planFree, false), ('Premium', true)])
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.fill,
                child: Container(
                  color: mine ? c.plate : c.surface,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                      child: Text(t,
                          style: head.copyWith(color: mine ? Colors.white : c.ink))),
                ),
              ),
          ]),
          row(l.ovTitle, no, yes),
          row(l.anaTitle, no, yes),
          row(l.planPhotos, number(limits.photos), number(limits.premiumPhotos)),
          row(l.planAds, word(l.planAdsYes), word(l.planAdsNo)),
          row(l.planTraining, yes, yes),
          row(l.planSearch, yes, yes),
        ],
      ),
    );
  }
}
