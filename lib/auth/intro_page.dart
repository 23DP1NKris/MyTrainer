// Three pictures for people who open the app for the first time. One steel
// line runs through them: a scale, then a loaded bar, then a rising trend.
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../common/language_menu.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';

/// Whether the introduction was shown on this phone.
class IntroSeen extends ValueNotifier<bool> {
  IntroSeen() : super(true);
  static const _key = 'intro_seen';

  Future<void> restore() async =>
      value = (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  Future<void> done() async {
    value = true;
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}

final introSeen = IntroSeen();

/// Swiping moves the pictures: [at] is 0 before a page is reached and 1 on it.
double _reached(double page, int i) => ((page - i + 0.65) / 0.65).clamp(0.0, 1.0);

class IntroPage extends StatefulWidget {
  const IntroPage({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> with SingleTickerProviderStateMixin {
  final _pages = PageController();
  late final _opening =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  int _page = 0;
  static const _last = 2;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opening.value > 0 || _opening.isAnimating) return;
    MediaQuery.disableAnimationsOf(context) ? _opening.value = 1 : _opening.forward();
  }

  @override
  void dispose() {
    _pages.dispose();
    _opening.dispose();
    super.dispose();
  }

  double get _at =>
      _pages.hasClients && _pages.position.haveDimensions ? _pages.page ?? 0 : _page.toDouble();

  void _next() {
    if (_page == _last) return widget.onDone();
    MediaQuery.disableAnimationsOf(context)
        ? _pages.jumpToPage(_page + 1)
        : _pages.nextPage(
            duration: const Duration(milliseconds: 750), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        // The pictures are made for a dark background, whatever the theme.
        child: Theme(data: appTheme(Brightness.dark), child: Builder(builder: _screen)),
      );

  Widget _screen(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    String number(num v) => fmt(context, v, decimals: 1);
    final moving = Listenable.merge([_pages, _opening]);
    final pages = [
      (l.introFood, l.introFoodText, () => (number((1850 * _opened).round()), l.unitKcal)),
      (
        l.introTraining,
        l.introTrainingText,
        () => (number(_LinePainter.loaded(_reached(_at, 1))), l.unitKg)
      ),
      (
        l.introProgress,
        l.introProgressText,
        () => ('+${number((25 * _reached(_at, 2)).round() / 2)}', l.unitKg)
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 8, 0),
            child: Row(children: [
              Expanded(child: Text('MyTrainer', style: numberStyle(26, color: c.ink))),
              const LanguageMenuButton(),
              TextButton(
                  onPressed: widget.onDone,
                  style: TextButton.styleFrom(foregroundColor: c.muted),
                  child: Text(l.introSkip)),
            ]),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              // Small screens and large letters need the room for the text.
              final roomy =
                  box.maxHeight > 560 && MediaQuery.textScalerOf(context).scale(10) < 11.5;
              final art = box.maxHeight * (roomy ? 0.68 : 0.56);
              final big = math.min(128.0, art * 0.29);
              return Stack(children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: art,
                  child: ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: moving,
                      builder: (_, _) => CustomPaint(painter: _LinePainter(_at, _opened, c)),
                    ),
                  ),
                ),
                PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final (i, (title, text, value)) in pages.indexed)
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(
                          height: art,
                          width: double.infinity,
                          child: ExcludeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AnimatedBuilder(
                                    animation: moving,
                                    builder: (_, _) {
                                      final (v, unit) = value();
                                      return Text.rich(
                                        TextSpan(children: [
                                          TextSpan(
                                              text: v,
                                              style: numberStyle(big, color: c.ink)
                                                  .copyWith(letterSpacing: -0.05 * big)),
                                          TextSpan(
                                              text: ' $unit',
                                              style: numberStyle(big * 0.4, color: c.muted)),
                                        ]),
                                        textScaler: TextScaler.noScaling,
                                        maxLines: 1,
                                      );
                                    },
                                  ),
                                  const Spacer(),
                                  if (i == 0) _Ways(size: math.min(72.0, art * 0.2)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                    header: true,
                                    child: Text(title, style: numberStyle(roomy ? 54 : 42, color: c.ink))),
                                const SizedBox(height: 10),
                                Text(text,
                                    style: context.text.bodyLarge?.copyWith(color: c.muted)),
                              ],
                            ),
                          ),
                        ),
                      ]),
                  ],
                ),
              ]);
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Row(children: [
              for (var i = 0; i <= _last; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(right: 6),
                  width: i == _page ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: i == _page ? c.ink : c.line, borderRadius: BorderRadius.circular(4)),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _next,
                style: _page == _last
                    ? FilledButton.styleFrom(backgroundColor: c.plate, foregroundColor: Colors.white)
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(_page == _last ? l.introStart : l.introNext),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  double get _opened => Curves.easeOutCubic.transform(_opening.value);
}

/// Voice, photo and barcode: the quick ways to log food.
class _Ways extends StatelessWidget {
  const _Ways({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(children: [
      for (final (i, icon) in const [Icons.mic, Icons.photo_camera, Icons.qr_code_scanner].indexed)
        Container(
          width: size,
          height: size,
          margin: const EdgeInsets.only(right: 12),
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: i == 0 ? c.plate : c.sunken),
          child: Icon(icon, color: Colors.white, size: size * 0.45),
        ),
    ]);
  }
}

/// All three pictures side by side; [page] says which part is on the screen.
class _LinePainter extends CustomPainter {
  _LinePainter(this.page, this.opened, this.c);
  final double page;
  final double opened;
  final AppColors c;

  // Competition plates from the inside out: weight, colour, width, height.
  static final _plates = [
    (25, AppColors.dark.plate, 26.0, 1.0),
    (20, AppColors.dark.protein, 22.0, 1.0),
    (15, AppColors.dark.carbs, 18.0, 0.86),
    (10, AppColors.dark.fat, 14.0, 0.7),
  ];
  static double _on(double load, int i) =>
      Curves.easeOutCubic.transform((load * 2 - i * 0.33).clamp(0.0, 1.0));

  /// The bar and the plates that are already on it, in kilograms.
  static int loaded(double load) => [
        20,
        for (final (i, p) in _plates.indexed)
          if (_on(load, i) > 0.9) p.$1 * 2
      ].reduce((a, b) => a + b);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, y = h * 0.6;
    canvas.clipRect(Offset.zero & size);
    canvas.translate(-page * w, 0);
    final steel = Paint()
      ..color = const Color(0xFFA9B0B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1: the scale with its target zone and the pointer.
    double x(double part) => w * (0.07 + 0.86 * part);
    canvas.drawRect(
        Rect.fromLTRB(x(0.66), y - 30, x(0.84), y), Paint()..color = c.band.withValues(alpha: opened));
    for (var i = 0; i <= 28; i++) {
      final grown = (opened * 1.6 - i / 46).clamp(0.0, 1.0);
      canvas.drawLine(
          Offset(x(i / 28), y),
          Offset(x(i / 28), y - (i % 4 == 0 ? 26 : 14) * grown),
          Paint()
            ..color = c.muted
            ..strokeWidth = 2);
    }
    final p = x(0.75 * opened);
    canvas.drawPath(
        Path()
          ..moveTo(p, y - 12)
          ..lineTo(p - 11, y - 38)
          ..lineTo(p + 11, y - 38)
          ..close(),
        Paint()..color = c.plate);

    // 3: the line rises through the points.
    final start = Offset(w * 2.06, y);
    final points = [
      for (final (px, up) in [(0.22, 0.09), (0.38, 0.05), (0.55, 0.18), (0.72, 0.15), (0.9, 0.36)])
        Offset(w * (2 + px), y - h * up)
    ];
    canvas.drawLine(Offset(-20, y), start, steel);
    final load3 = _reached(page, 2);
    if (load3 > 0) {
      final rise = Path()..moveTo(start.dx, start.dy);
      for (final o in points) {
        rise.lineTo(o.dx, o.dy);
      }
      final PathMetric line = rise.computeMetrics().first;
      canvas.drawPath(line.extractPath(0, line.length * load3), steel..color = c.ink);
      final head = line.getTangentForOffset(line.length * load3)!.position;
      for (final o in points.where((o) => o.dx <= head.dx + 1 && o != points.last)) {
        canvas.drawCircle(o, 8, Paint()..color = c.bg);
        canvas.drawCircle(o, 5, Paint()..color = c.ink);
      }
      canvas.drawCircle(head, 20, Paint()..color = c.plate.withValues(alpha: 0.3));
      canvas.drawCircle(head, 11, Paint()..color = c.plate);
    }

    // 2: the plates slide on from both ends.
    final load = _reached(page, 1);
    for (final side in const [-1.0, 1.0]) {
      double at(double d) => w * 1.5 + side * d;
      var d = w * 0.13;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromPoints(Offset(at(d - 9), y - 15), Offset(at(d), y + 15)),
              const Radius.circular(3)),
          Paint()..color = steel.color = const Color(0xFFA9B0B8));
      d += 3;
      for (final (i, (_, color, width, height)) in _plates.indexed) {
        final on = _on(load, i);
        final away = (1 - on) * w * 0.25;
        final half = h * 0.27 * height;
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromPoints(Offset(at(d + away), y - half), Offset(at(d + away + width), y + half)),
                const Radius.circular(5)),
            Paint()..color = color.withValues(alpha: on));
        d += width + 3;
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.page != page || old.opened != opened || old.c != c;
}
