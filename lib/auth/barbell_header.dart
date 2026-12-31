// The top of the sign-in screen: the barbell of the logo.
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
      color: AppColors.night,
      child: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 32),
          ExcludeSemantics(
            child: const CustomPaint(size: Size(double.infinity, 168), painter: BarbellPainter()),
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
