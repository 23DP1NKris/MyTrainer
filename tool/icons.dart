// Makes every icon of the app from tool/logo.png: dart run tool/icons.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart';

const res = 'android/app/src/main/res';
final night = ColorRgb8(0, 3, 28);

void write(String path, Image i) => File(path)
  ..createSync(recursive: true)
  ..writeAsBytesSync(encodePng(i, level: 9));

/// The logo at [part] of a [size] square whose edges it melts into.
Image onNight(Image logo, int size, double part, {bool melt = true}) {
  final out = Image(width: size, height: size)..clear(night);
  final n = (size * part).round(), at = (size - n) ~/ 2;
  final small = copyResize(logo, width: n, height: n, interpolation: Interpolation.average);
  final fade = n * 0.05;
  for (final p in small) {
    final edge = [p.x, p.y, n - 1 - p.x, n - 1 - p.y].reduce(math.min) / fade;
    final a = melt || n - 1 - p.x < n / 2 ? edge.clamp(0.0, 1.0) : 1.0;
    num mix(num from, num to) => from + (to - from) * a;
    out.setPixelRgb(at + p.x, at + p.y, mix(night.r, p.r), mix(night.g, p.g), mix(night.b, p.b));
  }
  return out;
}

/// White where the logo is bright, clear elsewhere.
Image silhouette(Image logo, int size, double part, {int left = 0}) {
  final out = Image(width: size, height: size, numChannels: 4);
  final n = (size * part).round(), at = (size - n) ~/ 2;
  final white = Image(width: logo.width, height: logo.height, numChannels: 4);
  for (final p in logo) {
    white.setPixelRgba(p.x, p.y, 255, 255, 255, ((p.b - 95) * 255 / 70).clamp(0, 255));
  }
  final cut = copyCrop(white, x: left, y: left ~/ 2, width: 1254 - left, height: 1254 - left);
  final small = copyResize(cut, width: n, height: n, interpolation: Interpolation.average);
  for (final p in small) {
    out.setPixelRgba(at + p.x, at + p.y, 255, 255, 255, p.a);
  }
  return out;
}

void main() {
  final logo = decodePng(File('tool/logo.png').readAsBytesSync())!;
  for (final (name, d) in [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
    // 108 dp, of which launchers show the middle 72.
    final layer = (108 * d).round();
    write('$res/mipmap-$name/ic_launcher_foreground.png', onNight(logo, layer, 0.72));
    write('$res/mipmap-$name/ic_launcher_monochrome.png', silhouette(logo, layer, 0.7));
    write('$res/drawable-$name/ic_notification.png', silhouette(logo, (24 * d).round(), 1, left: 345));
  }
  // Only for Android 8 to 11; one size is enough.
  write('$res/drawable-xxhdpi/splash_logo.png', onNight(logo, 720, 1));
  write('store/icon-512.png', onNight(logo, 512, 1));
  // The picture at the top of a store page, without text.
  final top = Image(width: 1024, height: 500)..clear(night);
  compositeImage(top, onNight(logo, 800, 1, melt: false), dstX: 0, dstY: -146);
  write('store/feature-1024x500.png', top);
}
