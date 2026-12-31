// The top of the sign-in screen: a loaded bar seen from the front, with the
// colours of competition plates that also mark nutrients in the app.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/barbell.dart';

class BarbellHeader extends StatelessWidget {
  const BarbellHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.rubber,
      child: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 48),
          ExcludeSemantics(
            child: CustomPaint(size: const Size(double.infinity, 132), painter: BarbellPainter(c)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MyTrainer', style: numberStyle(46, color: c.onRubber)),
              const SizedBox(height: 2),
              Text(context.l10n.tagline,
                  style: context.text.bodyLarge?.copyWith(color: c.onRubber)),
            ]),
          ),
        ]),
      ),
    );
  }
}
