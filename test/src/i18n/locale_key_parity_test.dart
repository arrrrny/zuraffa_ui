// Full key parity across every shipped locale catalog.
//
// `en.i18n.yaml` is the source catalog: every other `lib/src/i18n/*.i18n.yaml`
// must carry exactly the same leaf keys, so a new English string cannot land
// English-only and silently fall back to English for every other market
// (arrrrny/zuraffa_ui#264).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

const _i18nDirectory = 'lib/src/i18n';
const _catalogPattern = '.i18n.yaml';
const _baseLocale = 'en';

/// Flattens a catalog into dotted leaf keys (`input.invalidValue`).
Set<String> _leafKeys(Object? node, [String prefix = '']) {
  if (node is! YamlMap) {
    return <String>{prefix};
  }
  return <String>{
    for (final entry in node.entries)
      ..._leafKeys(
        entry.value,
        prefix.isEmpty ? '${entry.key}' : '$prefix.${entry.key}',
      ),
  };
}

List<File> _catalogs() =>
    Directory(_i18nDirectory)
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith(_catalogPattern))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

String _localeOf(File catalog) => catalog.uri.pathSegments.last.substring(
  0,
  catalog.uri.pathSegments.last.length - _catalogPattern.length,
);

void main() {
  test('every locale catalog carries exactly the base locale keys', () {
    final catalogs = _catalogs();
    expect(
      catalogs,
      hasLength(greaterThan(1)),
      reason: 'no locale catalogs found under $_i18nDirectory',
    );

    const basePath = '$_i18nDirectory/$_baseLocale$_catalogPattern';
    final base = _leafKeys(loadYaml(File(basePath).readAsStringSync()));
    expect(base, isNotEmpty, reason: '$basePath has no leaf keys');

    final drift = <String>[];
    for (final catalog in catalogs) {
      final locale = _localeOf(catalog);
      if (locale == _baseLocale) {
        continue;
      }
      final keys = _leafKeys(loadYaml(catalog.readAsStringSync()));
      final missing = base.difference(keys).toList()..sort();
      final extra = keys.difference(base).toList()..sort();
      if (missing.isNotEmpty) {
        drift.add('$locale is missing: ${missing.join(', ')}');
      }
      if (extra.isNotEmpty) {
        drift.add('$locale has extra: ${extra.join(', ')}');
      }
    }

    expect(
      drift,
      isEmpty,
      reason:
          'locale catalogs drifted from $_baseLocale$_catalogPattern; '
          'every key must exist in every locale:\n${drift.join('\n')}',
    );
  });
}
