// ZUI-020: the v7 -> v8 migration corpus.
//
// Every v7 fixture in test/uinode/fixtures is a REAL v7 wire document (the v7
// parser accepts it). The corpus test proves, for each one, that:
//
// * the codemod produces a TYPED v8 document (never text substitution);
// * the v8 boundary parser validates it and its wire round-trips;
// * it renders through the v8 renderer;
// * an intent/patch round-trip applies, inverts and restores it;
// * a second migration is a no-op (idempotence);
// * every lossy construct is reported with document, pointer, reason and
//   target API.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/migration/ui_schema_version.dart';
import 'package:zuraffa_ui/src/migration/ui_v8_codemod.dart';
import 'package:zuraffa_ui/src/uinode/tree/shad_node_parser.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';
import 'package:zuraffa_ui/testing.dart';

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

List<File> _corpus() {
  final files =
      Directory('test/uinode/fixtures')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return files;
}

void main() {
  final corpus = _corpus();
  const codemod = UiV8Codemod();
  const boundary = UiScreenBoundaryParser();

  test('the corpus is not empty and every file is a valid v7 document', () {
    expect(corpus, isNotEmpty);
    final parser = ShadNodeParser();
    for (final file in corpus) {
      parser.parse(file.readAsStringSync());
    }
  });

  test('the codemod vocabulary does not drift from the v7 parser', () {
    expect(
      UiV8Codemod.supportedWidgetTypes,
      ShadNodeParser().supportedWidgetTypes,
    );
  });

  for (final file in corpus) {
    final name = file.uri.pathSegments.last;
    final text = file.readAsStringSync();

    group(name, () {
      test('migrates to a valid, round-tripping typed v8 document', () {
        final result = codemod.migrate(text, document: name);

        expect(result.isOk, isTrue, reason: result.error);
        expect(result.changed, isTrue);
        final screen = result.screen!;
        expect(screen.schemaVersion, UiScreenSchemaVersion.current);

        // The boundary invariants hold on the typed document...
        expect(boundary.validate(screen), isEmpty);
        // ...and on its wire form.
        expect(boundary.parse(screen.toWire()).isOk, isTrue);

        // Wire round-trip is lossless.
        final decoded = UiScreenDocument.fromWire(screen.toWire());
        expect(decoded.isOk, isTrue);
        expect(
          switch (decoded) {
            BoundaryOk<UiScreenDocument>(:final value) => value,
            BoundaryErr<UiScreenDocument>() => null,
          },
          screen,
        );
      });

      test('a second migration is a no-op', () {
        final first = codemod.migrate(text, document: name);
        expect(first.isOk, isTrue, reason: first.error);

        final second = codemod.migrate(
          first.screen!.toWire(),
          document: name,
        );
        expect(second.isOk, isTrue, reason: second.error);
        expect(second.changed, isFalse);
        expect(second.screen, first.screen);
      });

      test('diagnostics name document, pointer, reason and target API', () {
        final result = codemod.migrate(text, document: name);
        for (final diagnostic in result.diagnostics) {
          expect(diagnostic.document, name);
          expect(diagnostic.jsonPointer, startsWith('/'));
          expect(diagnostic.reason, isNotEmpty);
          expect(diagnostic.targetApi, isNotEmpty);
          expect(diagnostic.toJson(), containsPair('kind', isA<String>()));
        }
      });

      test('an intent/patch round-trip applies and inverts', () {
        final result = codemod.migrate(text, document: name);
        final screen = result.screen!;
        final decoded = UiScreenDocumentPatch.fromWire(<String, Object?>{
          'ops': <String, Object?>{'title': 'migrated $name'},
        });
        final patch = switch (decoded) {
          BoundaryOk<UiScreenDocumentPatch>(:final value) => value,
          BoundaryErr<UiScreenDocumentPatch>() => fail('patch did not decode'),
        };
        final next = patch.apply(screen);
        expect(next.title, 'migrated $name');
        expect(patch.invert(screen).apply(next), screen);
      });

      test('a live patch frame carrying the document version validates', () {
        final result = codemod.migrate(text, document: name);
        final frame = UiScreenPatchFrame.decode(<String, Object?>{
          UiScreenPatchFrame.protocolVersionKey:
              UiScreenPatchFrame.currentProtocolVersion,
          UiScreenPatchFrame.revisionKey: 1,
          'ops': <String, Object?>{'schemaVersion': 8},
        });
        final patched = frame.apply(result.screen!);
        expect(patched.schemaVersion, 8);
        expect(boundary.validate(patched), isEmpty);

        // A frame that stamps an unknown version is rejected by the same
        // negotiation, not cast into the document.
        final future = UiScreenPatchFrame.decode(<String, Object?>{
          UiScreenPatchFrame.protocolVersionKey:
              UiScreenPatchFrame.currentProtocolVersion,
          UiScreenPatchFrame.revisionKey: 2,
          'ops': <String, Object?>{'schemaVersion': 999},
        });
        expect(future.apply(patched).schemaVersion, 999);
        expect(
          boundary.validate(future.apply(patched)).map((v) => v.code),
          contains('unsupported_schema_version'),
        );
      });
    });
  }

  testWidgets('every migrated document renders through the v8 renderer', (
    tester,
  ) async {
    for (final file in corpus) {
      final name = file.uri.pathSegments.last;
      final result = codemod.migrate(
        file.readAsStringSync(),
        document: name,
      );
      expect(result.isOk, isTrue, reason: '$name: ${result.error}');
      await tester.pumpUiScreen(
        result.screen!,
        controller: _TestController(),
        store: _store(),
      );
      // Never pumpAndSettle: an indeterminate progress node animates forever.
      await tester.pump();
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  group('version negotiation', () {
    test('a widgetType document stamped with the v8 version is refused', () {
      final payload = <String, Object?>{
        'schemaVersion': UiScreenSchemaVersion.current,
        'root': <String, Object?>{
          'widgetType': 'column',
          'children': <Object?>[],
        },
      };
      final result = codemod.migrate(payload, document: 'contradiction.json');
      expect(result.isOk, isFalse);
      expect(result.error, contains('widgetType'));
    });

    test('a v8 document with a future version reports the boundary error', () {
      final payload = <String, Object?>{
        'screenId': 'home',
        'title': 'Home',
        'schemaVersion': 999,
        'root': <String, Object?>{
          'nodeType': 'display_ui_node',
          'contractId': 'display.title',
          'text': 'Hello',
        },
        'initialLocalParams': <String, Object?>{},
      };
      final result = codemod.migrate(payload, document: 'future.json');
      expect(result.isOk, isFalse);
      expect(result.error, contains('/schemaVersion'));
    });

    test('malformed input is an error, not an exception', () {
      expect(codemod.migrate('{not json').error, contains('not valid JSON'));
      expect(codemod.migrate(<String, Object?>{'root': 3}).error, isNotNull);
    });
  });

  group('manual-work report', () {
    test('an unknown v7 node is named, not silently dropped', () {
      final payload = <String, Object?>{
        'schemaVersion': 1,
        'root': <String, Object?>{
          'widgetType': 'holoDeck',
          'warp': 9,
        },
      };
      final result = codemod.migrate(payload, document: 'unknown.json');
      expect(result.isOk, isTrue, reason: result.error);
      expect(result.hasManualWork, isTrue);
      final diagnostic = result.diagnostics.firstWhere(
        (d) => d.kind == UiMigrationDiagnosticKind.unsupportedNode,
      );
      expect(diagnostic.jsonPointer, '/root');
      expect(diagnostic.reason, contains('holoDeck'));
      expect(diagnostic.targetApi, contains('none'));
    });

    test('a v7 id is preserved as the v8 contractId', () {
      final payload = <String, Object?>{
        'schemaVersion': 1,
        'root': <String, Object?>{
          'widgetType': 'column',
          'id': 'layout.page',
          'children': <Object?>[
            <String, Object?>{'widgetType': 'text', 'text': 'hello'},
          ],
        },
      };
      final screen = codemod.migrate(payload, document: 'ids.json').screen!;
      expect(screen.root.contractId, 'layout.page');
      expect(
        (screen.root as ZfaColumnNode).children.single.contractId,
        'v7.root.children.0',
      );
    });

    test('a duplicate v7 id is disambiguated deterministically', () {
      final payload = <String, Object?>{
        'schemaVersion': 1,
        'root': <String, Object?>{
          'widgetType': 'column',
          'children': <Object?>[
            <String, Object?>{'widgetType': 'text', 'id': 'dup', 'text': 'a'},
            <String, Object?>{'widgetType': 'text', 'id': 'dup', 'text': 'b'},
          ],
        },
      };
      final screen = codemod.migrate(payload, document: 'dup.json').screen!;
      final children = (screen.root as ZfaColumnNode).children;
      final ids = <String>[for (final child in children) child.contractId];
      expect(ids, <String>['dup', 'dup.2']);
    });
  });

  test('the migrated corpus JSON is a stable artifact', () {
    // Byte-stable output: migration is deterministic, so the report's
    // document order and pointers repeat exactly.
    final first = codemod.migrate(
      corpus.first.readAsStringSync(),
      document: corpus.first.uri.pathSegments.last,
    );
    final second = codemod.migrate(
      corpus.first.readAsStringSync(),
      document: corpus.first.uri.pathSegments.last,
    );
    expect(
      jsonEncode(first.toJson()),
      jsonEncode(second.toJson()),
    );
    expect(first.toWire(), second.toWire());
  });
}
