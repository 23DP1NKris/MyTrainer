// A loaded bar seen from the front, with the colours of competition plates
// that also mark nutrients in the app.
import 'package:flutter/material.dart';

import 'app_theme.dart';

class BarbellPainter extends CustomPainter {
  BarbellPainter(this.c, {this.load = 1});
  final AppColors c;

  /// 0: an empty bar, 1: all plates on. They slide on one after another.
  final double load;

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
    // How far part [i] of five still is from its place.
    double away(int i) =>
        (1 - Curves.easeOutCubic.transform((load * 2.2 - i * 0.3).clamp(0.0, 1.0))) * size.width;
    // Real proportions: 25, 20, 15 and 10 kg, then the collar.
    for (final (i, (color, width, height)) in [
      (AppColors.light.plate, 27.0, 1.0),
      (AppColors.dark.protein, 23.0, 1.0),
      (AppColors.light.carbs, 19.0, 0.88),
      (AppColors.dark.fat, 15.0, 0.71),
    ].indexed) {
      final h = size.height * height;
      canvas.drawRRect(
          RRect.fromLTRBR(x + away(i), mid - h / 2, x + away(i) + width, mid + h / 2,
              const Radius.circular(5)),
          Paint()..color = color);
      x += width + 2.5;
    }
    canvas.drawRRect(
        RRect.fromLTRBR(
            x + 1 + away(4), mid - 17, x + 15 + away(4), mid + 17, const Radius.circular(3)),
        steel);
  }

  @override
  bool shouldRepaint(BarbellPainter old) => old.c != c || old.load != load;
}
