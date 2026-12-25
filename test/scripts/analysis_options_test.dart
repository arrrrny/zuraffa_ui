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

/// Matches every `part '<path>';` directive (`part of` does not match).
final _partDirective = RegExp("^part '([^']+)';", multiLine: true);

/// The preamble the zorphy generator writes at the top of every generated
/// part. Verified against the tree: every `.zorphy.dart` part starts with it
/// and no hand-written part file does (arrrrny/zuraffa_ui#328).
///
/// The header tolerates additional `// ignore_for_file:` lines before the
/// `type=lint` one, since generator variants carry them (e.g.
/// `example/lib/product.zorphy.dart` has `// ignore_for_file: UNNECESSARY_CAST`
/// first). Broadening this is what keeps the rule from silently treating a
/// generated part as hand-written when the variant lands in root `lib`.
final _zorphyHeader = RegExp(
  r"^// dart format width=80\npart of '[^']*';\n\n"
  r"(?:// ignore_for_file: [^\n]*\n)*"
  r"// ignore_for_file: type=lint",
);

/// Builds a throwaway package tree in a temp dir and returns its absolute
/// root, so the scan logic can be exercised on synthetic fixtures (#328).
String _fixtureTree(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('zuraffa_ui_328_');
  files.forEach((path, content) {
    final file = File('${root.path}/$path');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  });
  return root.path;
}

/// The paths under [root] of zorphy-generated parts that are missing the
/// `.zorphy.dart` suffix.
///
/// A part counts as generated only when it carries [_zorphyHeader]; a
/// hand-written part that merely mentions Zorphy types is not generated output
/// and is not an offender (arrrrny/zuraffa_ui#328).
List<String> _missingSuffixOffenders(String root) {
  final offenders = <String>[];
  for (final entity in Directory(root).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    for (final match in _partDirective.allMatches(entity.readAsStringSync())) {
      final part = File('${entity.parent.path}/${match.group(1)}');
      if (!part.existsSync()) continue;
      if (!_zorphyHeader.hasMatch(part.readAsStringSync())) continue;
      if (part.path.endsWith('.zorphy.dart')) continue;
      offenders.add(part.path);
    }
  }
  return offenders;
}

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
    expect(
      _missingSuffixOffenders('lib'),
      isEmpty,
      reason:
          'zorphy output is standardized on the .zorphy.dart suffix so one '
          'exclude pattern covers every generated part',
    );
  });

  test('hand-written Zorphy-referencing part is not an offender (#328)', () {
    // The #300 scenario: a hand-written part split out of a library that
    // references Zorphy types. It is not generated output, so it must not be
    // required to carry the .zorphy.dart suffix.
    final root = _fixtureTree({
      'library.dart': "part 'hand_written.dart';\n",
      'hand_written.dart':
          "part of 'library.dart';\n\n"
          '// Hand-written resolver split out of the library (not generated).\n'
          'class HandWrittenResolver {\n'
          '  void resolve(ZorphyEntityBase target) => target;\n'
          '}\n',
    });
    addTearDown(() => Directory(root).deleteSync(recursive: true));

    expect(
      _missingSuffixOffenders(root),
      isEmpty,
      reason:
          'a hand-written part mentioning Zorphy types is not generated output '
          'and must not be flagged for lacking the .zorphy.dart suffix',
    );
  });

  test('negative control: a generated part missing the .zorphy.dart suffix '
      'is still an offender (#328)', () {
    final root = _fixtureTree({
      'library.dart': "part 'gen_missing_suffix.dart';\n",
      'gen_missing_suffix.dart':
          '// dart format width=80\n'
          "part of 'library.dart';\n"
          '\n'
          '// ignore_for_file: type=lint\n'
          'final class GenWidget implements ZorphyEntityBase {}\n',
    });
    addTearDown(() => Directory(root).deleteSync(recursive: true));

    expect(
      _missingSuffixOffenders(root),
      contains('$root/gen_missing_suffix.dart'),
      reason:
          'a genuinely generated part must still carry the .zorphy.dart '
          'suffix',
    );
  });

  test('every .zorphy.dart part carries the zorphy generated header', () {
    // Guards the marker itself: if the generator header ever changes this
    // fails loudly instead of silently treating generated parts as
    // hand-written (#328).
    final missing = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.zorphy.dart')) continue;
      if (!_zorphyHeader.hasMatch(entity.readAsStringSync())) {
        missing.add(entity.path);
      }
    }
    expect(
      missing,
      isEmpty,
      reason:
          'every .zorphy.dart part must carry the zorphy generated header '
          'so the suffix rule keys off the header, not a Zorphy mention',
    );
  });
}
