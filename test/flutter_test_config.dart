// Directory-level test configuration (issue #604).
//
// Web-safe by construction. The desktop-only `dart:io` golden-drift comparator
// lives in `flutter_test_config_io.dart`, which is imported only when
// `dart.library.io` is available (the Dart VM). On web the `dart:io`-free
// passthrough is used, so no `dart:io` / `LocalFileComparator.basedir`
// reference is compiled on the web platform. On the VM the behavior is
// unchanged: Linux keeps the stock exact comparator, every other platform
// wraps it in the drift-tolerant comparator (see
// `flutter_test_config_io.dart`). The pure drift math is shared in
// `flutter_test_config_drift.dart`.
//
// The committed golden images are Linux artefacts (see `PUBLISH.md`): they were
// generated on `ubuntu-latest`, and macOS/Windows rasterize glyphs and edges
// through a different text and antialiasing backend, so a byte-exact comparison
// can never pass there. Regenerating them off Linux would flip the mismatch
// onto CI instead, so this config leaves Linux exact and gives every other
// host a narrow, documented drift tolerance (tracked in issue #7).
//
// A golden passes the tolerance when:
//
//  * both images have the same dimensions;
//  * after a 3x3 box blur (so a subpixel edge shift cannot register as a hard
//    difference), at most 0.5% of the pixels have any channel differing by
//    more than 48.
//
// Measured on this repo's drift: the worst failing golden (a checkbox) is
// 0.05% after blur, while a genuinely different golden pair (checkbox on vs
// off) is 5%+, so the tolerance separates platform drift from real change by
// two orders of magnitude. Anything past it falls through to the stock
// comparator and fails with its usual diff report.

import 'dart:async';

import 'flutter_test_config_web.dart'
    if (dart.library.io) 'flutter_test_config_io.dart';

export 'flutter_test_config_drift.dart';

/// Directory-level test entry point (called by `flutter test`).
Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    configureTestExecutable(testMain);
