// The user's plan: what it is, until when, today's photos, and cancelling it.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../moderation/moderation_page.dart' show confirm;
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart';
import 'premium_page.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  /// Photos used today and the day's limit; null until known.
  (int, int)? _photos;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final photos = await context.profileNow.repository.photosToday();
      if (mounted) setState(() => _photos = photos);
    } catch (_) {
      // Offline the row is left out.
    }
  }

  Future<void> _cancel() async {
    final l = context.l10n;
    if (!await confirm(context, l.subCancelConfirm, l.subCancel) || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.profileNow.setDemoPremium(false);
      if (!mounted) return;
      showSnack(context, l.premiumEnded);
      setState(() => _photos = null);
      await _load();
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
        final data = profile.data;
        final premium = data?.premium ?? false;
        final rows = [
          if (premium) ...[
            if (data?.premiumSince case final d?) (l.subSince, formatDate(d.toLocal())),
            (l.subUntil, formatDate(data!.premiumUntil!.toLocal())),
            (l.subRenewal, l.subRenewalOff),
            (l.subPayment, l.subPaymentDemo),
          ],
          if (_photos case (final used, final limit)) (l.subPhotosToday, '$used / $limit'),
        ];
        return Scaffold(
          appBar: AppBar(title: Text(l.subManage)),
          body: ListView(padding: pagePadding(context, top: 4), children: [
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.subPlan, style: context.text.bodySmall),
                const SizedBox(height: 2),
                Text(premium ? 'MyTrainer Premium' : l.planFree,
                    style: numberStyle(38, color: c.ink)),
                if (premium)
                  Text('${premiumPriceText(context)} ${l.premiumPerMonth}',
                      style: context.text.bodyMedium?.copyWith(color: c.muted)),
                for (final (label, value) in rows) ...[
                  const Divider(height: 25),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: Text(label,
                            style: context.text.bodyMedium?.copyWith(color: c.muted))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(value,
                            textAlign: TextAlign.end, style: context.text.titleSmall)),
                  ]),
                ],
              ]),
            ),
            const SizedBox(height: 16),
            if (premium) ...[
              OutlinedButton(
                  onPressed: () => openPremium(context), child: Text(l.subCompare)),
              const SizedBox(height: 4),
              TextButton(
                  onPressed: _busy ? null : _cancel,
                  child: Text(l.subCancel, style: TextStyle(color: c.error))),
            ] else
              FilledButton(onPressed: () => openPremium(context), child: Text(l.subSeePremium)),
          ]),
        );
      },
    );
  }
}
