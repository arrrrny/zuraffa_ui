// ZUI-001: the v8 polymorphic AST wire contract.
//
// Every assertion here runs on the GENERATED surface: branch classes,
// `fromWire`/`toWire`, union-level `resolvePath`, the entity patch and the
// principal-key descriptor. No mirrors, no dynamic property maps.
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';

void main() {
  const style = UiStyle.fromTrusted(
    background: 'card',
    foreground: 'cardForeground',
    border: 'border',
    radius: 8,
  );

  final layout = ZfaColumnNode.fromTrusted(
    contractId: 'layout.row',
    style: style,
    children: [
      const DisplayUiNode.fromTrusted(
        contractId: 'display.text',
        text: 'hello',
      ),
    ],
  );
  const display = DisplayUiNode.fromTrusted(
    contractId: 'display.text',
    text: 'hello',
  );
  const interactive = InteractiveUiNode.fromTrusted(
    contractId: 'interactive.button',
    enabled: true,
    enabledWhen: 'form.valid',
  );
  final collection = CollectionUiNode.fromTrusted(
    contractId: 'collection.list',
    items: [display],
  );
  const slot = SlotUiNode.fromTrusted(
    contractId: 'slot.header',
    slotName: 'header',
  );
  final nodes = <UiNode>[layout, display, interactive, collection, slot];

  group('UiNode polymorphic wire contract', () {
    test('every branch round-trips through toWire/fromWire', () {
      for (final node in nodes) {
        final wire = node.toWire();
        final decoded = UiNode.fromWire(wire);

        expect(decoded.isOk, isTrue, reason: wire.toString());
        expect(decoded.valueOrNull.runtimeType, node.runtimeType);
        expect(decoded.valueOrNull, node);
        expect(decoded.valueOrNull!.toWire(), wire);
      }
    });

    test('the discriminator is nodeType and names the concrete branch', () {
      expect(layout.toWire()['nodeType'], 'zfa_column_node');
      expect(interactive.toWire()['nodeType'], 'interactive_ui_node');

      // The zorphy default discriminator must not leak into the v8 wire.
      expect(layout.toWire().containsKey('kind'), isFalse);
    });

    test('nested style and child nodes survive the boundary', () {
      final decoded = UiNode.fromWire(layout.toWire()).getOrThrow();

      expect(decoded, isA<LayoutUiNode>());
      final decodedLayout = decoded as LayoutUiNode;
      expect(decodedLayout.style, style);
      expect(decodedLayout.children, hasLength(1));
      expect(decodedLayout.children.single, isA<DisplayUiNode>());
    });

    test('an unknown nodeType is a typed boundary error, not a crash', () {
      final decoded = UiNode.fromWire({
        'nodeType': 'not_a_node',
        'contractId': 'x',
      });

      expect(decoded.isOk, isFalse);
      expect(
        decoded.getOrThrow,
        throwsA(isA<StateError>()),
      );
    });

    test('resolvePath addresses inherited and branch fields', () {
      final contractId = UiNode.resolvePath('/contractId');
      final enabled = UiNode.resolvePath('/enabled');

      expect(contractId, isNotNull);
      expect(enabled, isNotNull);

      expect(contractId!.get(layout), 'layout.row');
      expect(enabled!.get(interactive), isTrue);
      expect(enabled.get(layout), isNull);

      final renamed = contractId.set(layout, 'layout.column');
      expect(renamed, isA<LayoutUiNode>());
      expect(renamed.contractId, 'layout.column');

      final disabled = enabled.set(interactive, false);
      expect(disabled, isA<InteractiveUiNode>());
      expect((disabled as InteractiveUiNode).enabled, isFalse);
    });
  });

  group('UiScreenDocument entity', () {
    final document = UiScreenDocument.fromTrusted(
      screenId: 'home',
      title: 'Home',
      schemaVersion: 1,
      root: layout,
      initialLocalParams: {'theme': 'dark', 'count': 2},
    );

    test('round-trips through the entity wire codec', () {
      final wire = document.toWire();
      final decoded = UiScreenDocument.fromWire(wire);

      expect(decoded.isOk, isTrue, reason: wire.toString());
      expect(decoded.valueOrNull, document);
      expect(decoded.valueOrNull!.root, layout);
      expect(decoded.valueOrNull!.initialLocalParams, {
        'theme': 'dark',
        'count': 2,
      });
    });

    test('the principal key is screenId', () {
      expect(
        UiScreenDocument.descriptor.principalKeyField.name,
        'screenId',
      );
      expect(document.principalKey, 'home');
    });

    test('UiScreenDocumentPatch applies field-wise changes', () {
      final empty = UiScreenDocumentPatch();
      expect(empty.isEmpty, isTrue);

      final patch = UiScreenDocumentPatch()
          .withTitle('Renamed')
          .withRoot(display);
      final patched = patch.apply(document);

      expect(patched.title, 'Renamed');
      expect(patched.root, display);
      // Untouched fields keep the target's values.
      expect(patched.screenId, 'home');
      expect(patched.schemaVersion, 1);
      expect(patched.initialLocalParams, document.initialLocalParams);
    });

    test('the entity resolvePath descends into the node AST', () {
      final rootText = UiScreenDocument.resolvePath('/root/children');
      expect(rootText, isNotNull);
      expect(rootText!.get(document), hasLength(1));
    });
  });

  group('trust-boundary guarantees', () {
    test('a mistyped field is a violation naming its JSON pointer', () {
      final decoded = UiNode.fromWire({
        'nodeType': 'zfa_column_node',
        'contractId': 'layout.row',
        'children': 'not-a-list',
      });

      expect(decoded, isA<BoundaryErr<UiNode>>());
      final violation = (decoded as BoundaryErr<UiNode>).violations.single;
      expect(violation.path, '/children');
      expect(violation.expected, 'List<Object?>');
      expect(violation.actual, startsWith('String'));
    });

    test('a missing required field is a violation naming its pointer', () {
      final decoded = UiNode.fromWire({'nodeType': 'display_ui_node'});

      expect(decoded, isA<BoundaryErr<UiNode>>());
      final violation = (decoded as BoundaryErr<UiNode>).violations.single;
      expect(violation.path, '/contractId');
    });

    test('encode and decode both enforce the depth cap', () {
      UiNode chain(int levels) => levels == 0
          ? display
          : ZfaColumnNode.fromTrusted(
              contractId: 'layout.$levels',
              children: [chain(levels - 1)],
            );

      final deep = chain(70);
      expect(deep.toWire, throwsStateError);

      final wire = deep.toWire(maxDepth: 1000);
      final decoded = UiNode.fromWire(wire);
      expect(decoded, isA<BoundaryErr<UiNode>>());
      expect(
        (decoded as BoundaryErr<UiNode>)
            .violations
            .map((violation) => violation.code),
        contains('max_depth_exceeded'),
      );
    });

    test('UiScreenDocument requires initialLocalParams on the wire', () {
      final decoded = UiScreenDocument.fromWire({
        'screenId': 'home',
        'title': 'Home',
        'schemaVersion': 1,
        'root': display.toWire(),
      });

      expect(decoded, isA<BoundaryErr<UiScreenDocument>>());
      final violation =
          (decoded as BoundaryErr<UiScreenDocument>).violations.single;
      expect(violation.path, '/initialLocalParams');
    });
  });
}
