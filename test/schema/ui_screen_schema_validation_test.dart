import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart'
    show UiBreakpointStyles, UiStyle, uiScreenJsonSchema;
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/migration/ui_schema_version.dart';
import 'package:zuraffa_ui/src/migration/ui_v8_codemod.dart';

UiScreenDocument _document({
  int schemaVersion = UiScreenSchemaVersion.current,
}) {
  return UiScreenDocument.fromTrusted(
    screenId: 'home',
    title: 'Home',
    schemaVersion: schemaVersion,
    root: const ZfaTextNode.fromTrusted(
      contractId: 'display.title',
      text: 'Hello',
    ),
    initialLocalParams: const <String, Object?>{},
  );
}

Map<String, Object?> _wire({Object? schemaVersion}) => <String, Object?>{
  'screenId': 'home',
  'title': 'Home',
  'schemaVersion': schemaVersion,
  'root': <String, Object?>{
    'nodeType': 'zfa_text_node',
    'contractId': 'display.title',
    'text': 'Hello',
  },
  'initialLocalParams': <String, Object?>{},
};

List<FieldViolation> _violations(
  ZorphyBoundaryResult<UiScreenDocument> result,
) {
  return switch (result) {
    BoundaryErr<UiScreenDocument>(:final violations) => violations,
    BoundaryOk<UiScreenDocument>() => const <FieldViolation>[],
  };
}

const _parser = UiScreenBoundaryParser();

void main() {
  group('UiScreenSchemaVersion', () {
    test(
      'the v8 document schema is current, and v1 documents stay readable',
      () {
        expect(UiScreenSchemaVersion.current, 8);
        expect(UiScreenSchemaVersion.minimum, 1);
        expect(UiScreenSchemaVersion.legacyV7, 1);
        expect(UiScreenSchemaVersion.supports(1), isTrue);
        expect(UiScreenSchemaVersion.supports(8), isTrue);
        expect(UiScreenSchemaVersion.supports(0), isFalse);
        expect(UiScreenSchemaVersion.supports(9), isFalse);
      },
    );

    test(
      'negotiate names the version, the range and a machine-readable code',
      () {
        final violations = UiScreenSchemaVersion.negotiate(9);
        expect(violations, hasLength(1));
        expect(violations.single.path, '/schemaVersion');
        expect(violations.single.actual, '9');
        expect(violations.single.expected, contains('1..8'));
        expect(violations.single.code, 'unsupported_schema_version');
      },
    );

    test('negotiate rejects a non-integer version instead of casting', () {
      expect(
        UiScreenSchemaVersion.negotiate(8.0).single.code,
        'invalid_schema_version',
      );
      expect(
        UiScreenSchemaVersion.negotiate('8').single.code,
        'invalid_schema_version',
      );
      expect(
        UiScreenSchemaVersion.negotiate(null).single.code,
        'missing_schema_version',
      );
    });
  });

  _schemaTests();

  group('UiScreenBoundaryParser version negotiation', () {
    test('current and legacy documents decode', () {
      for (final version in <int>[1, 8]) {
        final result = _parser.parse(_wire(schemaVersion: version));
        expect(result.isOk, isTrue, reason: 'schemaVersion $version');
        expect(
          switch (result) {
            BoundaryOk<UiScreenDocument>(:final value) => value.schemaVersion,
            BoundaryErr<UiScreenDocument>() => -1,
          },
          version,
        );
      }
    });

    test('a future version is rejected before node construction', () {
      final result = _parser.parse(_wire(schemaVersion: 999));
      final violations = _violations(result);
      expect(violations.map((v) => v.path), contains('/schemaVersion'));
      expect(
        violations.map((v) => v.code),
        contains('unsupported_schema_version'),
      );
    });

    test('a non-integer version is rejected', () {
      for (final raw in <Object?>['8', 8.0, true]) {
        final violations = _violations(
          _parser.parse(_wire(schemaVersion: raw)),
        );
        expect(
          violations.map((v) => v.code),
          contains('invalid_schema_version'),
          reason: '$raw',
        );
      }
    });

    test('validate rejects an out-of-range typed document', () {
      expect(_parser.validate(_document()), isEmpty);
      expect(
        _parser.validate(_document(schemaVersion: 9)).map((v) => v.code),
        contains('unsupported_schema_version'),
      );
      expect(
        _parser.validate(_document(schemaVersion: 0)).map((v) => v.code),
        contains('unsupported_schema_version'),
      );
    });
  });
}

