// Where data, fonts and libraries come from and under which licences. Open
// Food Facts and the font licence require this credit.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';

class SourcesPage extends StatelessWidget {
  const SourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.sourcesTitle)),
      body: ListView(padding: pagePadding(context, top: 4, bottom: 32), children: [
        for (final (title, text) in [
          (l.sourcesProductsTitle, l.sourcesProducts),
          (l.sourcesDesignTitle, l.sourcesDesign),
          (l.sourcesCodeTitle, l.sourcesCode),
        ]) ...[
          const SizedBox(height: 16),
          Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
          const SizedBox(height: 4),
          SelectableText(text, style: context.text.bodyLarge),
        ],
        const SizedBox(height: 24),
        OutlinedButton(
            onPressed: () => showLicensePage(context: context, applicationName: 'MyTrainer'),
            child: Text(l.sourcesAll)),
      ]),
    );
  }
}
