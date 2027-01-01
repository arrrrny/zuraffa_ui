// Desktop (VM) golden-drift comparator — `dart:io` only.
//
// Compiled on the Dart VM exclusively (imported from
// `flutter_test_config.dart` under the `dart.library.io` conditional import),
// never on web. Holds the `LocalFileComparator` / `File.basedir` handling that
// the web `LocalFileComparator` does not have (issue #604).
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'flutter_test_config_drift.dart' show isGoldenWithinDrift;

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
    return await isGoldenWithinDrift(testBytes, goldenBytes);
  }
}

/// VM test entry: leaves Linux exact, wraps the stock comparator in the
/// drift-tolerant one on every other platform, then runs the tests.
Future<void> configureTestExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;
  if (!Platform.isLinux && comparator is LocalFileComparator) {
    goldenFileComparator = _DriftTolerantComparator(comparator);
  }
  await testMain();
}
