// The privacy policy (NFP-11). Shown before registration and in the profile.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';

/// Provisional: the mailbox works once the domain is registered.
const contactEmail = 'privacy@mytrainerapp.club';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.privacyTitle)),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 32), children: [
        for (final (title, text) in [
          (l.privacyWhatTitle, l.privacyWhat),
          (l.privacyWhyTitle, l.privacyWhy),
          (l.privacyPhotosTitle, l.privacyPhotos),
          (l.privacyVoiceTitle, l.privacyVoice),
          (l.privacyPremiumTitle, l.privacyPremium),
          (l.privacyOthersTitle, l.privacyOthers),
          (l.privacyWhereTitle, l.privacyWhere),
          (l.privacyRightsTitle, l.privacyRights),
          (l.privacyContactTitle, l.privacyContact(contactEmail)),
        ]) ...[
          const SizedBox(height: 16),
          Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
          const SizedBox(height: 4),
          SelectableText(text, style: context.text.bodyLarge),
        ],
      ]),
    );
  }
}

/// "I accept" with a link to the policy; needed before an account is created.
class PrivacyCheck extends StatelessWidget {
  const PrivacyCheck({super.key, required this.value, required this.onChanged, this.error = false});
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(l.privacyAccept, style: context.text.bodyLarge),
        value: value,
        isError: error,
        onChanged: (v) => onChanged(v ?? false),
      ),
      if (error)
        Text(l.privacyRequired,
            style: context.text.bodySmall?.copyWith(color: context.colors.error)),
      TextButton(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const PrivacyPage())),
        child: Text(l.privacyRead),
      ),
    ]);
  }
}

/// The same question in a dialog, for the Google sign-in.
Future<bool> askPrivacy(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
          title: Text(ctx.l10n.privacyTitle),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(ctx.l10n.privacyRequired),
            TextButton(
                onPressed: () => Navigator.of(ctx)
                    .push(MaterialPageRoute<void>(builder: (_) => const PrivacyPage())),
                child: Text(ctx.l10n.privacyRead)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l10n.privacyAgree)),
          ],
        ),
    ) ??
    false;
