import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards arrrrny/zuraffa_ui#532.
///
/// `packages/zuraffa_ast` is a pure-Dart workspace member that the root
/// `mutation-scope.xml` explicitly exempts ("sweeping the member needs its own
/// manifest and a `lib-path` of packages/zuraffa_ast/lib"). This test pins
/// that the package now carries its own manifest listing every non-generated
/// `lib` file — generated `*.zorphy.dart` / `*.g.dart` excluded per the issue's
/// Non Goals — and that `.github/workflows/mutation.yml` wires it in with the
/// package `lib-path`.
///
/// The manifest is compared against the files actually on disk (not a hardcoded
/// list), so adding a lib file without updating the manifest fails here, and a
/// manifest entry that names no file on disk is a ghost and fails too.
const String _packageDir = 'packages/zuraffa_ast';
const String _manifestPath = '$_packageDir/mutation-scope.xml';
const String _coverageFloorPath = '$_packageDir/coverage-floor.txt';
const String _workflowPath = '.github/workflows/mutation.yml';

final RegExp _generated = RegExp(r'\.(?:zorphy|g)\.dart$');

/// Every non-generated Dart file under `packages/zuraffa_ast/lib`, repo-relative
/// and normalized — the exact set the manifest must name (#532: 37 files,
/// 0/37 -> guarded).
Set<String> _expectedLibFiles() {
  final files = <String>{};
  for (final entity in Directory(
    '$_packageDir/lib',
  ).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (_generated.hasMatch(entity.path)) continue; // generated: out of scope
    files.add(entity.path.replaceAll(r'\', '/'));
  }
  return files;
}

/// The `<files>` block's `<file>` entries — the same namespace the gate
/// resolves (repo-root-relative; `zuraffa_mutation_gate` resolves entries with
/// `File(file)` from the repo root, never re-rooted into `lib/`).
Set<String> _manifestEntries(String xml) {
  final filesBlock = RegExp(
    '<files>(.*?)</files>',
    dotAll: true,
  ).firstMatch(xml);
  if (filesBlock == null) return <String>{};
  return RegExp(
    '<file>([^<]*)</file>',
  ).allMatches(filesBlock.group(1)!).map((m) => m.group(1)!.trim()).toSet();
}

void main() {
  test(
    'packages/zuraffa_ast/mutation-scope.xml exists and is wired in mutation.yml',
    () {
      expect(
        File(_manifestPath).existsSync(),
        isTrue,
        reason: '$_manifestPath must exist (the issue #532 deliverable)',
      );
      final xml = File(_manifestPath).readAsStringSync();
      expect(xml, contains('<mutations'));
      expect(xml, contains('<files>'));

      final entries = _manifestEntries(xml);
      final expected = _expectedLibFiles();

      // Non Goals: generated parts are never scoped.
      expect(
        entries.where(_generated.hasMatch),
        isEmpty,
        reason:
            'generated *.zorphy.dart / *.g.dart must not be in the manifest',
      );

      // Ghost entries: an entry naming no file on disk sweeps nothing.
      expect(
        entries.where((p) => !File(p).existsSync()),
        isEmpty,
        reason: 'manifest entries must exist on disk (repo-relative paths)',
      );

      // Covers every non-generated lib file and nothing more.
      expect(
        entries,
        expected,
        reason:
            'manifest must cover exactly the ${expected.length} non-generated '
            'lib files (missing: ${expected.difference(entries).toList()}, '
            'extra: ${entries.difference(expected).toList()})',
      );

      // Wired into the workflow with the package lib-path.
      final workflow = File(_workflowPath).readAsStringSync();
      expect(
        workflow,
        contains(_manifestPath),
        reason: 'mutation.yml must run the package manifest',
      );
      expect(
        workflow,
        contains('--lib-path $_packageDir/lib'),
        reason: 'mutation.yml must pass the package lib-path to the gate',
      );
    },
  );

  test(
    'packages/zuraffa_ast/coverage-floor.txt exists with a positive integer floor',
    () {
      expect(
        File(_coverageFloorPath).existsSync(),
        isTrue,
        reason: '$_coverageFloorPath must exist',
      );
      final value = File(_coverageFloorPath).readAsStringSync().trim();
      expect(
        RegExp(r'^\d+$').hasMatch(value),
        isTrue,
        reason: 'coverage floor must be a non-negative integer, got "$value"',
      );
      expect(int.parse(value), greaterThan(0));
    },
  );
}
