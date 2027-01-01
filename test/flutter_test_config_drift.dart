// Pure golden-drift math — no `dart:io`, safe to compile on every platform.
//
// Extracted from `test/flutter_test_config.dart` (issue #604) so the
// desktop-only `dart:io` comparator can live in a separately-imported
// library. The behavior is byte-for-byte the original: same thresholds,
// same 3x3 box blur, same pixel budget.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;

const int _maxChannelDelta = 48;
const double _maxDiffRatio = 0.005;

/// Whether [testPixels] is within the documented drift tolerance of
/// [masterPixels], both premultiplied RGBA buffers of [width] x [height].
///
/// Both images are box-blurred first, then a pixel counts as differing when
/// any channel moved by more than [maxChannelDelta]; the pair is accepted while
/// the differing pixels stay within [maxDiffRatio] of the total.
bool isWithinDrift(
  Uint8List testPixels,
  Uint8List masterPixels,
  int width,
  int height, {
  int maxChannelDelta = _maxChannelDelta,
  double maxDiffRatio = _maxDiffRatio,
}) {
  final blurredTest = _blur(testPixels, width, height);
  final blurredMaster = _blur(masterPixels, width, height);
  var differing = 0;
  for (var i = 0; i < width * height; i++) {
    final offset = i * 4;
    var delta = 0;
    for (var channel = 0; channel < 4; channel++) {
      final diff =
          (blurredTest[offset + channel] - blurredMaster[offset + channel])
              .abs();
      if (diff > delta) delta = diff;
    }
    if (delta > maxChannelDelta) differing++;
  }
  return differing <= width * height * maxDiffRatio;
}

final class _Bitmap {
  _Bitmap(this.width, this.height, this.pixels);

  final int width;
  final int height;

  /// Premultiplied RGBA bytes, row-major.
  final Uint8List pixels;
}

Future<_Bitmap?> _decode(Uint8List bytes) async {
  ui.Codec? codec;
  ui.Image? image;
  try {
    codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    image = frame.image;
    final data = await image.toByteData();
    if (data == null) return null;
    return _Bitmap(
      image.width,
      image.height,
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } on Exception {
    return null;
  } finally {
    image?.dispose();
    codec?.dispose();
  }
}

/// Separable 3x3 box blur over the RGBA channels.
Uint8List _blur(Uint8List source, int width, int height) {
  final horizontal = Uint8List(source.length);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      for (var channel = 0; channel < 4; channel++) {
        var sum = 0;
        var count = 0;
        for (var dx = -1; dx <= 1; dx++) {
          final xx = x + dx;
          if (xx < 0 || xx >= width) continue;
          sum += source[(y * width + xx) * 4 + channel];
          count++;
        }
        horizontal[(y * width + x) * 4 + channel] = sum ~/ count;
      }
    }
  }
  final output = Uint8List(source.length);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      for (var channel = 0; channel < 4; channel++) {
        var sum = 0;
        var count = 0;
        for (var dy = -1; dy <= 1; dy++) {
          final yy = y + dy;
          if (yy < 0 || yy >= height) continue;
          sum += horizontal[(yy * width + x) * 4 + channel];
          count++;
        }
        output[(y * width + x) * 4 + channel] = sum ~/ count;
      }
    }
  }
  return output;
}

/// Decodes [goldenBytes] and [testBytes] and reports whether the golden pair
/// is within the documented drift tolerance. Web-safe: no `dart:io`.
///
/// Same logic the desktop comparator used inline after reading the golden file:
/// identical bytes pass, then decode + dimension + pixel-budget checks.
Future<bool> isGoldenWithinDrift(
  Uint8List testBytes,
  Uint8List goldenBytes,
) async {
  if (listEquals(testBytes, goldenBytes)) return true;
  final test = await _decode(testBytes);
  final master = await _decode(goldenBytes);
  if (test == null || master == null) return false;
  if (test.width != master.width || test.height != master.height) return false;
  return isWithinDrift(test.pixels, master.pixels, test.width, test.height);
}
