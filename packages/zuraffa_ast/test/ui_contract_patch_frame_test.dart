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
Map<String, Object?> rawTextNode(String contractId, String text, String? extraKey) {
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
    test('patch: an op that rewrites a node contractId is rejected and leaves the document intact', () {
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
    });

    test('patch: an op that rewrites a node nodeType is rejected and leaves the document intact', () {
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
    });

    test('patch: applying a frame that yields duplicate contractIds is rejected (boundary re-validation)', () {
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
    });

    test('patch: an unknown field nested inside op.value under the op field name is not misclassified as the target field', () {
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
    });

    test('patch: a frame with an oversized op list is rejected by fromWire', () {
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
    });
  });
}