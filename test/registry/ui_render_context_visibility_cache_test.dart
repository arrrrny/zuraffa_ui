// Regression for arrrrny/zuraffa_ui#506: the UiRenderContext._visibility
// cache was unbounded — every distinct (node, visibleWhen) pair minted an
// UiExpression (and its ZfaBoundSignal bindings) that accumulated until the
// context was disposed. The cache is a bounded LRU
// (maxVisibilityEntries = 256) that disposes evicted entries, and the
// expressions are owned by the context, not the node, so an eviction tears
// the reactive graph down immediately.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';

/// The smallest real controller: a visibility expression never dispatches.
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
  ) async => throw StateError('a visibility expression reached the controller');

  @override
  void dispose() {}
}

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

UiRenderContext _context() => UiRenderContext(
  controller: _TestController(),
  store: _store(),
  registry: ZfaWidgetRegistry.defaultRegistry(),
);

UiNode _hiddenNode(String id) => ZfaTextNode.fromTrusted(
  contractId: 'display.$id',
  text: id,
  visibleWhen: 'false',
);

void main() {
  group('render_context visibility cache is bounded', () {
    test('entries past the cap are evicted and disposed', () {
      final context = _context();
      const cap = 256;

      // Fill the cache to the cap. Nothing is re-touched, so the first entry
      // is the least-recently-used and the last the most-recent.
      for (var i = 0; i < cap; i++) {
        expect(context.isNodeVisible(_hiddenNode('n$i')), isFalse);
      }
      expect(context.cachedVisibilityExpressions.length, cap);
      final oldest = context.cachedVisibilityExpressions.first;
      final newest = context.cachedVisibilityExpressions.last;

      // Push well past the cap: entries must be evicted AND disposed, so the
      // cache stops growing and the dropped expressions are torn down.
      for (var i = cap; i < cap + 64; i++) {
        context.isNodeVisible(_hiddenNode('o$i'));
      }
      expect(
        context.cachedVisibilityExpressions.length,
        lessThanOrEqualTo(cap),
        reason: 'the cache must not grow past maxVisibilityEntries',
      );

      // The least-recently-used oldest was evicted and disposed (reading a
      // disposed expression throws StateError); the most-recent newest lives.
      expect(() => oldest.value.value, throwsStateError);
      expect(() => newest.value.value, returnsNormally);

      context.dispose();
    });

    test('eviction is least-recently-used, not first-inserted', () {
      final context = _context();
      const cap = 256;

      final nodes = <UiNode>[for (var i = 0; i < cap; i++) _hiddenNode('n$i')];
      for (final node in nodes) {
        expect(context.isNodeVisible(node), isFalse);
      }
      // Captured before any re-access, so index 0 is the oldest (n0) and
      // index 1 the second-oldest (n1) in insertion order.
      final expressions = List.of(context.cachedVisibilityExpressions);
      expect(expressions.length, cap);

      // Re-touch the oldest entry: a correct LRU promotes it to most-recent,
      // so the NEXT eviction must drop the genuinely least-recently-used n1,
      // not the first-inserted n0.
      expect(context.isNodeVisible(nodes[0]), isFalse);
      expect(context.cachedVisibilityExpressions.length, cap);

      context.isNodeVisible(_hiddenNode('overflow'));

      expect(
        context.cachedVisibilityExpressions.length,
        lessThanOrEqualTo(cap),
      );
      // n0 was promoted and must still be cached (not disposed)...
      expect(() => expressions[0].value.value, returnsNormally);
      // ...while n1, now the LRU, was evicted and disposed.
      expect(() => expressions[1].value.value, throwsStateError);

      context.dispose();
    });
  });
}