// ── The exported JSON Schema ────────────────────────────────────────────────

const _schemaPath = 'schema/ui_screen_document.schema.json';
const _astPath = 'packages/zuraffa_ast/lib/src/ast/ui_node.zorphy.dart';
const _uiStyleAstPath = 'packages/zuraffa_ast/lib/src/ast/ui_style.dart';
const _codemod = UiV8Codemod();

Map<String, Object?> _loadSchema() =>
    jsonDecode(File(_schemaPath).readAsStringSync()) as Map<String, Object?>;

List<String> _corpusFiles() =>
    (Directory('test/migration/fixtures')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.json'))
        .map((file) => file.path)
        .toList()
      ..sort());

Map<String, Object?> _resolveSchema(
  Map<String, Object?> schema,
  String ref,
) {
  Object? current = schema;
  for (final token in ref.substring(2).split('/')) {
    final decoded = token.replaceAll('~1', '/').replaceAll('~0', '~');
    final map = current;
    if (map is! Map) throw StateError('unresolvable ref segment: $token');
    current = map[decoded];
  }
  final resolved = current;
  if (resolved is! Map<String, Object?>) {
    throw StateError('ref does not resolve to an object: $ref');
  }
  return resolved;
}

Map<String, Object?> _schemaVariant(
  Map<String, Object?> schema,
  String nodeType,
) {
  final variants = (schema[r'$defs']! as Map)['uiNode']! as Map;
  for (final entry in variants['oneOf']! as List) {
    final resolved = _resolveSchema(schema, (entry as Map)[r'$ref']! as String);
    final property = (resolved['properties']! as Map)['nodeType'] as Map?;
    if (property?['const'] == nodeType) return resolved;
  }
  throw StateError('no schema variant for $nodeType');
}

/// A deliberately small JSON Schema validator for exactly the keywords the
/// exported document schema uses.
///
/// It is driven by the schema file, never by a second copy of the document
/// rules: a keyword the schema starts using and this does not know would
/// silently weaken the check, so [unknownKeywords] asserts the schema stays
/// inside [supportedKeywords].
final class _SchemaValidator {
  _SchemaValidator(this.root);

  final Map<String, Object?> root;

  static const Set<String> supportedKeywords = <String>{
    r'$schema',
    r'$id',
    r'$defs',
    r'$ref',
    'title',
    'description',
    'type',
    'const',
    'enum',
    'required',
    'properties',
    'additionalProperties',
    'items',
    'oneOf',
    'minLength',
    'maxLength',
    'pattern',
    'minimum',
    'maximum',
    'minItems',
    'maxItems',
    'x-resource-limits',
  };

  /// Every keyword used in a schema position must be supported.
  Set<String> unknownKeywords() {
    final unknown = <String>{};
    void walkSchema(Map<String, Object?> schema) {
      for (final entry in schema.entries) {
        final key = entry.key;
        if (!supportedKeywords.contains(key)) unknown.add(key);
        final value = entry.value;
        switch (key) {
          case 'properties' || r'$defs':
            if (value is Map) {
              for (final child in value.values) {
                if (child is Map<String, Object?>) walkSchema(child);
              }
            }
          case 'items' || 'additionalProperties':
            if (value is Map<String, Object?>) walkSchema(value);
          case 'oneOf':
            if (value is List) {
              for (final child in value) {
                if (child is Map<String, Object?>) walkSchema(child);
              }
            }
        }
      }
    }

    walkSchema(root);
    return unknown;
  }

