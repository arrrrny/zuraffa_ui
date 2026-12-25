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
    // Zorphy stamps generated output with a header as the first non-empty line;
    // hand-written parts that only reference Zorro annotations/types do not
    // carry it, so they are not generated output (#125 guards generated parts,
    // not any part mentioning Zorro).
    const generatedHeader = '// dart format width=80';
    // Zorphy-specific generated markers (the value/bounded-wire interfaces and
    // lenses the codegen emits). Theme-generated `.g.theme.dart` parts carry
    // the header but not these; hand-written parts carry neither — so only
    // genuine zorphy output is treated as generated (#125 guards zorphy parts).
    final zorphyMarkers = RegExp(
      'ZorphyValueBase|ZorphyBoundedWireEncodable|'
      'ZorphyLens|ZorroLens|ZorphyValue',
    );
    bool isZorphyGenerated(String content) =>
        content.trimLeft().startsWith(generatedHeader) &&
        zorphyMarkers.hasMatch(content);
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
        if (!isZorphyGenerated(part.readAsStringSync())) {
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
