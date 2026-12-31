// Shared building blocks.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'app_theme.dart';
import 'icons.dart';

/// "1 450", "62,5": number format of the current language.
String fmt(BuildContext context, num v, {int decimals = 0, bool fixed = false}) {
  final f = NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
    ..minimumFractionDigits = fixed ? decimals : 0
    ..maximumFractionDigits = decimals;
  return f.format(v);
}

/// White surface that groups related content.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 0, 0),
        // As tall as a button, so titles with and without one look alike.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Expanded(
                child: Semantics(header: true, child: Text(text, style: context.text.titleMedium))),
            ?trailing,
          ]),
        ),
      );
}

/// Explains an empty screen or section and offers the next step.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(children: [
          Text(text,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: context.colors.muted)),
          if (action != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ]),
      );
}

/// Shown to a new user in place of empty lists: one step to begin with.
class FirstStep extends StatelessWidget {
  const FirstStep(
      {super.key,
      required this.glyph,
      required this.title,
      required this.text,
      required this.action,
      required this.onAction});
  final Glyph glyph;
  final String title;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.plate),
            child: ExcludeSemantics(
                child: GlyphIcon(glyph, color: Colors.white, size: 30, filled: true)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
              const SizedBox(height: 2),
              Text(text, style: context.text.bodyMedium?.copyWith(color: c.muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        FilledButton(onPressed: onAction, child: Text(action, textAlign: TextAlign.center)),
      ]),
    );
  }
}

/// The app's signature: a value on a ruled scale, like the beam of a weighing
/// scale. The pointer shows the value, the shaded zone the ±10 % target.
class BeamScale extends StatelessWidget {
  const BeamScale({
    super.key,
    required this.value,
    required this.max,
    required this.minorStep,
    required this.majorStep,
    this.goal,
    this.tolerance = 0.1,
    this.color,
    this.semanticsLabel,
  });

  final double value;
  final double max;
  final double minorStep;
  final double majorStep;
  final double? goal;
  final double tolerance;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = context.text.labelSmall!.copyWith(color: c.muted, fontFamily: numberFont);
    final scaler = MediaQuery.textScalerOf(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: still ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          size: Size(double.infinity, 44 + scaler.scale(14)),
          painter: _BeamPainter(
            value: v,
            max: max,
            minor: minorStep,
            major: majorStep,
            goal: goal,
            tolerance: tolerance,
            fill: color ?? c.ink,
            colors: c,
            label: label,
            scaler: scaler,
            format: (n) => fmt(context, n),
          ),
        ),
      ),
    );
  }
}

class _BeamPainter extends CustomPainter {
  _BeamPainter({
    required this.value,
    required this.max,
    required this.minor,
    required this.major,
    required this.goal,
    required this.tolerance,
    required this.fill,
    required this.colors,
    required this.label,
    required this.scaler,
    required this.format,
  });

  final double value, max, minor, major, tolerance;
  final double? goal;
  final Color fill;
  final AppColors colors;
  final TextStyle label;
  final TextScaler scaler;
  final String Function(double) format;

  @override
  void paint(Canvas canvas, Size size) {
    const barTop = 12.0, barH = 14.0;
    const barBottom = barTop + barH;
    double x(double v) => (v / max).clamp(0.0, 1.0) * size.width;
    final track = RRect.fromLTRBR(0, barTop, size.width, barBottom, const Radius.circular(3));
    canvas.drawRRect(track, Paint()..color = colors.sunken);
    canvas.save();
    canvas.clipRRect(track);
    if (goal != null) {
      canvas.drawRect(
          Rect.fromLTRB(x(goal! * (1 - tolerance)), barTop, x(goal! * (1 + tolerance)), barBottom),
          Paint()..color = colors.band);
    }
    canvas.drawRect(Rect.fromLTRB(0, barTop, x(value), barBottom), Paint()..color = fill);
    canvas.restore();

    final tick = Paint()
      ..color = colors.muted
      ..strokeWidth = 1;
    final steps = (max / minor).floor();
    var free = double.negativeInfinity;
    // The last label always fits; one that would touch it is left out.
    double labelWidth(double v) => (TextPainter(
            text: TextSpan(text: format(v), style: label),
            textDirection: TextDirection.ltr,
            textScaler: scaler)
          ..layout())
        .width;
    final lastLeft = size.width - labelWidth((max / major).floor() * major);
    for (var i = 0; i <= steps; i++) {
      final v = i * minor;
      final isMajor = (v / major - (v / major).round()).abs() < 1e-6;
      final px = x(v).clamp(0.5, size.width - 0.5);
      canvas.drawLine(Offset(px, barBottom + 3), Offset(px, barBottom + (isMajor ? 12 : 7)),
          tick..color = isMajor ? colors.muted : colors.line);
      if (isMajor) {
        final tp = TextPainter(
            text: TextSpan(text: format(v), style: label),
            textDirection: TextDirection.ltr,
            textScaler: scaler)
          ..layout();
        final left = (px - tp.width / 2).clamp(0.0, size.width - tp.width);
        final isLast = v + major > max + 1e-6;
        if (left < free + 4 || (!isLast && left + tp.width + 4 > lastLeft && x(max) - px < major / max * size.width + 1)) {
          continue;
        }
        free = left + tp.width;
        tp.paint(canvas, Offset(left, barBottom + 14));
      }
    }

    // The pointer sits on the beam and moves along it.
    final px = x(value).clamp(6.0, size.width - 6);
    final pointer = Path()
      ..moveTo(px - 6, 0)
      ..lineTo(px + 6, 0)
      ..lineTo(px + 6, 5)
      ..lineTo(px, barTop + 1)
      ..lineTo(px - 6, 5)
      ..close();
    canvas.drawPath(pointer, Paint()..color = colors.plate);
    canvas.drawLine(Offset(px, barTop), Offset(px, barBottom),
        Paint()
          ..color = colors.plate
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_BeamPainter o) =>
      o.value != value || o.max != max || o.goal != goal || o.colors != colors || o.fill != fill;
}

/// One nutrient: name, "95 / 150 g" and a bar.
class NutrientBar extends StatelessWidget {
  const NutrientBar({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
    required this.color,
  });
  final String label;
  final double value;
  final int? goal;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final g = goal ?? 0;
    return MergeSemantics(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
          Text(label, style: context.text.bodyMedium),
          Text.rich(TextSpan(children: [
            TextSpan(text: fmt(context, value), style: numberStyle(17, color: c.ink)),
            TextSpan(
                text: goal == null ? ' $unit' : ' / ${fmt(context, g)} $unit',
                style: numberStyle(15, color: c.muted, weight: FontWeight.w400)),
          ])),
        ]),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 6,
            child: Stack(children: [
              Positioned.fill(child: ColoredBox(color: c.sunken)),
              FractionallySizedBox(
                widthFactor: g == 0 ? 0 : math.min(1, value / g),
                child: SizedBox.expand(child: ColoredBox(color: color)),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// A number with an arrow, e.g. how much an index changed.
class ChangeMark extends StatelessWidget {
  const ChangeMark(this.change, {super.key});
  final int change;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '${change > 0 ? '+' : '−'}${change.abs()}',
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(change > 0 ? Icons.arrow_upward : Icons.arrow_downward, size: 15, color: c.muted),
        Text('${change.abs()}', style: numberStyle(17, color: c.muted)),
      ]),
    );
  }
}
