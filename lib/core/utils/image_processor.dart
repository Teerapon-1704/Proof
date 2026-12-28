import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// Decodes an image, resizes it so the longest side is at most [maxSide] px,
/// and re-encodes as JPEG (quality 80). Re-encoding strips EXIF metadata (GPS,
/// camera info) before upload.
Uint8List processProofPhoto(
  Uint8List rawBytes, {
  int maxSide = 1024,
  int quality = 80,
}) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw const FormatException('Could not decode image bytes.');
  }

  // Bake orientation before resizing/stripping EXIF.
  final oriented = img.bakeOrientation(decoded);

  final img.Image resized;
  if (oriented.width > maxSide || oriented.height > maxSide) {
    if (oriented.width >= oriented.height) {
      resized = img.copyResize(oriented, width: maxSide);
    } else {
      resized = img.copyResize(oriented, height: maxSide);
    }
  } else {
    resized = oriented;
  }

  return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
}
