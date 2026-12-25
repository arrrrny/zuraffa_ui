// #268: the rich card / dashboard vocabulary.
//
// Every new variant is exercised on the generated wire surface: a strict
// `toWire`/`fromWire` round-trip, and a document carrying all of them passes
// the v8 trust boundary. No mirrors, no dynamic property maps.
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';

/// One instance of every variant this issue added or extended.
List<UiNode> richNodes() => <UiNode>[
  ZfaWrapNode.fromTrusted(
    contractId: 'layout.wrap',
    children: const <UiNode>[
      ZfaTextNode.fromTrusted(contractId: 'wrap.a', text: 'a'),
      ZfaTextNode.fromTrusted(contractId: 'wrap.b', text: 'b'),
    ],
    alignment: 'spaceBetween',
    crossAxisAlignment: 'center',
    spacing: 8,
    runSpacing: 4,
  ),
  ZfaTabsNode.fromTrusted(
    contractId: 'layout.tabs',
    labels: const <String>['Overview', 'Details'],
    initialIndex: 1,
    children: const <UiNode>[
      ZfaTextNode.fromTrusted(contractId: 'tabs.a', text: 'a'),
      ZfaTextNode.fromTrusted(contractId: 'tabs.b', text: 'b'),
    ],
  ),
  ZfaAccordionNode.fromTrusted(
    contractId: 'layout.accordion',
    labels: const <String>['Breakdown'],
    allowMultiple: true,
    initialOpen: const <int>[0],
    children: const <UiNode>[
      ZfaTextNode.fromTrusted(contractId: 'accordion.a', text: 'a'),
    ],
  ),
  const ZfaDividerNode.fromTrusted(
    contractId: 'display.divider',
    orientation: 'vertical',
    thickness: 2,
  ),
  const ZfaSpacerNode.fromTrusted(contractId: 'display.spacer', size: 12),
  const ZfaAvatarNode.fromTrusted(
    contractId: 'display.avatar',
    src: 'https://example.invalid/avatar.png',
    fallback: 'ZA',
    size: 32,
  ),
  const ZfaAlertNode.fromTrusted(
    contractId: 'display.alert',
    title: 'Heads up',
    text: 'Renewal pending',
    variant: 'destructive',
    icon: 'circle-alert',
  ),
  const ZfaMetricNode.fromTrusted(
    contractId: 'display.metric',
    label: 'Conversion',
    value: '12.4%',
    delta: '+2.1%',
    trend: 'up',
  ),
  const ZfaRatingNode.fromTrusted(
    contractId: 'display.rating',
    score: 4.5,
    maxScore: 5,
    count: 128,
  ),
  const ZfaTextNode.fromTrusted(
    contractId: 'display.text',
    text: 'clipped',
    maxLines: 2,
    overflow: 'ellipsis',
    textAlign: 'center',
  ),
  ZfaCardNode.fromTrusted(
    contractId: 'layout.card',
    onTapIntent: const <String, Object?>{'action': 'openDetails'},
    children: const <UiNode>[
      ZfaTextNode.fromTrusted(contractId: 'card.a', text: 'a'),
    ],
  ),
];

void main() {
  group('rich node vocabulary', () {
    test('every new variant round-trips strictly', () {
      for (final node in richNodes()) {
        final wire = node.toWire();
        final decoded = UiNode.fromWire(wire, mode: ZorphyWireMode.strict);

        expect(
          decoded.isOk,
          isTrue,
          reason:
              '$wire: ${decoded.fold((_) => '', (error) => error.violations)}',
        );
        expect(decoded.valueOrNull, node, reason: '$wire');
        expect(decoded.valueOrNull!.toWire(), wire, reason: '$wire');
      }
    });

    test('a document carrying all of them passes the boundary parser', () {
      final document = UiScreenDocument.fromTrusted(
        screenId: 'rich',
        title: 'Rich',
        schemaVersion: 8,
        root: ZfaColumnNode.fromTrusted(
          contractId: 'root',
          children: richNodes(),
        ),
        initialLocalParams: const <String, Object?>{},
      );

      final result = const UiScreenBoundaryParser().parse(document.toWire());

      expect(
        result.isOk,
        isTrue,
        reason: result.fold(
          (_) => '',
          (error) =>
              error.violations.map((v) => '${v.path}: ${v.code}').join(', '),
        ),
      );
      expect(result.valueOrNull!.root, document.root);
    });

    test('the new layout children are walked by the parser', () {
      // A duplicate contractId nested under the new layout variants is caught
      // exactly as it is under a column: the traversal is by branch, not by
      // variant name.
      final document = UiScreenDocument.fromTrusted(
        screenId: 'rich',
        title: 'Rich',
        schemaVersion: 8,
        root: ZfaTabsNode.fromTrusted(
          contractId: 'layout.tabs',
          children: <UiNode>[
            ZfaAccordionNode.fromTrusted(
              contractId: 'layout.accordion',
              children: const <UiNode>[
                ZfaTextNode.fromTrusted(
                  contractId: 'duplicate',
                  text: 'first',
                ),
              ],
            ),
            ZfaWrapNode.fromTrusted(
              contractId: 'layout.wrap',
              children: const <UiNode>[
                ZfaTextNode.fromTrusted(
                  contractId: 'duplicate',
                  text: 'second',
                ),
              ],
            ),
          ],
        ),
        initialLocalParams: const <String, Object?>{},
      );

      final result = const UiScreenBoundaryParser().parse(document.toWire());

      expect(result.isOk, isFalse);
      expect(
        result.fold(
          (_) => const <String>[],
          (error) => error.violations.map((v) => v.code).toList(),
        ),
        contains('duplicate_contract_id'),
      );
    });
  });

  group('UiStyle layout fields', () {
    const style = UiStyle.fromTrusted(
      flex: 2,
      width: 120,
      height: 48,
      maxWidth: 200,
      margin: 8,
      alignment: 'centerRight',
    );

    test('round-trip through the wire', () {
      final decoded = UiStyle.fromWire(style.toWire());

      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, style);
      expect(decoded.valueOrNull!.toWire(), style.toWire());
    });

    test('accept a token margin as well as a number', () {
      const token = UiStyle.fromTrusted(margin: 'space.md');
      final decoded = UiStyle.fromWire(token.toWire());

      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull!.margin, 'space.md');
    });

    test('the strict reader rejects an unknown style key', () {
      final wire = <String, Object?>{'warpSpeed': 9};
      final decoded = UiStyle.fromWire(wire, mode: ZorphyWireMode.strict);

      expect(decoded.isOk, isFalse);
    });
  });
}
