// ZUI-010: the display branch is a sealed hierarchy of typed variants.
//
// The switch below is the acceptance proof for exhaustiveness: it has no
// default branch, so adding a display kind without handling it here would be a
// compile error, not a silent text fallback.
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';

String displayKind(DisplayUiNode node) => switch (node) {
  ZfaTextNode() => 'text',
  ZfaBadgeNode() => 'badge',
  ZfaImageNode() => 'image',
  ZfaPriceTagNode() => 'priceTag',
  ZfaIconNode() => 'icon',
  ZfaProgressNode() => 'progress',
  ZfaDividerNode() => 'divider',
  ZfaSpacerNode() => 'spacer',
  ZfaAvatarNode() => 'avatar',
  ZfaAlertNode() => 'alert',
  ZfaMetricNode() => 'metric',
  ZfaRatingNode() => 'rating',
};

void main() {
  group('display variants', () {
    test('every display kind is its own type', () {
      const nodes = <DisplayUiNode>[
        ZfaTextNode.fromTrusted(contractId: 'text', text: 'hello'),
        ZfaBadgeNode.fromTrusted(
          contractId: 'badge',
          text: 'new',
          variant: 'secondary',
        ),
        ZfaImageNode.fromTrusted(contractId: 'image', src: 'a.png'),
        ZfaPriceTagNode.fromTrusted(contractId: 'price', price: 10),
        ZfaIconNode.fromTrusted(contractId: 'icon', icon: 'shopping-cart'),
        ZfaProgressNode.fromTrusted(contractId: 'progress', value: 0.4),
        ZfaDividerNode.fromTrusted(contractId: 'divider'),
        ZfaSpacerNode.fromTrusted(contractId: 'spacer', size: 8),
        ZfaAvatarNode.fromTrusted(contractId: 'avatar', fallback: 'AB'),
        ZfaAlertNode.fromTrusted(contractId: 'alert', title: 'Heads up'),
        ZfaMetricNode.fromTrusted(contractId: 'metric', value: '12'),
        ZfaRatingNode.fromTrusted(contractId: 'rating', score: 4.5),
      ];

      expect(nodes.map(displayKind), <String>[
        'text',
        'badge',
        'image',
        'priceTag',
        'icon',
        'progress',
        'divider',
        'spacer',
        'avatar',
        'alert',
        'metric',
        'rating',
      ]);
    });

    test('each variant round-trips through its pinned wire golden', () {
      final cases = <(DisplayUiNode, Map<String, Object?>)>[
        (
          const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            text: 'hello',
            template: r'Hi ${store:Cart/total}',
          ),
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'display.text',
            'text': 'hello',
            'template': r'Hi ${store:Cart/total}',
          },
        ),
        (
          const ZfaBadgeNode.fromTrusted(
            contractId: 'display.badge',
            text: 'new',
            variant: 'secondary',
          ),
          <String, Object?>{
            'nodeType': 'zfa_badge_node',
            'contractId': 'display.badge',
            'text': 'new',
            'variant': 'secondary',
          },
        ),
        (
          const ZfaImageNode.fromTrusted(
            contractId: 'display.image',
            src: 'https://example.invalid/a.png',
            alt: 'product photo',
            fit: 'cover',
            width: 24,
            height: 16,
            size: 8,
          ),
          <String, Object?>{
            'nodeType': 'zfa_image_node',
            'contractId': 'display.image',
            'src': 'https://example.invalid/a.png',
            'alt': 'product photo',
            'fit': 'cover',
            'width': 24.0,
            'height': 16.0,
            'size': 8.0,
          },
        ),
        (
          const ZfaPriceTagNode.fromTrusted(
            contractId: 'display.price',
            price: 1234.5,
            compareAtPrice: 1500,
            currency: 'USD',
            compareAtBind: 'store:Product/1/compareAt',
          ),
          <String, Object?>{
            'nodeType': 'zfa_price_tag_node',
            'contractId': 'display.price',
            'price': 1234.5,
            'compareAtPrice': 1500.0,
            'currency': 'USD',
            'compareAtBind': 'store:Product/1/compareAt',
          },
        ),
        (
          const ZfaIconNode.fromTrusted(
            contractId: 'display.icon',
            icon: 'shopping-cart',
            size: 20,
            variant: 'accent.primary',
            alt: 'cart',
          ),
          <String, Object?>{
            'nodeType': 'zfa_icon_node',
            'contractId': 'display.icon',
            'icon': 'shopping-cart',
            'size': 20.0,
            'variant': 'accent.primary',
            'alt': 'cart',
          },
        ),
        (
          const ZfaProgressNode.fromTrusted(
            contractId: 'display.progress',
            value: 0.4,
            indeterminate: true,
            alt: 'upload',
          ),
          <String, Object?>{
            'nodeType': 'zfa_progress_node',
            'contractId': 'display.progress',
            'value': 0.4,
            'indeterminate': true,
            'alt': 'upload',
          },
        ),
      ];

      for (final (node, golden) in cases) {
        expect(node.toWire(), golden, reason: golden['nodeType']! as String);
        final decoded = UiNode.fromWire(golden);
        expect(decoded.isOk, isTrue, reason: golden.toString());
        expect(decoded.valueOrNull, node);
        expect(decoded.valueOrNull!.toWire(), golden);
      }
    });

    test('a progress payload cannot carry an image source', () {
      final decoded = ZfaProgressNode.fromWire(
        <String, Object?>{
          'nodeType': 'zfa_progress_node',
          'contractId': 'display.progress',
          'value': 0.4,
          'src': 'https://example.invalid/a.png',
        },
        mode: ZorphyWireMode.strict,
      );

      expect(decoded.isOk, isFalse);
      final error = decoded.fold(
        (value) => fail('expected a boundary error, decoded $value'),
        (error) => error,
      );
      expect(
        error.violations.map((violation) => violation.path),
        contains('/src'),
      );
    });

    test('initialLocalParams is snapshotted, never aliased to its source', () {
      final source = <String, Object?>{'theme': 'dark'};
      final document = UiScreenDocument.fromTrusted(
        screenId: 'home',
        title: 'Home',
        schemaVersion: 1,
        root: const ZfaTextNode.fromTrusted(
          contractId: 'display.root',
          text: 'root',
        ),
        initialLocalParams: source,
      );

      source['theme'] = 'light';
      source['added'] = 1;

      expect(document.initialLocalParams, <String, Object?>{'theme': 'dark'});
    });
  });
}
