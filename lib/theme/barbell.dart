// The barbell of the logo (tool/logo.png), drawn so that its plates can move.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// A leaning ellipse, the front of a round part. Measured in the logo's pixels.
class _Disc {
  const _Disc(this.x, this.y, this.a, this.b, this.lean);
  final double x, y, a, b, lean;

  _Disc at(double x, double y) => _Disc(x, y, a, b, lean);

  List<Offset> get points => [
        for (var i = 0; i < 72; i++)
          Offset(x + a * math.cos(i * math.pi / 36) + lean * math.sin(i * math.pi / 36),
              y + b * math.sin(i * math.pi / 36))
      ];

  Path get path => Path()..addPolygon(points, true);

  /// Everything between this disc and the same disc moved by [d].
  Path swept(Offset d) {
    final p = points;
    final all = [...p, for (final o in p) o + d]
      ..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
    double cross(Offset o, Offset a, Offset b) =>
        (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    List<Offset> half(Iterable<Offset> from) {
      final h = <Offset>[];
      for (final q in from) {
        while (h.length > 1 && cross(h[h.length - 2], h.last, q) <= 0) {
          h.removeLast();
        }
        h.add(q);
      }
      return h..removeLast();
    }

    return Path()..addPolygon([...half(all), ...half(all.reversed)], true);
  }
}

class BarbellPainter extends CustomPainter {
  const BarbellPainter({this.load = 1});

  /// 0: an empty bar, 1: all plates on. They slide on one after another.
  final double load;

  // The front of each plate and how far its side reaches back.
  static const _plates = [
    (_Disc(705, 611, 189, 314, 55), Offset(-146, 20)),
    (_Disc(832, 597, 123, 259, 48), Offset(-110, 14)),
    (_Disc(945, 584, 79, 182, 30), Offset(-84, 12)),
  ];
  static const _hole = _Disc(0, 0, 52, 127, 21);
  static const _pin = _Disc(1092, 571, 37, 75, 12);
  static const _barEnd = Offset(350, 640);

  static const _side = [
    Color(0xFF45F2FF),
    Color(0xFF12C8FF),
    Color(0xFF0090FF),
    Color(0xFF0050FF),
    Color(0xFF0024B4),
  ];

  static Paint _down(Rect r, List<Color> colors) => Paint()
    ..shader =
        LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors)
            .createShader(r);

  void _part(Canvas canvas, _Disc front, Offset depth, {required double rim}) {
    final side = front.swept(depth);
    final box = side.getBounds();
    canvas.drawPath(side, _down(box, _side));
    // The light on the upper edge.
    canvas.save();
    canvas.clipPath(side);
    canvas.drawPath(
        Path()
          ..moveTo(box.left, box.top)
          ..lineTo(box.right, box.top)
          ..lineTo(box.right, box.top + box.height * 0.1)
          ..lineTo(box.left, box.top + box.height * 0.2)
          ..close(),
        Paint()..color = const Color(0x5570FFFF));
    canvas.restore();
    final face = front.path;
    canvas.drawPath(face, _down(box, const [Color(0xFF0A50F5), Color(0xFF0034D8), Color(0xFF001480)]));
    canvas.save();
    canvas.clipPath(face);
    canvas.drawPath(
        face,
        _down(box, const [Color(0xFF6CFBFF), Color(0xFF1FDCFF), Color(0xFF009CFF)])
          ..style = PaintingStyle.stroke
          ..strokeWidth = rim * 2);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The logo's plates are 660 high; the bar reaches the left edge of the screen.
    final scale = size.height / 690;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final right = size.width / scale;
    final shift = math.max(right * 0.56 - 745, right * 0.95 - 1130 - 330);
    canvas.scale(scale);
    canvas.translate(shift, -278);

    final from = Offset(-shift - 20, 640 + math.min(150, (shift + 350) * 0.17));
    Path bar(double top, double bottom) {
      final bend = Offset(_barEnd.dx - (_barEnd.dx - from.dx) * 0.45, _barEnd.dy + 12);
      return Path()
        ..moveTo(from.dx, from.dy + top)
        ..quadraticBezierTo(bend.dx, bend.dy + top, _barEnd.dx, _barEnd.dy + top)
        ..lineTo(_barEnd.dx + 8, _barEnd.dy + bottom)
        ..quadraticBezierTo(bend.dx, bend.dy + bottom, from.dx, from.dy + bottom)
        ..close();
    }

    canvas.drawPath(bar(-60, 60), Paint()..color = const Color(0xFF0038DC));
    canvas.drawPath(bar(-60, -18), Paint()..color = const Color(0xFF1CCBFF));
    final pinBack = Offset(_barEnd.dx + 60 - _pin.x, _barEnd.dy - _pin.y);
    _part(canvas, _pin, pinBack, rim: 8);

    for (final (i, (front, depth)) in _plates.indexed) {
      final away =
          (1 - Curves.easeOutCubic.transform((load * 2.2 - i * 0.4).clamp(0.0, 1.0))) * right;
      if (away >= right) continue;
      final here = front.at(front.x + away, front.y - away * 0.11);
      // The dark gap to the plate behind it.
      canvas.drawPath(
          here.swept(depth),
          Paint()
            ..color = AppColors.night
            ..style = PaintingStyle.stroke
            ..strokeWidth = 46);
      _part(canvas, here, depth, rim: 8);
      canvas.drawPath(_hole.at(here.x + 16, here.y).path, Paint()..color = AppColors.night);
      // The bar comes out through the plate.
      if (here.x + 16 < _pin.x) {
        _part(canvas, _pin, Offset(here.x + 6 - _pin.x, here.y + 6 - _pin.y), rim: 8);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BarbellPainter old) => old.load != load;
}
