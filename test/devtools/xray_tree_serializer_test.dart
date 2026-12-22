// Issue #181: the debug/profile-only UiNode X-Ray serializer and diff engine.
//
// Every assertion runs on the pure data surface: a captured snapshot is
// deterministic across captures, it carries the contract identity, the
// semantic/text/value metadata, visibility, enabled state, slot bindings,
// locale and text direction of every node, and the structural diff keys its
// added/removed/changed entries by contractId. The release guard is asserted
// by capturing with an explicit release mode: the payload is disabled and
// retains no node.
//
// The deprecated `toJson()` aliases (issue #262) are exercised on purpose.
// ignore_for_file: deprecated_member_use_from_same_package
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';

UiNode _tree() => ZfaColumnNode.fromTrusted(
  contractId: 'screen-root',
  children: [
    const ZfaTextNode.fromTrusted(
      contractId: 'title-text',
      text: 'Hello',
    ),
    const ZfaImageNode.fromTrusted(
      contractId: 'hero-image',
      src: 'https://example.test/hero.png',
      alt: 'Hero',
    ),
    InteractiveUiNode.fromTrusted(
      contractId: 'checkout-button',
      enabled: true,
      interactiveType: 'button',
      label: 'Checkout',
      bind: 'ui:/total',
      onTapIntent: const <String, Object?>{'kind': 'checkout'},
    ),
    SlotUiNode.fromTrusted(
      contractId: 'webview-slot',
      slotName: 'zikzak.webview',
      slotParams: const <String, Object?>{'b': 2, 'a': 1},
    ),
  ],
);

ZfaXrayCaptureContext _context({
  String locale = 'en',
  TextDirection direction = TextDirection.ltr,
  bool Function(UiNode node)? isVisible,
  ZfaXrayBuildMode? mode,
}) => ZfaXrayCaptureContext(
  locale: locale,
  textDirection: direction,
  isVisible: isVisible,
  mode: mode,
);

ZfaXrayTreeSnapshot _capture({
  UiNode? root,
  String locale = 'en',
  TextDirection direction = TextDirection.ltr,
  bool Function(UiNode node)? isVisible,
  ZfaXrayBuildMode? mode,
}) => ZfaXrayTreeSnapshot.capture(
  root ?? _tree(),
  context: _context(
    locale: locale,
    direction: direction,
    isVisible: isVisible,
    mode: mode,
  ),
);

Map<String, Object?> _node(ZfaXrayTreeSnapshot snapshot, String contractId) =>
    snapshot.byContractId[contractId]!.debugJson();

UiNode _orderedRoot(List<String> contractIds) => ZfaColumnNode.fromTrusted(
  contractId: 'root',
  children: [
    for (final contractId in contractIds)
      ZfaTextNode.fromTrusted(contractId: contractId, text: contractId),
  ],
);

UiNode _nested({
  required List<String> left,
  required List<String> right,
}) => ZfaColumnNode.fromTrusted(
  contractId: 'root',
  children: [
    ZfaColumnNode.fromTrusted(
      contractId: 'left',
      children: [
        for (final contractId in left)
          ZfaTextNode.fromTrusted(contractId: contractId, text: contractId),
      ],
    ),
    ZfaColumnNode.fromTrusted(
      contractId: 'right',
      children: [
        for (final contractId in right)
          ZfaTextNode.fromTrusted(contractId: contractId, text: contractId),
      ],
    ),
  ],
);

