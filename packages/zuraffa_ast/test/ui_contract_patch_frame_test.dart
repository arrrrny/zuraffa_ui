// #500: UiScreenPatchFrame.apply must enforce depth/node/boundary limits,
// forbid identity/type mutation, apply in a single bounded pass, and match
// unknown-field violations against the exact target pointer.
//
// These tests fail on the unfixed tree (see the fix commit) and pass after it.
import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

UiScreenDocument document() => UiScreenDocument.fromTrusted(
  screenId: 'screen.one',
  title: 'One',
  schemaVersion: 8,
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.column',
    children: [
      const ZfaTextNode.fromTrusted(
        contractId: 'display.text',
        text: 'hello',
      ),
    ],
  ),
  initialLocalParams: const <String, Object?>{},
);

/// A raw child-node wire map carrying one extra unknown key [extraKey].
Map<String, Object?> rawTextNode(
  String contractId,
  String text,
  String? extraKey,
) {
  final map = <String, Object?>{
    'nodeType': 'zfa_text_node',
    'contractId': contractId,
    'text': text,
  };
  if (extraKey != null) {
    map[extraKey] = <Object?>[];
  }
  return map;
}

void main() {
  group('UiScreenPatchFrame limits (issue #500)', () {
    test(
      'patch: contractId rewrite is rejected, document intact',
      () {
        final doc = document();
        final frame = UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'display.text',
              field: 'contractId',
              value: 'hijacked',
            ),
          ],
        );
        expect(() => frame.apply(doc), throwsA(isA<Exception>()));
        final text = (doc.root as ZfaColumnNode).children.single as ZfaTextNode;
        expect(text.contractId, 'display.text');
      },
    );

    test(
      'patch: nodeType rewrite is rejected, document intact',
      () {
        final doc = document();
        final frame = UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'display.text',
              field: 'nodeType',
              value: 'zfa_badge_node',
            ),
          ],
        );
        expect(() => frame.apply(doc), throwsA(isA<Exception>()));
        final text = (doc.root as ZfaColumnNode).children.single as ZfaTextNode;
        expect(text.contractId, 'display.text');
        expect(text, isA<ZfaTextNode>());
      },
    );

    test(
      'patch: duplicate contractIds rejected (boundary)',
      () {
        final doc = document();
        final frame = UiScreenPatchFrame(
          revision: 1,
          ops: [
            UiPatchOp.set(
              contractId: 'layout.column',
              field: 'children',
              value: [
                rawTextNode('dup', 'a', null),
                rawTextNode('dup', 'b', null),
              ],
            ),
          ],
        );
        expect(() => frame.apply(doc), throwsA(isA<Exception>()));
        final column = doc.root;
        expect((column as ZfaColumnNode).children, hasLength(1));
      },
    );

    test(
      'patch: nested unknown field not misclassified',
      () {
        final doc = document();
        // The target's `children` is a valid field; the value embeds a nested
        // text node with an unknown `children` key. The old trailing-segment
        // match reported that nested key as the target's unknown field.
        final frame = UiScreenPatchFrame(
          revision: 1,
          ops: [
            UiPatchOp.set(
              contractId: 'layout.column',
              field: 'children',
              value: [
                rawTextNode('display.text', 'x', 'children'),
              ],
            ),
          ],
        );
        expect(() => frame.apply(doc), throwsA(isA<ArgumentError>()));
      },
    );

    test(
      'patch: a frame with an oversized op list is rejected by fromWire',
      () {
        final ops = <Map<String, Object?>>[
          for (var i = 0; i < 20000; i++)
            <String, Object?>{
              'op': 'set',
              'contractId': 'leaf.$i',
              'field': 'text',
              'value': 'v',
            },
        ];
        final decoded = UiScreenPatchFrame.fromWire(
          <String, Object?>{
            'protocolVersion': 1,
            'revision': 1,
            'ops': ops,
          },
        );
        expect(decoded, isA<WireErr<UiScreenPatchFrame>>());
      },
    );

    test('patch: contractId mutation throws UiPatchImmutableField', () {
      final doc = document();
      expect(
        () => UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'display.text',
              field: 'contractId',
              value: 'hijacked',
            ),
          ],
        ).apply(doc),
        throwsA(isA<UiPatchImmutableField>()),
      );
      expect((doc.root as ZfaColumnNode).children.single, isA<ZfaTextNode>());
    });

    // AC1 (issue #480): a contractId edit that would create a duplicate is
    // rejected. #500 forbids every contractId/nodeType mutation, so a rename
    // onto an existing id is rejected up front (UiPatchImmutableField) before
    // it can duplicate — the duplicate never reaches the boundary parser.
    test(
      'patch: contractId rename onto an existing id '
      '(would duplicate) is rejected',
      () {
        final doc = document();
        expect(
          () => UiScreenPatchFrame(
            revision: 1,
            ops: [
              const UiPatchOp.set(
                contractId: 'display.text',
                field: 'contractId',
                value: 'layout.column', // exists -> would duplicate
              ),
            ],
          ).apply(doc),
          throwsA(isA<UiPatchImmutableField>()),
        );
        // the document is untouched: the child is still display.text
        expect(
          (doc.root as ZfaColumnNode).children.single.contractId,
          'display.text',
        );
      },
    );

    test('patch: duplicate contractIds throw UiPatchBoundaryViolation', () {
      final doc = document();
      expect(
        () => UiScreenPatchFrame(
          revision: 1,
          ops: [
            UiPatchOp.set(
              contractId: 'layout.column',
              field: 'children',
              value: [
                rawTextNode('dup', 'a', null),
                rawTextNode('dup', 'b', null),
              ],
            ),
          ],
        ).apply(doc),
        throwsA(isA<UiPatchBoundaryViolation>()),
      );
    });

    test('patch: a document over the node cap is rejected (fails closed)', () {
      final big = UiScreenDocument.fromTrusted(
        screenId: 's',
        title: 't',
        schemaVersion: 8,
        root: ZfaColumnNode.fromTrusted(
          contractId: 'root',
          children: [
            for (var i = 0; i < 600; i++)
              ZfaTextNode.fromTrusted(contractId: 'leaf.$i', text: 't'),
          ],
        ),
        initialLocalParams: const <String, Object?>{},
      );
      expect(
        () => UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'leaf.0',
              field: 'text',
              value: 'x',
            ),
          ],
        ).apply(big),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('patch: a depth-64 conforming document still applies', () {
      UiNode node = const ZfaTextNode.fromTrusted(
        contractId: 'deep.text',
        text: 'x',
      );
      for (var i = 0; i < 64; i++) {
        node = ZfaColumnNode.fromTrusted(
          contractId: 'col.$i',
          children: [node],
        );
      }
      final doc = UiScreenDocument.fromTrusted(
        screenId: 's',
        title: 't',
        schemaVersion: 8,
        root: node,
        initialLocalParams: const <String, Object?>{},
      );
      final patched = UiScreenPatchFrame(
        revision: 1,
        ops: [
          const UiPatchOp.set(
            contractId: 'deep.text',
            field: 'text',
            value: 'updated',
          ),
        ],
      ).apply(doc);
      Map<String, Object?>? findWire(Object? value, String contractId) {
        if (value is Map<String, Object?>) {
          if (value['contractId'] == contractId) return value;
          for (final v in value.values) {
            final found = findWire(v, contractId);
            if (found != null) return found;
          }
        } else if (value is List) {
          for (final v in value) {
            final found = findWire(v, contractId);
            if (found != null) return found;
          }
        }
        return null;
      }

      expect(findWire(patched.root.toWire(), 'deep.text')?['text'], 'updated');
    });

    // Review finding on #539 (pool task 93a33cab): `apply` built its node
    // index once and never re-resolved targets, so an op after a structural
    // write silently mutated a replaced subtree and was dropped.
    test(
      'patch: op after a subtree replacement applies to the new subtree',
      () {
        final doc = document();
        final frame = UiScreenPatchFrame(
          revision: 2,
          ops: [
            // Structural op: replaces the root's children with a NEW
            // display.text node. The index built before this op points at
            // the old subtree, which is no longer in the tree.
            UiPatchOp.set(
              contractId: 'layout.column',
              field: 'children',
              value: [
                rawTextNode('display.text', 'first', null),
                rawTextNode('other.node', 'o', null),
              ],
            ),
            // Must land on the NEW display.text node, not be silently dropped.
            const UiPatchOp.set(
              contractId: 'display.text',
              field: 'text',
              value: 'second',
            ),
          ],
        );
        final patched = frame.apply(doc);
        final column = patched.root as ZfaColumnNode;
        final newText = column.children.whereType<ZfaTextNode>().firstWhere(
          (n) => n.contractId == 'display.text',
        );
        expect(newText.text, 'second');
      },
    );
  });
}
