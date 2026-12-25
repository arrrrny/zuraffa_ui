import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Directory-level test configuration.
///
/// The committed golden images are Linux artefacts (see `PUBLISH.md`): they
/// were generated on `ubuntu-latest`, and macOS/Windows rasterize glyphs and
/// edges through a different text and antialiasing backend, so a byte-exact
/// comparison can never pass there. Regenerating them off Linux would flip the
/// mismatch onto CI instead, so this file leaves Linux exact and gives every
/// other host a narrow, documented drift tolerance (tracked in issue #7).
///
/// A golden passes the tolerance when:
///
///  * both images have the same dimensions;
///  * after a 3x3 box blur (so a subpixel edge shift cannot register as a hard
///    difference), at most 0.5% of the pixels have any channel differing by
///    more than 48.
///
/// Measured on this repo's drift: the worst failing golden (a checkbox) is
/// 0.05% after blur, while a genuinely different golden pair (checkbox on vs
/// off) is 5%+, so the tolerance separates platform drift from real change by
/// two orders of magnitude. Anything past it falls through to the stock
/// comparator and fails with its usual diff report.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;
  if (!Platform.isLinux && comparator is LocalFileComparator) {
    goldenFileComparator = _DriftTolerantComparator(comparator);
  }
  await testMain();
}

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

final class _DriftTolerantComparator extends GoldenFileComparator {
  _DriftTolerantComparator(this._inner);

  final LocalFileComparator _inner;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    if (await _isWithinDrift(imageBytes, golden)) return true;
    return await _inner.compare(imageBytes, golden);
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) =>
      _inner.update(golden, imageBytes);

  Future<bool> _isWithinDrift(Uint8List testBytes, Uri golden) async {
    final goldenFile = File.fromUri(_inner.basedir.resolve(golden.path));
    if (!goldenFile.existsSync()) return false;
    final goldenBytes = await goldenFile.readAsBytes();
    if (listEquals(testBytes, goldenBytes)) return true;
    final test = await _decode(testBytes);
    final master = await _decode(goldenBytes);
    if (test == null || master == null) return false;
    if (test.width != master.width || test.height != master.height) {
      return false;
    }
    return isWithinDrift(test.pixels, master.pixels, test.width, test.height);
  }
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
