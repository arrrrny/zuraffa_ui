import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// Guards the fix for arrrrny/zuraffa_ui#125.
///
/// `analysis_options.yaml` used to carry two `exclude:` keys: one under
/// `analyzer:` and one at the root, which the analyzer never reads. The
/// generated parts therefore stayed in analyzer scope. These tests pin the
/// one-list invariant and the generated-part suffix that keeps the list
/// correct for every zorphy part.
void main() {
  const requiredExcludes = <String>[
    'build/**',
    'android/**',
    '**/*.g.dart',
    '**/*.zorphy.dart',
    '**/*.g.theme.dart',
  ];

  String optionsSource() => File('analysis_options.yaml').readAsStringSync();

  test('analysis_options.yaml declares exactly one exclude key', () {
    final occurrences = RegExp(
      r'^\s*exclude:',
      multiLine: true,
    ).allMatches(optionsSource());

    expect(
      occurrences,
      hasLength(1),
      reason:
          'a second exclude: mapping key silently drops the first list, and a '
          'root-level one is not read by the analyzer at all',
    );
  });

  test('analysis_options.yaml parses without a duplicate mapping key', () {
    // package:yaml throws on a duplicate key in the same mapping, which is
    // exactly the failure mode #125 reports.
    expect(() => loadYaml(optionsSource()), returnsNormally);
  });

  test('the analyzer exclude list covers platform and generated output', () {
    final options = loadYaml(optionsSource()) as YamlMap;

    expect(
      options.containsKey('exclude'),
      isFalse,
      reason: 'the analyzer reads analyzer.exclude, never a root-level one',
    );

    final analyzer = options['analyzer'] as YamlMap;
    final exclude = (analyzer['exclude'] as YamlList).cast<String>();

    expect(exclude, containsAll(requiredExcludes));
  });

  test('every zorphy-generated part uses the .zorphy.dart suffix', () {
    final partDirective = RegExp("^part '([^']+)';", multiLine: true);
    final offenders = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }
      for (final match in partDirective.allMatches(
        entity.readAsStringSync(),
      )) {
        final part = File('${entity.parent.path}/${match.group(1)}');
        if (!part.existsSync()) {
          continue;
        }
        if (!part.readAsStringSync().contains('Zorphy')) {
          continue;
        }
        if (!part.path.endsWith('.zorphy.dart')) {
          offenders.add(part.path);
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'zorphy output is standardized on the .zorphy.dart suffix so one '
          'exclude pattern covers every generated part',
    );
  });
}