  List<String> validate(
    Object? value,
    Map<String, Object?> schema, [
    String path = r'$',
  ]) {
    final errors = <String>[];
    final ref = schema[r'$ref'];
    if (ref is String) {
      errors.addAll(validate(value, _resolve(ref), path));
    }
    final oneOf = schema['oneOf'];
    if (oneOf is List) {
      var matches = 0;
      for (final option in oneOf) {
        if (validate(value, option as Map<String, Object?>, path).isEmpty) {
          matches++;
        }
      }
      if (matches != 1) {
        errors.add(
          '$path: matches $matches oneOf variants, expected exactly 1',
        );
      }
    }
    final type = schema['type'];
    if (type is String && !_isType(value, type)) {
      errors.add('$path: expected $type, got ${value.runtimeType}');
      return errors;
    }
    if (schema.containsKey('const') && value != schema['const']) {
      errors.add('$path: expected const ${schema['const']}, got $value');
    }
    final allowed = schema['enum'];
    if (allowed is List && !allowed.contains(value)) {
      errors.add('$path: $value is not one of $allowed');
    }
    if (value is String) {
      final min = schema['minLength'];
      if (min is int && value.length < min) {
        errors.add('$path: shorter than $min');
      }
      final max = schema['maxLength'];
      if (max is int && value.length > max) {
        errors.add('$path: longer than $max');
      }
      final pattern = schema['pattern'];
      if (pattern is String && !RegExp(pattern).hasMatch(value)) {
        errors.add('$path: "$value" does not match $pattern');
      }
    }
    if (value is num) {
      final min = schema['minimum'];
      if (min is num && value < min) errors.add('$path: $value < $min');
      final max = schema['maximum'];
      if (max is num && value > max) errors.add('$path: $value > $max');
    }
    if (value is List) {
      final min = schema['minItems'];
      if (min is int && value.length < min) {
        errors.add('$path: fewer than $min');
      }
      final max = schema['maxItems'];
      if (max is int && value.length > max) errors.add('$path: more than $max');
      final items = schema['items'];
      if (items is Map<String, Object?>) {
        for (var i = 0; i < value.length; i++) {
          errors.addAll(validate(value[i], items, '$path[$i]'));
        }
      }
    }
    if (value is Map) {
      final required = schema['required'];
      if (required is List) {
        for (final key in required) {
          if (!value.containsKey(key)) errors.add('$path: missing "$key"');
        }
      }
      final properties = schema['properties'];
      final known = properties is Map ? properties : const <String, Object?>{};
      for (final entry in value.entries) {
        final key = entry.key as String;
        final property = known[key];
        if (property is Map<String, Object?>) {
          errors.addAll(validate(entry.value, property, '$path/$key'));
        } else if (schema['additionalProperties'] == false) {
          errors.add('$path: unexpected property "$key"');
        }
      }
    }
    return errors;
  }

  Map<String, Object?> _resolve(String ref) {
    if (!ref.startsWith('#/')) {
      throw StateError('only local refs are supported: $ref');
    }
    Object? current = root;
    for (final token in ref.substring(2).split('/')) {
      final decoded = token.replaceAll('~1', '/').replaceAll('~0', '~');
      final map = current;
      if (map is! Map) throw StateError('unresolvable ref segment: $token');
      current = map[decoded];
    }
    final resolved = current;
    if (resolved is! Map<String, Object?>) {
      throw StateError('ref does not resolve to an object: $ref');
    }
    return resolved;
  }

  static bool _isType(Object? value, String type) => switch (type) {
    'object' => value is Map,
    'array' => value is List,
    'string' => value is String,
    'integer' => value is int,
    'number' => value is num,
    'boolean' => value is bool,
    'null' => value == null,
    _ => throw StateError('unsupported type: $type'),
  };
}

