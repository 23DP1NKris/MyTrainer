// The navigation icons from the project's sketch, drawn in one line style.
import 'dart:math' as math;

import 'package:flutter/material.dart';

enum Glyph { apple, dumbbell, progress, person, camera }

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, required this.color, this.size = 26, this.filled = false});
  final Glyph glyph;
  final Color color;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GlyphPainter(glyph, color, filled));
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color, this.filled);
  final Glyph glyph;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    void shape(Path p) {
      if (filled) canvas.drawPath(p, fill);
      canvas.drawPath(p, line);
    }

    switch (glyph) {
      case Glyph.apple:
        shape(Path()
          ..moveTo(12, 8.6)
          ..cubicTo(9.6, 6.6, 4, 7.2, 4, 13)
          ..cubicTo(4, 17.4, 7, 21.4, 9.6, 21.4)
          ..cubicTo(10.7, 21.4, 11.2, 20.8, 12, 20.8)
          ..cubicTo(12.8, 20.8, 13.3, 21.4, 14.4, 21.4)
          ..cubicTo(17, 21.4, 20, 17.4, 20, 13)
          ..cubicTo(20, 7.2, 14.4, 6.6, 12, 8.6)
          ..close());
        canvas.drawPath(
            Path()
              ..moveTo(12, 8.4)
              ..cubicTo(12, 6, 12.6, 3.6, 15.6, 2.6),
            line);
      case Glyph.dumbbell:
        // Solid in both states: outlined plates blur together at this size.
        for (final m in [1.0, -1.0]) {
          double x(double v) => 12 + m * (v - 12);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromPoints(Offset(x(5.4), 5), Offset(x(8.6), 19)), const Radius.circular(1.4)),
              fill);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromPoints(Offset(x(1.6), 8), Offset(x(4.2), 16)), const Radius.circular(1.2)),
              fill);
        }
        canvas.drawLine(const Offset(8.4, 12), const Offset(15.6, 12), line..strokeWidth = 2.4);
      case Glyph.progress:
        for (final (x, top) in [(5.0, 14.0), (12.0, 9.0), (19.0, 4.0)]) {
          shape(Path()
            ..addRRect(RRect.fromRectAndRadius(
                Rect.fromLTRB(x - 2, top, x + 2, 20.5), const Radius.circular(1))));
        }
      case Glyph.person:
        shape(Path()..addOval(Rect.fromCircle(center: const Offset(12, 7.6), radius: 4)));
        shape(Path()
          ..moveTo(4, 21)
          ..arcTo(const Rect.fromLTRB(4, 13.6, 20, 28.4), math.pi, math.pi, false)
          ..close());
      case Glyph.camera:
        canvas.drawPath(
            Path()
              ..moveTo(4.4, 7.4)
              ..lineTo(7.6, 7.4)
              ..lineTo(9.2, 5)
              ..lineTo(14.8, 5)
              ..lineTo(16.4, 7.4)
              ..lineTo(19.6, 7.4)
              ..quadraticBezierTo(21.4, 7.4, 21.4, 9.2)
              ..lineTo(21.4, 17.6)
              ..quadraticBezierTo(21.4, 19.4, 19.6, 19.4)
              ..lineTo(4.4, 19.4)
              ..quadraticBezierTo(2.6, 19.4, 2.6, 17.6)
              ..lineTo(2.6, 9.2)
              ..quadraticBezierTo(2.6, 7.4, 4.4, 7.4)
              ..close(),
            line);
        canvas.drawCircle(const Offset(12, 13.2), 3.6, line);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter o) =>
      o.glyph != glyph || o.color != color || o.filled != filled;
}
