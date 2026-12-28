// A small chart of one series over time: a line (weight, 1RM) or weekly bars.
// Touching it shows the exact value.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'progress.dart';

/// Round steps (1, 2, 2.5, 5 × 10ⁿ) that cover [span] with about three lines.
double niceStep(double span) {
  if (span <= 0) return 1;
  final raw = span / 3;
  final base = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final m in [1.0, 2.0, 2.5, 5.0]) {
    if (raw <= m * base * 1.0001) return m * base;
  }
  return 10 * base;
}

class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.points,
    required this.from,
    required this.to,
    required this.label,
    this.bars = false,
    this.decimals = 1,
    this.pointLabel,
  });

  final List<Point> points;
  final DateTime from;
  final DateTime to;

  /// Read aloud by a screen reader before the first and last value.
  final String label;
  final bool bars;
  final int decimals;
  final String Function(DateTime)? pointLabel;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _touched;

  @override
  void didUpdateWidget(TrendChart old) {
    super.didUpdateWidget(old);
    if (old.points.length != widget.points.length) _touched = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = widget.points;
    final scaler = MediaQuery.textScalerOf(context);
    final style =
        context.text.labelSmall!.copyWith(color: c.muted, fontFamily: numberFont, height: 1.2);
    String value(double v) => fmt(context, v, decimals: widget.decimals);

    final values = p.map((e) => e.$2);
    final hi = values.reduce(math.max), lo = widget.bars ? 0.0 : values.reduce(math.min);
    // A flat line still needs some height around it.
    final step = niceStep(math.max(hi - lo, widget.bars ? 1 : 1.5));
    final bottom = (lo / step).floor() * step;
    final top = math.max((hi / step).ceil() * step, bottom + step);

    return LayoutBuilder(builder: (context, box) {
      final geo = _Geometry(
        size: Size(box.maxWidth, 150 + scaler.scale(16)),
        left: _width(value(top), style, scaler) + 8,
        axis: scaler.scale(18),
        bottom: bottom,
        top: top,
        from: widget.from,
        to: widget.to,
        slots: widget.bars ? p.length : null,
      );
      void touch(Offset at) {
        var best = 0;
        for (var i = 1; i < p.length; i++) {
          if ((geo.x(p, i) - at.dx).abs() < (geo.x(p, best) - at.dx).abs()) best = i;
        }
        if (best != _touched) setState(() => _touched = best);
      }

      final t = _touched;
      return Semantics(
        label: '${widget.label}: ${formatDate(p.first.$1)} ${value(p.first.$2)} ${context.l10n.unitKg}, '
            '${formatDate(p.last.$1)} ${value(p.last.$2)} ${context.l10n.unitKg}',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Always takes its line, so the chart doesn't jump when touched.
          Text(
            t == null
                ? ''
                : '${widget.pointLabel?.call(p[t].$1) ?? formatDate(p[t].$1)}   ${value(p[t].$2)} ${context.l10n.unitKg}',
            textAlign: TextAlign.end,
            style: numberStyle(16, color: c.ink),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => touch(d.localPosition),
            onHorizontalDragStart: (d) => touch(d.localPosition),
            onHorizontalDragUpdate: (d) => touch(d.localPosition),
            child: CustomPaint(
              size: geo.size,
              painter: _ChartPainter(
                points: p,
                geo: geo,
                step: step,
                bars: widget.bars,
                touched: t,
                colors: c,
                style: style,
                scaler: scaler,
                format: value,
                date: (d) => formatDate(d).substring(0, 5),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

double _width(String s, TextStyle style, TextScaler scaler) =>
    (TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: scaler)
          ..layout())
        .width;

class _Geometry {
  const _Geometry({
    required this.size,
    required this.left,
    required this.axis,
    required this.bottom,
    required this.top,
    required this.from,
    required this.to,
    required this.slots,
  });
  final Size size;
  final double left, axis, bottom, top;
  final DateTime from, to;

  /// Number of equally wide bars; null for a line on a time axis.
  final int? slots;

  static const head = 8.0;
  static const right = 8.0;
  double get plotBottom => size.height - axis;
  double get plotRight => size.width - right;
  double get slotWidth => (plotRight - left) / slots!;

  double x(List<Point> p, int i) {
    if (slots != null) return left + slotWidth * (i + 0.5);
    final span = math.max(1, to.difference(from).inHours);
    return left + (plotRight - left) * p[i].$1.difference(from).inHours / span;
  }

  double y(double v) => plotBottom - (v - bottom) / (top - bottom) * (plotBottom - head);
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.geo,
    required this.step,
    required this.bars,
    required this.touched,
    required this.colors,
    required this.style,
    required this.scaler,
    required this.format,
    required this.date,
  });

  final List<Point> points;
  final _Geometry geo;
  final double step;
  final bool bars;
  final int? touched;
  final AppColors colors;
  final TextStyle style;
  final TextScaler scaler;
  final String Function(double) format;
  final String Function(DateTime) date;

  TextPainter _text(String s) => TextPainter(
      text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: scaler)
    ..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = colors.line
      ..strokeWidth = 1;
    for (var v = geo.bottom; v <= geo.top + step / 2; v += step) {
      final y = geo.y(v);
      canvas.drawLine(Offset(geo.left, y), Offset(geo.plotRight, y), grid);
      final t = _text(format(v));
      t.paint(canvas, Offset(geo.left - 8 - t.width, y - t.height / 2));
    }

    // First and last date only.
    final first = _text(date(bars ? points.first.$1 : geo.from));
    final last = _text(date(bars ? points.last.$1 : geo.to));
    final dy = geo.plotBottom + 4;
    first.paint(canvas, Offset(geo.left, dy));
    if (points.length > 1 || !bars) last.paint(canvas, Offset(geo.plotRight - last.width, dy));

    final offsets = [
      for (var i = 0; i < points.length; i++) Offset(geo.x(points, i), geo.y(points[i].$2))
    ];

    if (bars) {
      final w = math.min(28.0, math.max(2.0, geo.slotWidth - math.min(6, geo.slotWidth * .3)));
      for (final (i, o) in offsets.indexed) {
        if (points[i].$2 <= 0) continue;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
              Rect.fromLTRB(o.dx - w / 2, o.dy, o.dx + w / 2, geo.plotBottom),
              topLeft: Radius.circular(math.min(4, w / 2)),
              topRight: Radius.circular(math.min(4, w / 2))),
          Paint()..color = i == touched ? colors.plate : colors.ink,
        );
      }
      return;
    }

    if (touched case final i?) {
      canvas.drawLine(Offset(offsets[i].dx, _Geometry.head), Offset(offsets[i].dx, geo.plotBottom),
          Paint()
            ..color = colors.muted
            ..strokeWidth = 1);
    }
    canvas.drawPath(
      Path()..addPolygon(offsets, false),
      Paint()
        ..color = colors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    void dot(Offset o, Color color) {
      canvas.drawCircle(o, 6, Paint()..color = colors.surface);
      canvas.drawCircle(o, 4.5, Paint()..color = color);
    }

    // The latest value carries the red pointer colour of the scales.
    dot(offsets.last, colors.plate);
    if (touched case final i? when i != offsets.length - 1) dot(offsets[i], colors.ink);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