/// The generated AST's strict-mode allowed keys per nodeType.
Map<String, Set<String>> _astFieldSets(String source) {
  final blocks = RegExp(r'\nfinal class (\w+)').allMatches(source).toList();
  final result = <String, Set<String>>{};
  for (var i = 0; i < blocks.length; i++) {
    final start = blocks[i].start;
    final end = i + 1 < blocks.length ? blocks[i + 1].start : source.length;
    final block = source.substring(start, end);
    final tag = RegExp(
      "'nodeType': '([a-z_]+)'",
    ).firstMatch(block)?.group(1);
    if (tag == null) continue;
    final keys = RegExp(
      r'if \(!<String>\{(.*?)\}\.contains\(key\)\)',
      dotAll: true,
    ).firstMatch(block)?.group(1);
    if (keys == null) continue;
    result[tag] = RegExp(
      '[A-Za-z][A-Za-z0-9_]*',
    ).allMatches(keys).map((match) => match.group(0)!).toSet();
  }
  return result;
}

/// The getter names declared by `abstract class <classHeader>` in [source],
/// as a set. Reads the hand-written AST source (not the generated
/// `.zorphy.dart`), so a getter added to [classHeader] without a schema
/// property shows up as a drift here.
Set<String> _declaredGetters(String source, String classHeader) {
  final start = source.indexOf(classHeader);
  expect(
    start,
    greaterThanOrEqualTo(0),
    reason: 'class header not found: $classHeader',
  );
  final blockEnd = source.indexOf('\n}', start);
  expect(
    blockEnd,
    greaterThan(start),
    reason: 'unclosed class block: $classHeader',
  );
  final block = source.substring(start, blockEnd);
  return RegExp(
    r'\bget\s+([A-Za-z_][A-Za-z0-9_]*)\s*;',
  ).allMatches(block).map((match) => match.group(1)!).toSet();
}