void main() {
  group('ZfaXrayBuildMode', () {
    test('the current mode is a debug-mode surface in this test build', () {
      expect(ZfaXrayBuildMode.current, ZfaXrayBuildMode.debug);
      expect(ZfaXrayBuildMode.current.isEnabled, isTrue);
      expect(ZfaXrayBuildMode.profile.isEnabled, isTrue);
      expect(ZfaXrayBuildMode.release.isEnabled, isFalse);
    });
  });

  group('tree serialization', () {
    test('is deterministic across captures of the same tree', () {
      final first = jsonEncode(_capture().debugJson());
      final second = jsonEncode(_capture().debugJson());
      final third = jsonEncode(_capture().debugJson());

      expect(second, first);
      expect(third, first);
    });

    test('keys every node by contractId in pre-order', () {
      final snapshot = _capture();

      expect(snapshot.byContractId.keys, [
        'screen-root',
        'title-text',
        'hero-image',
        'checkout-button',
        'webview-slot',
      ]);
      expect(snapshot.root!.contractId, 'screen-root');
    });

    test('carries the xray bridge identity aliases', () {
      final root = _capture().debugJson()['root']! as Map<String, Object?>;

      expect(root['id'], 'screen-root');
      expect(root['name'], 'ZfaColumnNode');
      expect(root['contractId'], 'screen-root');
      expect(root['nodeType'], 'ZfaColumnNode');
      expect(
        (root['children']! as List<Object?>).cast<Map<String, Object?>>().map(
          (child) => child['id'],
        ),
        ['title-text', 'hero-image', 'checkout-button', 'webview-slot'],
      );
    });

    test('records text, semantics label and bound value', () {
      final snapshot = _capture();

      final title = _node(snapshot, 'title-text');
      expect(title['text'], 'Hello');
      expect(title['semanticsLabel'], 'Hello');

      final image = _node(snapshot, 'hero-image');
      expect(image['semanticsLabel'], 'Hero');

      final button = _node(snapshot, 'checkout-button');
      expect(button['semanticsLabel'], 'Checkout');
      expect(button['value'], 'ui:/total');
      expect(button['enabled'], isTrue);
    });

    test('records a disabled interactive node as disabled', () {
      final snapshot = _capture(
        root: InteractiveUiNode.fromTrusted(
          contractId: 'disabled-button',
          enabled: false,
          label: 'Nope',
        ),
      );

      expect(_node(snapshot, 'disabled-button')['enabled'], isFalse);
      expect(_node(snapshot, 'disabled-button')['semanticsLabel'], 'Nope');
    });

    test('records slot bindings with canonicalized params', () {
      final slot = _node(_capture(), 'webview-slot');

      expect(slot['slot'], {
        'name': 'zikzak.webview',
        'params': {'a': 1, 'b': 2},
      });
    });

    test('a non-JSON slot param is an explicit marker, not a toString', () {
      final root = SlotUiNode.fromTrusted(
        contractId: 'opaque-slot',
        slotName: 'zikzak.opaque',
        slotParams: <String, Object?>{'when': Object()},
      );

      final slot =
          _node(_capture(root: root), 'opaque-slot')['slot']!
              as Map<String, Object?>;
      final params = slot['params']! as Map<String, Object?>;

      expect(params['when'], startsWith('<unsupported:'));
      expect(params['when'], isNot(contains('Instance of')));
    });

    test('records the active locale and LTR direction on every node', () {
      final snapshot = _capture();

      for (final node in snapshot.nodes) {
        final json = node.debugJson();
        expect(json['locale'], 'en');
        expect(json['textDirection'], 'ltr');
      }
    });

    test('records RTL direction and locale on every node', () {
      final snapshot = _capture(locale: 'ar', direction: TextDirection.rtl);

      for (final node in snapshot.nodes) {
        final json = node.debugJson();
        expect(json['locale'], 'ar');
        expect(json['textDirection'], 'rtl');
      }
    });

    test('resolves visibility through the injected evaluator', () {
      final root = ZfaColumnNode.fromTrusted(
        contractId: 'root',
        children: [
          const ZfaTextNode.fromTrusted(
            contractId: 'conditional',
            text: 'maybe',
            visibleWhen: 'ui:/show',
          ),
        ],
      );

      final hidden = _capture(root: root, isVisible: (_) => false);
      expect(_node(hidden, 'conditional')['visible'], isFalse);
      expect(_node(hidden, 'conditional')['visibleWhen'], 'ui:/show');

      final shown = _capture(root: root, isVisible: (_) => true);
      expect(_node(shown, 'conditional')['visible'], isTrue);
    });

    test('a node without an expression is visible by default', () {
      expect(_node(_capture(), 'title-text')['visible'], isTrue);
      expect(_node(_capture(), 'title-text')['visibleWhen'], isNull);
    });

    test('walks layout, collection, async boundary and scaffold slots', () {
      final root = ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'scaffold',
        appBar: const ZfaTextNode.fromTrusted(
          contractId: 'app-bar',
          text: 'bar',
        ),
        children: [
          CollectionUiNode.fromTrusted(
            contractId: 'collection',
            items: [
              const ZfaTextNode.fromTrusted(
                contractId: 'item',
                text: 'one',
              ),
            ],
            itemTemplate: const ZfaTextNode.fromTrusted(
              contractId: 'row-template',
              text: 'row',
            ),
          ),
          AsyncBoundaryUiNode.fromTrusted(
            contractId: 'async',
            bind: 'domain:/items',
            loadingNode: const ZfaTextNode.fromTrusted(
              contractId: 'loading',
              text: '…',
            ),
            errorNode: const ZfaTextNode.fromTrusted(
              contractId: 'error',
              text: '!',
            ),
            contentNode: const ZfaTextNode.fromTrusted(
              contractId: 'content',
              text: 'ok',
            ),
          ),
        ],
      );

      expect(_capture(root: root).byContractId.keys, [
        'scaffold',
        'collection',
        'item',
        'row-template',
        'async',
        'loading',
        'error',
        'content',
        'app-bar',
      ]);
    });

    test('duplicate contractIds get deterministic occurrence keys', () {
      final root = ZfaColumnNode.fromTrusted(
        contractId: 'dup',
        children: [
          const ZfaTextNode.fromTrusted(contractId: 'dup', text: 'a'),
          const ZfaTextNode.fromTrusted(contractId: 'dup', text: 'b'),
        ],
      );

      final snapshot = _capture(root: root);

      expect(snapshot.byContractId.keys, ['dup', 'dup#2', 'dup#3']);
      expect(snapshot.byContractId['dup#2']!.text, 'a');
      expect(snapshot.byContractId['dup#3']!.text, 'b');
    });
  });

  group('release guard', () {
    test('a release-mode capture is a disabled, empty payload', () {
      final snapshot = _capture(mode: ZfaXrayBuildMode.release);

      expect(snapshot.isEnabled, isFalse);
      expect(snapshot.isEmpty, isTrue);
      expect(snapshot.root, isNull);
      expect(snapshot.nodes, isEmpty);
      expect(snapshot.debugJson(), {'enabled': false, 'root': null});
    });

    test('a profile-mode capture is enabled', () {
      final snapshot = _capture(mode: ZfaXrayBuildMode.profile);

      expect(snapshot.isEnabled, isTrue);
      expect(snapshot.root, isNotNull);
    });

    test('a debug-mode capture is enabled', () {
      final snapshot = _capture(mode: ZfaXrayBuildMode.debug);

      expect(snapshot.isEnabled, isTrue);
      expect(snapshot.debugJson()['enabled'], isTrue);
    });
  });

  group('structural diff', () {
    test('reports added, removed and changed entries by contractId', () {
      final before = _capture();
      final after = _capture(
        root: ZfaColumnNode.fromTrusted(
          contractId: 'screen-root',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'title-text',
              text: 'Hello, changed',
            ),
            const ZfaImageNode.fromTrusted(
              contractId: 'hero-image',
              src: 'https://example.test/hero.png',
              alt: 'Hero',
            ),
            InteractiveUiNode.fromTrusted(
              contractId: 'checkout-button',
              enabled: true,
              interactiveType: 'button',
              label: 'Checkout',
              bind: 'ui:/total',
            ),
            SlotUiNode.fromTrusted(
              contractId: 'webview-slot',
              slotName: 'zikzak.webview',
              slotParams: const <String, Object?>{'b': 2, 'a': 1},
            ),
            const ZfaTextNode.fromTrusted(
              contractId: 'new-node',
              text: 'new',
            ),
          ],
        ),
      );

      final diff = ZfaXrayDiff.between(before, after);

      expect(diff.added, ['new-node']);
      expect(diff.removed, isEmpty);
      expect(diff.changed.keys, ['title-text']);
      // A text node's semantics label IS its text, so both fields change.
      expect(diff.changed['title-text']!.changedFields, [
        'semanticsLabel',
        'text',
      ]);
      expect(diff.changed['title-text']!.before.text, 'Hello');
      expect(diff.changed['title-text']!.after.text, 'Hello, changed');
      expect(diff.isEmpty, isFalse);
    });

    test('a removed node is reported once by contractId', () {
      final before = _capture();
      final after = _capture(
        root: ZfaColumnNode.fromTrusted(
          contractId: 'screen-root',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'title-text',
              text: 'Hello',
            ),
          ],
        ),
      );

      final diff = ZfaXrayDiff.between(before, after);

      expect(diff.added, isEmpty);
      expect(diff.removed, [
        'checkout-button',
        'hero-image',
        'webview-slot',
      ]);
      expect(diff.changed, isEmpty);
    });

    test('a slot change is a changed entry naming the slot field', () {
      final before = _capture();
      final after = _capture(
        root: ZfaColumnNode.fromTrusted(
          contractId: 'screen-root',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'title-text',
              text: 'Hello',
            ),
            const ZfaImageNode.fromTrusted(
              contractId: 'hero-image',
              src: 'https://example.test/hero.png',
              alt: 'Hero',
            ),
            InteractiveUiNode.fromTrusted(
              contractId: 'checkout-button',
              enabled: true,
              interactiveType: 'button',
              label: 'Checkout',
              bind: 'ui:/total',
              onTapIntent: const <String, Object?>{'kind': 'checkout'},
            ),
            SlotUiNode.fromTrusted(
              contractId: 'webview-slot',
              slotName: 'zikzak.webview',
              slotParams: const <String, Object?>{'b': 3, 'a': 1},
            ),
          ],
        ),
      );

      final diff = ZfaXrayDiff.between(before, after);

      expect(diff.changed.keys, ['webview-slot']);
      expect(diff.changed['webview-slot']!.changedFields, ['slot']);
    });

    test('a locale change is a changed entry naming the locale field', () {
      final diff = ZfaXrayDiff.between(
        _capture(),
        _capture(locale: 'ar'),
      );

      expect(diff.changed.keys, contains('screen-root'));
      expect(diff.changed['screen-root']!.changedFields, ['locale']);
    });

    test('an RTL direction change is a changed entry naming direction', () {
      final diff = ZfaXrayDiff.between(
        _capture(),
        _capture(direction: TextDirection.rtl),
      );

      expect(diff.changed.keys, contains('screen-root'));
      expect(diff.changed['screen-root']!.changedFields, ['textDirection']);
    });

    test('an unchanged tree diffs empty', () {
      final diff = ZfaXrayDiff.between(_capture(), _capture());

      expect(diff.isEmpty, isTrue);
      expect(diff.added, isEmpty);
      expect(diff.removed, isEmpty);
      expect(diff.changed, isEmpty);
      expect(diff.moved, isEmpty);
      expect(diff.debugJson()['added'], isEmpty);
      expect(diff.debugJson()['removed'], isEmpty);
      expect(diff.debugJson()['changed'], isEmpty);
      expect(diff.debugJson()['moved'], isEmpty);
    });

    test('a sibling reorder is a move, not an empty diff', () {
      final diff = ZfaXrayDiff.between(
        _capture(root: _orderedRoot(['a', 'b'])),
        _capture(root: _orderedRoot(['b', 'a'])),
      );

      expect(diff.added, isEmpty);
      expect(diff.removed, isEmpty);
      expect(diff.changed, isEmpty);
      expect(diff.isEmpty, isFalse);
      expect(diff.moved.map((move) => move.contractId), ['a', 'b']);
      expect(diff.moved.every((move) => move.fromParent == 'root'), isTrue);
      expect(diff.moved.every((move) => move.toParent == 'root'), isTrue);
      expect(diff.moved.first.fromIndex, 0);
      expect(diff.moved.first.toIndex, 1);
      expect(diff.debugJson()['moved'], hasLength(2));
    });

    test('inserting a sibling does not report the shifted nodes as moved', () {
      final diff = ZfaXrayDiff.between(
        _capture(root: _orderedRoot(['a', 'b'])),
        _capture(root: _orderedRoot(['x', 'a', 'b'])),
      );

      expect(diff.added, ['x']);
      expect(diff.moved, isEmpty);
    });

    test('a reparented node is a move naming both parents', () {
      final diff = ZfaXrayDiff.between(
        _capture(
          root: _nested(left: ['x'], right: []),
        ),
        _capture(
          root: _nested(left: [], right: ['x']),
        ),
      );

      expect(diff.added, isEmpty);
      expect(diff.removed, isEmpty);
      expect(diff.changed, isEmpty);
      expect(diff.isEmpty, isFalse);
      expect(diff.moved, hasLength(1));
      final move = diff.moved.single;
      expect(move.contractId, 'x');
      expect(move.fromParent, 'left');
      expect(move.toParent, 'right');
      expect(move.fromIndex, 0);
      expect(move.toIndex, 0);
      final json = move.debugJson();
      expect(
        (json['from']! as Map<String, Object?>)['parent'],
        'left',
      );
      expect((json['to']! as Map<String, Object?>)['parent'], 'right');
    });

    test('a duplicate change carries its occurrence key', () {
      UiNode duplicates(String second) => ZfaColumnNode.fromTrusted(
        contractId: 'root',
        children: [
          const ZfaTextNode.fromTrusted(contractId: 'dup', text: 'a'),
          ZfaTextNode.fromTrusted(contractId: 'dup', text: second),
        ],
      );

      final diff = ZfaXrayDiff.between(
        _capture(root: duplicates('b')),
        _capture(root: duplicates('c')),
      );

      expect(diff.changed.keys, ['dup#2']);
      final change = diff.changed['dup#2']!;
      expect(change.occurrenceKey, 'dup#2');
      expect(change.contractId, 'dup');
      expect(change.debugJson()['occurrenceKey'], 'dup#2');
    });

    test('changed entries are ordered by contractId', () {
      final root = ZfaColumnNode.fromTrusted(
        contractId: 'root',
        children: [
          const ZfaTextNode.fromTrusted(contractId: 'zeta', text: '1'),
          const ZfaTextNode.fromTrusted(contractId: 'alpha', text: '1'),
          const ZfaTextNode.fromTrusted(contractId: 'mid', text: '1'),
        ],
      );
      final after = ZfaColumnNode.fromTrusted(
        contractId: 'root',
        children: [
          const ZfaTextNode.fromTrusted(contractId: 'zeta', text: '2'),
          const ZfaTextNode.fromTrusted(contractId: 'alpha', text: '2'),
          const ZfaTextNode.fromTrusted(contractId: 'mid', text: '2'),
        ],
      );

      final diff = ZfaXrayDiff.between(
        _capture(root: root),
        _capture(root: after),
      );

      expect(diff.changed.keys, ['alpha', 'mid', 'zeta']);
    });

    test('the JSON carries the bridge before/after trees', () {
      final before = _capture();
      final after = _capture(
        root: ZfaColumnNode.fromTrusted(
          contractId: 'screen-root',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'title-text',
              text: 'Changed',
            ),
          ],
        ),
      );

      final json = ZfaXrayDiff.between(before, after).debugJson();
      final beforeTree = json['before']! as Map<String, Object?>;
      final afterTree = json['after']! as Map<String, Object?>;

      expect(beforeTree['id'], 'screen-root');
      expect(beforeTree['name'], 'ZfaColumnNode');
      expect(afterTree['id'], 'screen-root');
      expect(
        json['changed']! as Map<String, Object?>,
        contains('title-text'),
      );
    });
  });

  // Issue #266: the live element capture and the action hook feed pre-built
  // node subtrees into the same snapshot/index/diff machinery, so `fromRoot`
  // is the AST-independent entry point and the new metadata fields round-trip
  // through the deterministic JSON.
  group('element-tree payload', () {
    ZfaXrayNodeSnapshot leaf(String contractId) => ZfaXrayNodeSnapshot(
      contractId: contractId,
      nodeType: 'Text',
      visible: true,
      enabled: true,
      locale: 'en',
      textDirection: 'ltr',
    );

    test('fromRoot indexes a pre-built subtree with occurrence keys', () {
      final root = ZfaXrayNodeSnapshot(
        contractId: 'row.root',
        nodeType: 'Row',
        visible: true,
        enabled: true,
        locale: 'en',
        textDirection: 'ltr',
        resolvedText: 'Hello 19.90',
        resolvedValue: 19.9,
        hitTestable: true,
        scrollable: true,
        layer: 'overlay',
        interactiveActions: const <String>['tap', 'enterText'],
        templateContractId: 'row.template',
        rowKey: '42',
        bounds: const ZfaXrayBounds(x: 1, y: 2, width: 30, height: 40),
        children: <ZfaXrayNodeSnapshot>[leaf('dup'), leaf('dup')],
      );

      final snapshot = ZfaXrayTreeSnapshot.fromRoot(root);

      expect(snapshot.isEnabled, isTrue);
      expect(snapshot.byContractId.keys, <String>[
        'row.root',
        'dup',
        'dup#2',
      ]);
      final json = snapshot.debugJson()['root']! as Map<String, Object?>;
      expect(json['resolvedText'], 'Hello 19.90');
      expect(json['resolvedValue'], 19.9);
      expect(json['hitTestable'], isTrue);
      expect(json['scrollable'], isTrue);
      expect(json['layer'], 'overlay');
      expect(json['interactiveActions'], <String>['tap', 'enterText']);
      expect(json['templateContractId'], 'row.template');
      expect(json['rowKey'], '42');
      expect(json['bounds'], <String, Object?>{
        'x': 1.0,
        'y': 2.0,
        'width': 30.0,
        'height': 40.0,
      });
    });

    test('fromRoot answers the disabled payload in release mode', () {
      final snapshot = ZfaXrayTreeSnapshot.fromRoot(
        leaf('leaf'),
        mode: ZfaXrayBuildMode.release,
      );

      expect(snapshot.isEnabled, isFalse);
      expect(snapshot.root, isNull);
      expect(snapshot.byContractId, isEmpty);
    });

    test('bounds compare by value and expose their center', () {
      const a = ZfaXrayBounds(x: 1, y: 2, width: 30, height: 40);
      const b = ZfaXrayBounds(x: 1, y: 2, width: 30, height: 40);
      const c = ZfaXrayBounds(x: 0, y: 2, width: 30, height: 40);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a.center, const Offset(16, 22));
      expect(a.toString(), contains('30.0'));
    });
  });

  // Issue #262: `toJson()` was renamed to `debugJson()` in 8.0.0-dev.58
  // without a deprecation window. The forwarding aliases keep a dev.51-era
  // consumer compiling, and each must serialize exactly like its target.
  group('deprecated toJson aliases', () {
    test('ZfaXrayNodeSnapshot.toJson forwards to debugJson', () {
      final node = _capture().root!;

      expect(node.toJson(), node.debugJson());
    });

    test('ZfaXrayTreeSnapshot.toJson forwards to debugJson', () {
      final snapshot = _capture();

      expect(snapshot.toJson(), snapshot.debugJson());
    });

    test('ZfaXrayNodeChange.toJson forwards to debugJson', () {
      final diff = ZfaXrayDiff.between(_capture(), _capture(locale: 'ar'));
      final change = diff.changed.values.first;

      expect(change.toJson(), change.debugJson());
    });

    test('ZfaXrayNodeMove.toJson forwards to debugJson', () {
      final diff = ZfaXrayDiff.between(
        _capture(root: _orderedRoot(['a', 'b'])),
        _capture(root: _orderedRoot(['b', 'a'])),
      );
      final move = diff.moved.first;

      expect(move.toJson(), move.debugJson());
    });

    test('ZfaXrayDiff.toJson forwards to debugJson', () {
      final diff = ZfaXrayDiff.between(_capture(), _capture(locale: 'ar'));

      expect(diff.toJson(), diff.debugJson());
    });
  });
}
