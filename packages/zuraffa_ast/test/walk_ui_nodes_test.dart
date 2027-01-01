// Canonical UiNode traversal coverage (issue #494).
//
// Imports ONLY `package:zuraffa_ast/zuraffa_ast.dart` (plus the pure-Dart
// `test` package): the helpers live in the pure-Dart AST, so `dart test` must
// run them with no Flutter SDK in the graph. Documents the exact contract
// `uiNodeChildren` / `walkUiNodes` guarantee:
//  - pre-order depth-first, document order;
//  - a ZfaResponsiveScaffoldNode slot that is already in children is visited
//    once (deduplicated by equality);
//  - collection items then the row template; async boundary templates in
//    loading/error/content order;
//  - deep trees (>1000) do not overflow the call stack (iterative).
import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

UiNode _col(String id, List<UiNode> children) => ZfaColumnNode.fromTrusted(
  contractId: id,
  children: children,
);

void main() {
  group('walkUiNodes', () {
    test('visits every node in pre-order document order', () {
      final tree = _col('root', [
        const ZfaTextNode.fromTrusted(contractId: 'leaf'),
        _col('mid', [const ZfaSpacerNode.fromTrusted(contractId: 'spacer')]),
      ]);
      expect(
        walkUiNodes(tree).map((n) => n.contractId).toList(),
        ['root', 'leaf', 'mid', 'spacer'],
      );
    });

    test(
      'does not duplicate a ZfaResponsiveScaffoldNode slot already in children',
      () {
        const shared = ZfaTextNode.fromTrusted(contractId: 'shared');
        final scaffold = ZfaResponsiveScaffoldNode.fromTrusted(
          contractId: 'scaffold',
          children: [shared],
          appBar: const ZfaTextNode.fromTrusted(contractId: 'bar'),
          body: shared,
        );
        final ids = walkUiNodes(scaffold).map((n) => n.contractId).toList();
        // body == shared must be visited once (as a child); appBar once as a
        // slot. Document order: children first, then the non-duplicated slot.
        expect(ids.where((id) => id == 'shared').length, 1);
        expect(ids.where((id) => id == 'bar').length, 1);
        expect(ids, ['scaffold', 'shared', 'bar']);
      },
    );

    test('visits collection items then the row template', () {
      final node = CollectionUiNode.fromTrusted(
        contractId: 'col',
        items: [const ZfaTextNode.fromTrusted(contractId: 'item')],
        itemTemplate: const ZfaTextNode.fromTrusted(contractId: 'tpl'),
      );
      expect(
        walkUiNodes(node).map((n) => n.contractId).toList(),
        ['col', 'item', 'tpl'],
      );
    });

    test('visits async boundary templates in loading/error/content order', () {
      final node = AsyncBoundaryUiNode.fromTrusted(
        contractId: 'async',
        bind: 'domain:/x',
        loadingNode: const ZfaTextNode.fromTrusted(contractId: 'loading'),
        errorNode: const ZfaTextNode.fromTrusted(contractId: 'error'),
        contentNode: const ZfaTextNode.fromTrusted(contractId: 'content'),
      );
      expect(
        walkUiNodes(node).map((n) => n.contractId).toList(),
        ['async', 'loading', 'error', 'content'],
      );
    });

    test('handles depth > 1000 without stack overflow', () {
      const depth = 1200;
      UiNode root = const ZfaTextNode.fromTrusted(contractId: 'leaf');
      for (var i = depth - 1; i >= 0; i--) {
        root = _col('col$i', [root]);
      }
      final visited = walkUiNodes(root).toList();
      expect(visited, hasLength(depth + 1));
      expect(visited.first.contractId, 'col0');
      expect(visited.last.contractId, 'leaf');
    });
  });

  group('uiNodeChildren', () {
    test('returns the direct children in document order for a layout node', () {
      final node = _col('p', [
        const ZfaTextNode.fromTrusted(contractId: 'a'),
        const ZfaTextNode.fromTrusted(contractId: 'b'),
      ]);
      expect(
        uiNodeChildren(node).map((n) => n.contractId).toList(),
        ['a', 'b'],
      );
    });

    test('deduplicates scaffold slots already present in children', () {
      const shared = ZfaTextNode.fromTrusted(contractId: 'shared');
      final scaffold = ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'scaffold',
        children: [shared],
        body: shared,
        rail: const ZfaTextNode.fromTrusted(contractId: 'rail'),
      );
      expect(
        uiNodeChildren(scaffold).map((n) => n.contractId).toList(),
        ['shared', 'rail'],
      );
    });

    test('returns no children for leaf branches', () {
      expect(
        uiNodeChildren(const ZfaTextNode.fromTrusted(contractId: 't')),
        isEmpty,
      );
      expect(
        uiNodeChildren(const ZfaSpacerNode.fromTrusted(contractId: 's')),
        isEmpty,
      );
      expect(
        uiNodeChildren(
          SlotUiNode.fromTrusted(contractId: 'slot', slotName: 'x'),
        ),
        isEmpty,
      );
      expect(
        uiNodeChildren(
          InteractiveUiNode.fromTrusted(contractId: 'btn', enabled: true),
        ),
        isEmpty,
      );
    });
  });
}
