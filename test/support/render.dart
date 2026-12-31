// Renders a screen with real fonts to a PNG in the folder given by
// --dart-define=SHOTS=…; without it the test only checks the layout.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/common/sounds.dart';

const shots = String.fromEnvironment('SHOTS');

/// Counts instead of playing.
class SilentSounds extends Sounds {
  int played = 0;
  @override
  Future<void> prepare() async {}
  @override
  Future<void> plates() async => played++;
  @override
  Future<void> stop() async {}
}

Future<void> loadFonts() async {
  sounds = SilentSounds();
  final root = Platform.environment['FLUTTER_ROOT'] ?? 'C:/src/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final file = File(f.contains('/') ? f : '$dir/$f');
      if (file.existsSync()) {
        loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
    }
    await loader.load();
  }

  await load('SofiaSans', ['assets/fonts/SofiaSans.ttf']);
  await load('SofiaSansExtraCondensed', ['assets/fonts/SofiaSansExtraCondensed.ttf']);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

Future<void> show(WidgetTester tester, String name, Widget app,
    {Size size = const Size(392, 850), double textScale = 1}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: app));
  await tester.pumpAndSettle();
  await save(tester, key, name);
}

Future<void> save(WidgetTester tester, GlobalKey key, String name) async {
  if (shots.isEmpty) return;
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// A picture of what is open now, with sheets and dialogs.
Future<void> capture(WidgetTester tester, String name) =>
    save(tester, tester.widget<RepaintBoundary>(find.byType(RepaintBoundary).first).key! as GlobalKey, name);
