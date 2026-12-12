import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'flutter_test_config.dart';

void main() {
  const width = 100;
  const height = 100;
  const pixelCount = width * height;

  Uint8List solid(int value) =>
      Uint8List(pixelCount * 4)..fillRange(0, pixelCount * 4, value);

  group('isWithinDrift', () {
    test('accepts identical images', () {
      final master = solid(128);
      final test = Uint8List.fromList(master);

      expect(isWithinDrift(test, master, width, height), isTrue);
    });

    test('accepts drift below the thresholds', () {
      final master = solid(128);
      final test = Uint8List.fromList(master);
      // One channel +40 on 0.1% of the pixels: after the blur this is well
      // under the per-channel delta and the pixel budget.
      for (var i = 0; i < pixelCount ~/ 1000; i++) {
        test[i * 4] = master[i * 4] + 40;
      }

      expect(isWithinDrift(test, master, width, height), isTrue);
    });

    test('rejects a genuinely different pair', () {
      expect(isWithinDrift(solid(0), solid(255), width, height), isFalse);
    });
  });
}
