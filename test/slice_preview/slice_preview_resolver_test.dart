// ZUI-021: manifest route→document→schema resolution.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart' show uiScreenJsonSchema;
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_diagnostic.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_resolver.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_spec.dart';

import 'slice_preview_fixture.dart';

const resolver = SlicePreviewResolver();

void main() {
  group('SlicePreviewResolver', () {
    test('resolves every declared route to a bounded document', () {
      final resolution = resolver.resolve(twoRouteSpec(), fixtureAssets());

      expect(resolution.isOk, isTrue);
      expect(resolution.routes.keys, <String>[
        '/checkout/confirmation',
        '/checkout/items',
      ]);
      final confirmation = resolution.route('/checkout/confirmation')!;
      expect(confirmation.contractIds, contains('confirmation.submit'));
      expect(confirmation.documentHash, isNotEmpty);
      expect(confirmation.schemaHash, isNotEmpty);
    });

    test(
      'a missing document is a structured diagnostic, not a blank screen',
      () {
        final resolution = resolver.resolve(
          twoRouteSpec(),
          const SlicePreviewAssets(),
        );

        expect(resolution.isOk, isFalse);
        expect(
          resolution.diagnostics.map((diagnostic) => diagnostic.code),
          contains(SlicePreviewDiagnosticCode.missingDocument),
        );
        expect(
          resolution.diagnostics.first.path,
          'fixtures/confirmation.ui.json',
        );
      },
    );

    test('an unsupported schema version is diagnosed', () {
      final resolution = resolver.resolve(
        twoRouteSpec(),
        fixtureAssets(
          confirmation: documentWire(
            screenId: 'confirmation',
            schemaVersion: 99,
            root: const ZfaTextNode.fromTrusted(
              contractId: 'confirmation.title',
              text: 'x',
            ),
          ),
        ),
      );

      expect(
        resolution.diagnostics.map((diagnostic) => diagnostic.code),
        contains(SlicePreviewDiagnosticCode.unsupportedSchemaVersion),
      );
    });

    test('a slot outside the manifest allowlist is an unsupported slot', () {
      final resolution = resolver.resolve(
        twoRouteSpec(allowedSlots: const <String>{}),
        fixtureAssets(),
      );

      expect(resolution.isOk, isFalse);
      expect(resolution.hasUnsupportedSlot, isTrue);
      expect(
        resolution
            .diagnosticsFor('/checkout/confirmation')
            .any(
              (diagnostic) =>
                  diagnostic.code ==
                  SlicePreviewDiagnosticCode.unregisteredSlot,
            ),
        isTrue,
      );
    });

    test('duplicate route paths and a missing initial route are diagnosed', () {
      const spec = SlicePreviewSpec(
        sliceId: 'checkout',
        initialRoute: '/missing',
        routes: <SlicePreviewRoute>[
          SlicePreviewRoute(
            path: '/checkout/confirmation',
            documentPath: 'fixtures/confirmation.ui.json',
          ),
          SlicePreviewRoute(
            path: '/checkout/confirmation',
            documentPath: 'fixtures/confirmation.ui.json',
          ),
        ],
      );

      final resolution = resolver.resolve(spec, fixtureAssets());
      final codes = resolution.diagnostics.map((d) => d.code);
      expect(codes, contains(SlicePreviewDiagnosticCode.missingInitialRoute));
      expect(codes, contains(SlicePreviewDiagnosticCode.duplicateRoute));
    });

    test(
      'a node type with no renderer is diagnosed when the registry is given',
      () {
        final resolution = resolver.resolve(
          twoRouteSpec(),
          fixtureAssets(),
          registeredNodeTypes: <Type>{LayoutUiNode},
        );

        expect(
          resolution.diagnostics.map((diagnostic) => diagnostic.code),
          contains(SlicePreviewDiagnosticCode.unknownNode),
        );
      },
    );

    test(
      'a schema-required field the document omits is an invalid reference',
      () {
        final resolution = resolver.resolve(
          twoRouteSpec(),
          fixtureAssets(
            schema: <String, Object?>{
              'properties': <String, Object?>{
                'schemaVersion': <String, Object?>{
                  'minimum': 1,
                  'maximum': 8,
                },
              },
              'required': <String>['root', 'notAField'],
            },
          ),
        );

        expect(
          resolution.diagnostics.map((diagnostic) => diagnostic.code),
          contains(SlicePreviewDiagnosticCode.invalidReference),
        );
      },
    );

    test('a representative v7 document is reported with its exact pointer', () {
      const v7Document = <String, Object?>{
        'schemaVersion': 1,
        'root': <String, Object?>{
          'widgetType': 'card',
          'children': <Object?>[
            <String, Object?>{'widgetType': 'text', 'text': 'legacy'},
          ],
        },
      };

      final resolution = resolver.resolve(
        twoRouteSpec(),
        fixtureAssets(confirmation: v7Document),
      );

      final legacy = resolution.diagnostics.firstWhere(
        (diagnostic) =>
            diagnostic.code == SlicePreviewDiagnosticCode.legacyDocument,
      );
      expect(legacy.path, '/checkout/confirmation#/root/widgetType');
      expect(legacy.hint, contains('ZUI-020'));
      expect(resolution.hasBoundaryFailure, isTrue);
    });

    test('a duplicate contract id is rejected at the boundary', () {
      final duplicated = documentWire(
        screenId: 'confirmation',
        root: ZfaColumnNode.fromTrusted(
          contractId: 'same.id',
          children: <UiNode>[
            const ZfaTextNode.fromTrusted(
              contractId: 'same.id',
              text: 'a',
            ),
          ],
        ),
      );

      final resolution = resolver.resolve(
        twoRouteSpec(),
        fixtureAssets(confirmation: duplicated),
      );

      expect(resolution.hasBoundaryFailure, isTrue);
    });

    test(
      'a custom parser minimum bounds the document and reports the actual int',
      () {
        const strictParser = UiScreenBoundaryParser(
          minimumSchemaVersion: 4,
        );
        final strictResolver = SlicePreviewResolver(parser: strictParser);
        // only the confirmation route is out of the custom range: the items
        // document is pinned to v8 so the fixed tree yields exactly one
        // diagnostic for the confirmation route alone
        final resolution = strictResolver.resolve(
          twoRouteSpec(),
          fixtureAssets(
            confirmation: documentWire(
              screenId: 'confirmation',
              schemaVersion: 3,
              root: const ZfaTextNode.fromTrusted(
                contractId: 'confirmation.title',
                text: 'x',
              ),
            ),
            items: documentWire(
              screenId: 'items',
              schemaVersion: 8,
              root: const ZfaTextNode.fromTrusted(
                contractId: 'items.title',
                text: 'x',
              ),
            ),
          ),
        );

        // exactly one diagnostic: the resolver's unsupportedSchemaVersion,
        // with the real value (not its runtimeType) and no duplicate
        // malformedDocument for #/schemaVersion
        expect(resolution.diagnostics, hasLength(1));
        final diagnostic = resolution.diagnostics.single;
        expect(
          diagnostic.code,
          SlicePreviewDiagnosticCode.unsupportedSchemaVersion,
        );
        expect(diagnostic.path, '/checkout/confirmation#/schemaVersion');
        expect(diagnostic.actual, '3');
        expect(
          diagnostic.expected,
          'an integer between 4 and 8',
        );
      },
    );

    test(
      'a draft 2020-12 schema maximum rejects an otherwise in-range version',
      () {
        final resolution = resolver.resolve(
          twoRouteSpec(),
          fixtureAssets(
            confirmation: documentWire(
              screenId: 'confirmation',
              schemaVersion: 8,
              root: const ZfaTextNode.fromTrusted(
                contractId: 'confirmation.title',
                text: 'x',
              ),
            ),
            schema: <String, Object?>{
              'properties': <String, Object?>{
                'schemaVersion': <String, Object?>{'minimum': 1, 'maximum': 7},
              },
            },
          ),
        );

        // the parser accepts 8 (1..8) so there is no unsupportedSchemaVersion,
        // but the schema's own maximum of 7 must be reported once
        expect(resolution.diagnostics, hasLength(1));
        final diagnostic = resolution.diagnostics.single;
        expect(
          diagnostic.code,
          SlicePreviewDiagnosticCode.schemaVersionMismatch,
        );
        expect(diagnostic.path, '/checkout/confirmation#/schemaVersion');
        expect(diagnostic.expected, '1..7');
        expect(diagnostic.actual, '8');
      },
    );

    test(
      'the canonical schema accepts v8 and rejects v9 with one diagnostic each',
      () {
        final canonical = uiScreenJsonSchema();
        final properties = canonical['properties'];
        final spec = properties is Map ? properties['schemaVersion'] : null;
        final bounds = spec is Map ? spec : null;
        expect(bounds, isNotNull);
        final boundsMap = bounds!;
        expect(boundsMap['minimum'], 1);
        expect(boundsMap['maximum'], 8);

        Map<String, Object?> documentAt(int version) => documentWire(
          screenId: 'confirmation',
          schemaVersion: version,
          root: const ZfaTextNode.fromTrusted(
            contractId: 'confirmation.title',
            text: 'x',
          ),
        );

        // negative control: the current version against the canonical schema
        // emits zero version diagnostics
        final v8 = resolver.resolve(
          twoRouteSpec(),
          fixtureAssets(confirmation: documentAt(8), schema: canonical),
        );
        expect(
          v8.diagnostics
              .where(
                (diagnostic) =>
                    diagnostic.code ==
                        SlicePreviewDiagnosticCode.unsupportedSchemaVersion ||
                    diagnostic.code ==
                        SlicePreviewDiagnosticCode.schemaVersionMismatch ||
                    diagnostic.code ==
                        SlicePreviewDiagnosticCode.malformedDocument,
              )
              .toList(),
          isEmpty,
        );

        // and one past it: exactly one unsupportedSchemaVersion carrying the
        // real value, with no duplicate malformedDocument
        final v9 = resolver.resolve(
          twoRouteSpec(),
          fixtureAssets(confirmation: documentAt(9), schema: canonical),
        );
        final versionDiagnostics = v9.diagnostics
            .where(
              (diagnostic) =>
                  diagnostic.code ==
                      SlicePreviewDiagnosticCode.unsupportedSchemaVersion ||
                  diagnostic.code ==
                      SlicePreviewDiagnosticCode.schemaVersionMismatch,
            )
            .toList();
        expect(versionDiagnostics, hasLength(1));
        expect(
          versionDiagnostics.single.code,
          SlicePreviewDiagnosticCode.unsupportedSchemaVersion,
        );
        expect(versionDiagnostics.single.actual, '9');
        expect(
          v9.diagnostics
              .where(
                (diagnostic) =>
                    diagnostic.code ==
                    SlicePreviewDiagnosticCode.malformedDocument,
              )
              .toList(),
          isEmpty,
        );
      },
    );
  });
}
