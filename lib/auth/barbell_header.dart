// The top of the sign-in screen: a loaded bar seen from the front, with the
// colours of competition plates that also mark nutrients in the app.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';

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
            child: CustomPaint(size: const Size(double.infinity, 132), painter: _Barbell(c)),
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

class _Barbell extends CustomPainter {
  _Barbell(this.c);
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final steel = Paint()..color = const Color(0xFFA9B0B8);
    // The bar comes in from the left; its sleeve is thicker.
    final sleeve = size.width * 0.42;
    canvas.drawRect(Rect.fromLTRB(0, mid - 4, sleeve, mid + 4), steel);
    canvas.drawRect(Rect.fromLTRB(sleeve - 10, mid - 13, sleeve, mid + 13), steel);
    canvas.drawRect(Rect.fromLTRB(sleeve, mid - 7, sleeve + 150, mid + 7), steel);
    var x = sleeve + 3;
    // Real proportions: 25, 20, 15 and 10 kg, then the collar.
    for (final (color, width, height) in [
      (AppColors.light.plate, 27.0, 1.0),
      (AppColors.dark.protein, 23.0, 1.0),
      (AppColors.light.carbs, 19.0, 0.88),
      (AppColors.dark.fat, 15.0, 0.71),
    ]) {
      final h = size.height * height;
      canvas.drawRRect(
          RRect.fromLTRBR(x, mid - h / 2, x + width, mid + h / 2, const Radius.circular(5)),
          Paint()..color = color);
      x += width + 2.5;
    }
    canvas.drawRRect(
        RRect.fromLTRBR(x + 1, mid - 17, x + 15, mid + 17, const Radius.circular(3)), steel);
  }

  @override
  bool shouldRepaint(_Barbell old) => old.c != c;
}