void _schemaTests() {
  final schema = _loadSchema();
  final validator = _SchemaValidator(schema);

  group('exported JSON Schema', () {
    test('is a documented draft 2020-12 schema with resource limits', () {
      expect(
        schema[r'$schema'],
        'https://json-schema.org/draft/2020-12/schema',
      );
      expect(schema[r'$id'], isA<String>());
      expect(schema['title'], 'UiScreenDocument');
      expect(schema['description'], isNotEmpty);
      expect(schema['additionalProperties'], isFalse);
      final limits = schema['x-resource-limits']! as Map;
      expect(limits['maxDepth'], 32);
      expect(limits['maxNodes'], 500);
      expect(limits['maxCollectionSize'], 200);
      expect(limits['maxWireDepth'], 64);
      expect(validator.unknownKeywords(), isEmpty);
    });

    test('maxLength is enforced, not merely listed as supported', () {
      final validator = _SchemaValidator(<String, Object?>{});
      final schema = <String, Object?>{'type': 'string', 'maxLength': 3};
      expect(validator.validate('abc', schema), isEmpty);
      expect(validator.validate('abcd', schema), isNotEmpty);
    });

    test('every migrated corpus document validates', () {
      for (final file in _corpusFiles()) {
        final result = _codemod.migrate(
          File(file).readAsStringSync(),
          document: file,
        );
        expect(result.isOk, isTrue, reason: '$file: ${result.error}');
        expect(
          validator.validate(result.migratedWire(), schema),
          isEmpty,
          reason: file,
        );
      }
    });

    test('the rich-vocabulary variants validate against the schema', () {
      final document = UiScreenDocument.fromTrusted(
        screenId: 'rich',
        title: 'Rich',
        schemaVersion: 8,
        root: ZfaColumnNode.fromTrusted(
          contractId: 'root',
          children: <UiNode>[
            ZfaWrapNode.fromTrusted(
              contractId: 'layout.wrap',
              alignment: 'spaceBetween',
              crossAxisAlignment: 'center',
              spacing: 8,
              runSpacing: 4,
              children: const <UiNode>[
                ZfaTextNode.fromTrusted(
                  contractId: 'wrap.text',
                  text: 'wrapped',
                  maxLines: 2,
                  overflow: 'ellipsis',
                  textAlign: 'center',
                ),
              ],
            ),
            ZfaTabsNode.fromTrusted(
              contractId: 'layout.tabs',
              labels: const <String>['One', 'Two'],
              initialIndex: 1,
              children: const <UiNode>[
                ZfaTextNode.fromTrusted(contractId: 'tabs.a', text: 'a'),
                ZfaTextNode.fromTrusted(contractId: 'tabs.b', text: 'b'),
              ],
            ),
            ZfaAccordionNode.fromTrusted(
              contractId: 'layout.accordion',
              labels: const <String>['Panel'],
              allowMultiple: true,
              initialOpen: const <int>[0],
              children: const <UiNode>[
                ZfaTextNode.fromTrusted(contractId: 'acc.a', text: 'a'),
              ],
            ),
            ZfaCardNode.fromTrusted(
              contractId: 'layout.card',
              onTapIntent: const <String, Object?>{'action': 'open'},
              children: const <UiNode>[
                ZfaDividerNode.fromTrusted(
                  contractId: 'display.divider',
                  orientation: 'vertical',
                  thickness: 2,
                ),
                ZfaSpacerNode.fromTrusted(
                  contractId: 'display.spacer',
                  size: 8,
                ),
                ZfaAvatarNode.fromTrusted(
                  contractId: 'display.avatar',
                  src: 'https://example.invalid/a.png',
                  fallback: 'ZA',
                  size: 24,
                ),
                ZfaAlertNode.fromTrusted(
                  contractId: 'display.alert',
                  title: 'Heads up',
                  text: 'Renewal pending',
                  variant: 'destructive',
                  icon: 'circle-alert',
                ),
                ZfaMetricNode.fromTrusted(
                  contractId: 'display.metric',
                  label: 'Conversion',
                  value: '12.4%',
                  delta: '+2.1%',
                  trend: 'up',
                ),
                ZfaRatingNode.fromTrusted(
                  contractId: 'display.rating',
                  score: 4.5,
                  maxScore: 5,
                  count: 128,
                ),
              ],
            ),
          ],
        ),
        initialLocalParams: const <String, Object?>{},
      );

      final wire = document.toWire();
      expect(validator.validate(wire, schema), isEmpty);
      expect(const UiScreenBoundaryParser().parse(wire).isOk, isTrue);

      // The schema constrains the new fields, it does not merely allow them.
      Map<String, Object?> mutate(
        String nodeType,
        void Function(Map<String, Object?>) change,
      ) {
        final copy = jsonDecode(jsonEncode(wire)) as Map<String, Object?>;
        final target = _findNode(
          copy['root']! as Map<String, Object?>,
          nodeType,
        );
        change(target);
        return copy;
      }

      final invalid = <String, Map<String, Object?>>{
        'labels is not a list': mutate(
          'zfa_tabs_node',
          (node) => node['labels'] = 'One',
        ),
        'initialOpen is not a list of ints': mutate(
          'zfa_accordion_node',
          (node) => node['initialOpen'] = <Object?>['zero'],
        ),
        'score is not a number': mutate(
          'zfa_rating_node',
          (node) => node['score'] = '4.5',
        ),
        'gap is not a number': mutate(
          'zfa_wrap_node',
          (node) => node['gap'] = 'wide',
        ),
        'style margin is neither number nor string': mutate(
          'zfa_wrap_node',
          (node) => node['style'] = <String, Object?>{'margin': true},
        ),
      };
      for (final entry in invalid.entries) {
        expect(
          validator.validate(entry.value, schema),
          isNotEmpty,
          reason: entry.key,
        );
      }
    });

    test('the zuraffa_ast export is the published schema file', () {
      // One contract, two artifacts: the documented JSON file and the pure-
      // Dart function. Editing one without the other fails here.
      expect(uiScreenJsonSchema(), equals(schema));
    });

    test('the schema validates the real example document', () {
      final example =
          jsonDecode(
                File(
                  'example/lib/dynamic_catalog_screen.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      expect(
        validator.validate(example, schema),
        isEmpty,
        reason: 'example/lib/dynamic_catalog_screen.json',
      );
    });

    test('the schema validates an agent-synthesized Score Card', () {
      final scoreCard =
          jsonDecode(
                File(
                  'test/schema/fixtures/score_card_screen.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      expect(
        validator.validate(scoreCard, schema),
        isEmpty,
        reason: 'the custom Score Card an agent emits',
      );
    });

    test('the schema rejects invalid documents', () {
      final valid = _codemod
          .migrate(File(_corpusFiles().first).readAsStringSync())
          .migratedWire()!;

      Map<String, Object?> mutate(void Function(Map<String, Object?>) change) {
        final copy = jsonDecode(jsonEncode(valid)) as Map<String, Object?>;
        change(copy);
        return copy;
      }

      final cases = <String, Map<String, Object?>>{
        'missing screenId': mutate((doc) => doc.remove('screenId')),
        'schemaVersion too new': mutate((doc) => doc['schemaVersion'] = 999),
        'schemaVersion is a string': mutate(
          (doc) => doc['schemaVersion'] = '8',
        ),
        'unknown envelope field': mutate((doc) => doc['tomorrow'] = true),
        'root is not a node': mutate((doc) => doc['root'] = 'nope'),
        'unknown nodeType': mutate((doc) {
          ((doc['root']! as Map) as Map<String, Object?>)['nodeType'] =
              'holo_deck_node';
        }),
        'missing contractId': mutate((doc) {
          ((doc['root']! as Map) as Map<String, Object?>).remove('contractId');
        }),
        'blank contractId': mutate((doc) {
          ((doc['root']! as Map) as Map<String, Object?>)['contractId'] = '';
        }),
        'unknown node field': mutate((doc) {
          ((doc['root']! as Map) as Map<String, Object?>)['warpSpeed'] = 9;
        }),
        'mistyped children': mutate((doc) {
          ((doc['root']! as Map) as Map<String, Object?>)['children'] =
              'not-a-list';
        }),
      };
      for (final entry in cases.entries) {
        expect(
          validator.validate(entry.value, schema),
          isNotEmpty,
          reason: entry.key,
        );
      }
    });

    test('the schema cannot drift from the generated AST', () {
      final source = File(_astPath).readAsStringSync();

      // 1. The nodeType vocabulary.
      final astTags = RegExp(
        "case '([a-z_]+_node)':",
      ).allMatches(source).map((match) => match.group(1)!).toSet();
      final schemaTags = <String>{
        for (final entry
            in ((schema[r'$defs']! as Map)['uiNode']! as Map)['oneOf']! as List)
          (((_resolveSchema(
                        schema,
                        (entry as Map)[r'$ref']! as String,
                      )['properties']!
                      as Map)['nodeType']!
                  as Map)['const']!
              as String),
      };
      expect(schemaTags, astTags);

      // 2. Each variant's field set, exactly as the codec's strict mode.
      final astFields = _astFieldSets(source);
      expect(astFields.keys.toSet(), astTags);
      for (final entry in astFields.entries) {
        final variant = _schemaVariant(schema, entry.key);
        expect(
          (variant['properties']! as Map).keys.toSet(),
          entry.value,
          reason: '${entry.key} fields drifted from the AST',
        );
      }
    });

    test('uiStyle and uiBreakpointStyles schema keys match the Dart getters '
        'exactly', () {
      final source = File(_uiStyleAstPath).readAsStringSync();
      final styleGetters = _declaredGetters(
        source,
        r'abstract class $UiStyle {',
      );
      final breakpointGetters = _declaredGetters(
        source,
        r'abstract class $UiBreakpointStyles {',
      );

      final defs = schema[r'$defs']! as Map;
      final uiStyleProperties = (defs['uiStyle']! as Map)['properties']! as Map;
      expect(
        styleGetters,
        uiStyleProperties.keys.toSet(),
        reason: 'UiStyle getters drifted from $defs.uiStyle.properties',
      );

      expect(
        defs.containsKey('uiBreakpointStyles'),
        isTrue,
        reason: 'missing $defs.uiBreakpointStyles',
      );
      final breakpointProperties =
          (defs['uiBreakpointStyles']! as Map)['properties']! as Map;
      expect(
        breakpointGetters,
        breakpointProperties.keys.toSet(),
        reason:
            'UiBreakpointStyles getters drifted from '
            '$defs.uiBreakpointStyles.properties',
      );
    });

    test(
      'a UiScreenDocument style with typography/spacing/breakpoints '
      'validates, while an unknown key under style.breakpoints is rejected',
      () {
        final document = UiScreenDocument.fromTrusted(
          screenId: 'typography-home',
          title: 'Typography',
          schemaVersion: 8,
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.title',
            text: 'Hello',
            style: UiStyle.fromTrusted(
              typography: 'text.headline',
              spacing: 'space.md',
              breakpoints: UiBreakpointStyles.fromTrusted(
                compact: UiStyle.fromTrusted(typography: 'text.body'),
                medium: UiStyle.fromTrusted(spacing: 'space.lg'),
                expanded: UiStyle.fromTrusted(typography: 'text.display'),
              ),
            ),
          ),
          initialLocalParams: const <String, Object?>{},
        );

        final wire = document.toWire();

        // The clean fixture: the schema accepts the new uiStyle fields and
        // every breakpoint member. Regression — the unfixed schema rejects
        // typography/spacing/breakpoints under additionalProperties: false.
        expect(validator.validate(wire, schema), isEmpty);

        // Negative control: an unknown key under style.breakpoints is
        // rejected. Checked against the uiStyle def directly — the
        // whole-document oneOf would collapse the deep error into a
        // "matches 0 variants" aggregate and hide the specific violation.
        final brokenWire = jsonDecode(jsonEncode(wire)) as Map<String, Object?>;
        final brokenStyle =
            (brokenWire['root']! as Map<String, Object?>)['style']!
                as Map<String, Object?>;
        brokenStyle['breakpoints'] = <String, Object?>{
          ...brokenStyle['breakpoints']! as Map<String, Object?>,
          'wide': <String, Object?>{},
        };
        final violations = validator.validate(
          brokenStyle,
          _resolveSchema(schema, r'#/$defs/uiStyle'),
        );
        expect(violations, isNotEmpty);
        expect(
          violations.any((v) => v.contains('unexpected property "wide"')),
          isTrue,
          reason:
              'expected an unexpected-property violation for '
              'breakpoints.wide, got: $violations',
        );
      },
    );

    test('unknown optional fields: schema rejects, reader tolerates, '
        'strict reader rejects', () {
      final payload = _wire(schemaVersion: 8);
      payload['tomorrow'] = <String, Object?>{'feature': true};

      expect(validator.validate(payload, schema), isNotEmpty);

      final tolerant = const UiScreenBoundaryParser().parse(payload);
      expect(tolerant.isOk, isTrue, reason: 'forward-compatible ignore');

      final strict = const UiScreenBoundaryParser(
        mode: ZorphyWireMode.strict,
      ).parse(payload);
      expect(strict.isOk, isFalse);
      expect(
        _violations(strict).map((v) => v.code),
        contains('unknown_field'),
      );
    });

    test('an unknown variant is rejected by both schema and reader', () {
      final payload = _wire(schemaVersion: 8);
      (payload['root']! as Map<String, Object?>)['nodeType'] = 'holo_deck_node';

      expect(validator.validate(payload, schema), isNotEmpty);
      final result = const UiScreenBoundaryParser().parse(payload);
      expect(result.isOk, isFalse);
      expect(
        _violations(result).map((v) => v.path),
        contains('/root/nodeType'),
      );
    });
  });
}

/// The first node of [nodeType] in [value]'s subtree, if any.
Map<String, Object?>? _maybeFindNode(Object? value, String nodeType) {
  if (value is Map<String, Object?>) {
    if (value['nodeType'] == nodeType) return value;
    for (final child in value.values) {
      final found = _maybeFindNode(child, nodeType);
      if (found != null) return found;
    }
  } else if (value is List) {
    for (final child in value) {
      final found = _maybeFindNode(child, nodeType);
      if (found != null) return found;
    }
  }
  return null;
}

/// The first node of [nodeType] under [root].
Map<String, Object?> _findNode(Map<String, Object?> root, String nodeType) =>
    _maybeFindNode(root, nodeType)!;
