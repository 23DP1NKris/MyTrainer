// The place of an advertisement in the free plan. It shows a labelled sample:
// no advertising network is used and nothing about the user is sent anywhere.
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import 'premium_page.dart';

class AdSlot extends StatelessWidget {
  const AdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = AppScope.of(context).profile;
    if (profile == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: profile,
      builder: (context, _) {
        if (profile.data?.premium ?? true) return const SizedBox.shrink();
        final l = context.l10n;
        final c = context.colors;
        return Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          decoration: BoxDecoration(
              border: Border.all(color: c.line), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.adLabel, style: context.text.labelSmall?.copyWith(color: c.muted)),
            const SizedBox(height: 2),
            Text(l.adSample, style: context.text.bodyMedium),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => openPremium(context), child: Text(l.adRemove)),
            ),
          ]),
        );
      },
    );
  }
}
