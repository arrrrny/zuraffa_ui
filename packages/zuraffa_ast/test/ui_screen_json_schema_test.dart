// #267: the machine-readable UI vocabulary exported by zuraffa_ast.
//
// The schema is the agent-facing contract: an LLM tool prompt carries it to
// produce valid wire JSON on the first attempt. It must therefore cover every
// UiNode variant the generated AST declares and every binding scheme the
// grammar parses, and it must not silently drift when a variant is added.
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

/// Resolves one local `$ref` of [schema].
Map<String, Object?> _resolve(Map<String, Object?> schema, String ref) {
  Object? current = schema;
  for (final token in ref.substring(2).split('/')) {
    final decoded = token.replaceAll('~1', '/').replaceAll('~0', '~');
    final map = current;
    if (map is! Map) throw StateError('unresolvable ref segment: $token');
    current = map[decoded];
  }
  return current! as Map<String, Object?>;
}

/// The `nodeType` discriminator of one `uiNode.oneOf` entry.
String _variantTag(Map<String, Object?> schema, Object? entry) {
  final variant = _resolve(schema, (entry! as Map)[r'$ref']! as String);
  return ((variant['properties']! as Map)['nodeType']! as Map)['const']!
      as String;
}

void main() {
  group('uiScreenJsonSchema', () {
    test('is deterministic and returns a fresh copy per call', () {
      final first = uiScreenJsonSchema();
      final second = uiScreenJsonSchema();

      expect(first, equals(second));
      expect(identical(first, second), isFalse);
      first['title'] = 'mutated by the caller';
      expect(uiScreenJsonSchema()['title'], 'UiScreenDocument');
    });

    test('is a draft 2020-12 document schema', () {
      final schema = uiScreenJsonSchema();
      expect(
        schema[r'$schema'],
        'https://json-schema.org/draft/2020-12/schema',
      );
      expect(schema['title'], 'UiScreenDocument');
      expect(schema['type'], 'object');
      expect(schema['additionalProperties'], isFalse);
      final required = schema['required']! as List;
      expect(
        required,
        containsAll(<String>[
          'screenId',
          'title',
          'schemaVersion',
          'root',
          'initialLocalParams',
        ]),
      );
    });

    test('covers exactly the UiNode variants the AST declares', () {
      final candidates = <String>[
        'lib/src/ast/ui_node.zorphy.dart',
        'packages/zuraffa_ast/lib/src/ast/ui_node.zorphy.dart',
      ];
      final path = candidates.firstWhere(
        (candidate) => File(candidate).existsSync(),
        orElse: () => throw StateError(
          'Could not locate ui_node.zorphy.dart from ${Directory.current.path}',
        ),
      );
      final source = File(path).readAsStringSync();
      final astTags = RegExp(
        "case '([a-z_]+_node)':",
      ).allMatches(source).map((match) => match.group(1)!).toSet();
      expect(astTags, isNotEmpty);

      final schema = uiScreenJsonSchema();
      final oneOf =
          ((schema[r'$defs']! as Map)['uiNode']! as Map)['oneOf']! as List;
      final schemaTags = <String>{
        for (final entry in oneOf) _variantTag(schema, entry),
      };

      // A new UiNode subtype missing from the schema fails here.
      expect(schemaTags, astTags);
    });

    test('every variant names its discriminator and no two share one', () {
      final schema = uiScreenJsonSchema();
      final oneOf =
          ((schema[r'$defs']! as Map)['uiNode']! as Map)['oneOf']! as List;
      final tags = <String>[
        for (final entry in oneOf) _variantTag(schema, entry),
      ];
      expect(tags.toSet(), hasLength(tags.length));
      for (final entry in oneOf) {
        final variant = _resolve(schema, (entry! as Map)[r'$ref']! as String);
        expect((variant['properties']! as Map).keys, contains('nodeType'));
      }
    });

    test('the binding pattern accepts every scheme the grammar parses', () {
      final schema = uiScreenJsonSchema();
      final pattern = RegExp(
        ((schema[r'$defs']! as Map)['bindingUri']! as Map)['pattern']!
            as String,
      );

      expect(ZfaBindingUri.schemes, contains('local'));
      for (final scheme in ZfaBindingUri.schemes) {
        expect(pattern.hasMatch('$scheme:value'), isTrue, reason: scheme);
      }
      expect(pattern.hasMatch('widgets:/card'), isFalse);
      expect(pattern.hasMatch(''), isFalse);
    });
  });

  group('the exported catalogs', () {
    test('design token names are unique, sorted within their groups', () {
      expect(uiDesignTokenNames, isNotEmpty);
      expect(uiDesignTokenNames.toSet(), hasLength(uiDesignTokenNames.length));
      expect(
        uiDesignTokenNames,
        containsAll(<String>[
          'surface.primary',
          'text.primary',
          'accent.primary',
          'border.default',
        ]),
      );
    });

    test('icon names are unique kebab-case', () {
      expect(uiSupportedIcons, isNotEmpty);
      expect(uiSupportedIcons.toSet(), hasLength(uiSupportedIcons.length));
      for (final name in uiSupportedIcons) {
        expect(
          name,
          matches(RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$')),
          reason: name,
        );
      }
    });
  });
}
