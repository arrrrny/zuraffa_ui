// Token/icon vocabulary parity guard (issue #494).
//
// Locks the closed vocabularies the JSON schema advertises to the theme and
// icon registries that resolve them, so adding a token or icon on only one
// side fails here instead of shipping a dead name at render time:
//  - `uiDesignTokenNames` (schema) == the color-token keys `ZfaThemeTokens`
//    exposes;
//  - `uiSupportedIcons` (schema) == the Lucide map keys in
//    `lib/src/utils/lucide_icon.dart`, camelCase -> kebab-case.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';

String _camelToKebab(String name) => name
    .splitMapJoin(
      RegExp('[A-Z]'),
      onMatch: (m) => '-${m[0]!.toLowerCase()}',
      onNonMatch: (m) => m,
    )
    .replaceFirst(RegExp('^-'), '');

/// The curated Lucide map's keys, parsed out of the source: `_buildLucideMap`
/// is private, and the wire vocabulary must match it exactly. The file is
/// located relative to the repo root (walked up from the cwd) so the test does
/// not depend on Flutter's working directory.
Set<String> _lucideMapKeysFromSource() {
  final path = _repoFile('lib/src/utils/lucide_icon.dart');
  final source = File(path).readAsStringSync();
  final fnStart = source.indexOf('_buildLucideMap');
  expect(
    fnStart,
    greaterThanOrEqualTo(0),
    reason: 'could not locate _buildLucideMap in $path',
  );
  // The map literal closes at the first '};' after the function signature.
  final bodyEnd = source.indexOf('};', fnStart);
  expect(
    bodyEnd,
    greaterThan(fnStart),
    reason: 'could not locate the _buildLucideMap map literal in $path',
  );
  final body = source.substring(fnStart, bodyEnd);
  final keys = <String>{
    for (final m in RegExp(
      r"'([A-Za-z0-9]+)'\s*:\s*LucideIcons\.",
    ).allMatches(body))
      _camelToKebab(m.group(1)!),
  };
  return keys;
}

/// Walks up from [Directory.current] until [relative] exists, returning its
/// absolute path; fails loudly if the repo root is not found.
String _repoFile(String relative) {
  var dir = Directory.current;
  while (true) {
    final candidate = '${dir.path}/$relative';
    if (File(candidate).existsSync()) return candidate;
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError(
        'could not locate $relative above ${Directory.current.path}',
      );
    }
    dir = parent;
  }
}

void main() {
  test('uiSupportedIcons matches the Lucide map keys', () {
    expect(_lucideMapKeysFromSource(), uiSupportedIcons.toSet());
  });

  test('uiDesignTokenNames matches the ZfaThemeTokens color keys', () {
    expect(
      ZfaThemeTokens.defaultTokens.colors.keys.toSet(),
      uiDesignTokenNames.toSet(),
    );
  });
}
