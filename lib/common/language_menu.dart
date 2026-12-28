import 'package:flutter/material.dart';

import 'locale_controller.dart';
import 'messages.dart';

/// App bar button for choosing the language.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: l.language,
      initialValue: appLocale.value.languageCode,
      onSelected: (code) => appLocale.set(Locale(code)),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'lv', child: Text(l.languageLatvian)),
        PopupMenuItem(value: 'en', child: Text(l.languageEnglish)),
        PopupMenuItem(value: 'ru', child: Text(l.languageRussian)),
      ],
    );
  }
}
