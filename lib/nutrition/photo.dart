// Prepares a food photo for recognition: JPEG, at most 1280 px on the longer
// side and 1 MB, without metadata such as the location (chapter 3.1).
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

const maxPhotoBytes = 10 * 1024 * 1024;

/// Null when the file isn't a JPEG or PNG up to 10 MB (KĻ-15).
Future<Uint8List?> preparePhoto(Uint8List bytes) =>
    bytes.length > maxPhotoBytes ? Future.value() : compute(reducePhoto, bytes);

Uint8List? reducePhoto(Uint8List bytes) {
  final img.Image? decoded;
  try {
    final jpeg = bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8;
    final png = bytes.length > 4 && bytes[0] == 0x89 && bytes[1] == 0x50;
    if (!jpeg && !png) return null;
    decoded = jpeg ? img.decodeJpg(bytes) : img.decodePng(bytes);
  } catch (_) {
    return null;
  }
  if (decoded == null) return null;
  // Turn the picture upright before the rotation tag is removed.
  var photo = img.bakeOrientation(decoded);
  if (photo.width > 1280 || photo.height > 1280) {
    photo = photo.width >= photo.height
        ? img.copyResize(photo, width: 1280, interpolation: img.Interpolation.average)
        : img.copyResize(photo, height: 1280, interpolation: img.Interpolation.average);
  }
  photo.exif = img.ExifData();
  photo.iccProfile = null;
  for (var quality = 85; quality >= 40; quality -= 15) {
    final out = img.encodeJpg(photo, quality: quality);
    if (out.length <= 1024 * 1024) return out;
  }
  return img.encodeJpg(img.copyResize(photo, width: photo.width ~/ 2), quality: 60);
}
