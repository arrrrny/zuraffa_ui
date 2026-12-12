// Release guard: the production dependency graph must never carry the test
// SDK, and no shipped `lib/` file may import it.
//
// `flutter_test` pulls the whole Flutter test runner into every consumer's
// production build graph when it sits in `dependencies:` (ZUI-33-01,
// arrrrny/zuraffa_ui#153). The testing surface lives in the sibling
// `zuraffa_ui_testing` package; `lib/` stays test-runner free.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  test('pubspec dependencies never declare flutter_test', () {
    final pubspec =
        loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    final dependencies = pubspec['dependencies'] as YamlMap?;

    expect(
      dependencies?.keys,
      isNot(contains('flutter_test')),
      reason:
          'flutter_test is a test-only SDK package: declare it in '
          'dev_dependencies, never dependencies.',
    );
    expect(
      (pubspec['dev_dependencies'] as YamlMap?)?.containsKey('flutter_test'),
      isTrue,
      reason: 'the package test suite still needs flutter_test as a dev dep.',
    );
  });

  test('the testing package shares the root package version', () {
    final root = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    final testing =
        loadYaml(
              File(
                'packages/zuraffa_ui_testing/pubspec.yaml',
              ).readAsStringSync(),
            )
            as YamlMap;

    expect(
      testing['version'],
      root['version'],
      reason:
          'the sibling testing package ships with zuraffa_ui: keep both '
          'pubspec versions in lockstep (the fleet mono-version).',
    );
  });

  test('no lib/ file imports package:flutter_test', () {
    final import = RegExp(r'''import\s+['"]package:flutter_test/''');
    final offenders = <String>[
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            import.hasMatch(entity.readAsStringSync()))
          entity.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'test-runner code must live in test/ or the zuraffa_ui_testing '
          'package, never under lib/: ${offenders.join(', ')}',
    );
  });
}
