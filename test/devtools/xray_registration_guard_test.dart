// The source-level half of ZFA020: the generated `zfa_xray.dart` seam is the
// only place allowed to register a VM service extension, and it registers
// them inside an `assert` guard. This repo ships no generated seam (zuraffa_ui
// is the library the seam talks to through `ZfaXraySeam`), so the guard here
// is that nothing in `lib/` opens a registration of its own.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every `.dart` file under `lib/` that calls `registerExtension`.
List<String> _seamBypasses() {
  final offenders = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.endsWith('zfa_xray.dart')) continue;
    final source = entity.readAsStringSync();
    if (source.contains('registerExtension')) offenders.add(entity.path);
  }
  return offenders;
}

void main() {
  test('only the generated zfa_xray seam registers extensions', () {
    expect(
      _seamBypasses(),
      isEmpty,
      reason:
          'ext.zuraffa.* registrations belong to the generated '
          'zfa_xray.dart seam, inside its assert guard (ZFA020)',
    );
  });
}
