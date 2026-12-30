import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/theme/layout.dart';

void main() {
  Future<EdgeInsets> padding(WidgetTester t, Size size, [EdgeInsets system = EdgeInsets.zero]) async {
    late EdgeInsets p;
    await t.pumpWidget(MediaQuery(
      data: MediaQueryData(size: size, padding: system),
      child: Builder(builder: (context) {
        p = pagePadding(context);
        return const SizedBox();
      }),
    ));
    return p;
  }

  testWidgets('page margins follow the screen', (t) async {
    expect((await padding(t, const Size(320, 640))).left, 12);
    expect((await padding(t, const Size(393, 852))).left, 16);
    final tablet = await padding(t, const Size(1024, 1366));
    expect(1024 - tablet.horizontal, maxContentWidth);
  });

  testWidgets('the system bar and a cutout stay free', (t) async {
    expect((await padding(t, const Size(393, 852), const EdgeInsets.only(bottom: 48))).bottom, 72);
    final p = await padding(t, const Size(640, 360), const EdgeInsets.only(left: 44));
    expect(p.left, 56);
    expect(p.right, 24);
  });
}
