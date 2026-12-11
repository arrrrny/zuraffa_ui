// ZUI-021: manifest route→document→schema resolution.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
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
            root: const DisplayUiNode.fromTrusted(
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
              'schemaVersion': 1,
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
            const DisplayUiNode.fromTrusted(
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
  });
}
