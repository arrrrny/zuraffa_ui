import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

/// Regression tests for #503: `jsonValueEquals`/`jsonValueHash` must not blow
/// up exponentially on diamond DAGs / cyclic containers. The budget parameter
/// (`maxVisitedValues`) is part of the fix, so on the unfixed tree these fail
/// to compile until the parameter lands.
void main() {
  group('wire_result', () {
    /// Two distinct self-referential containers, each pointing back at itself
    /// under two keys (the issue's cyclic-container mechanism).
    (Map<String, Object?> root, Map<String, Object?> other) twoCycles() {
      final a = <String, Object?>{};
      a['a'] = a;
      a['b'] = a;
      final b = <String, Object?>{};
      b['a'] = b;
      b['b'] = b;
      return (a, b);
    }

    /// A diamond DAG: each new level references the previous level twice, so
    /// the walk doubles its paths per level (2^depth) before any depth bound.
    Map<String, Object?> diamond(int depth) {
      var node = <String, Object?>{'leaf': depth};
      for (var level = 0; level < depth; level++) {
        node = {'l': node, 'r': node};
      }
      return node;
    }

    test(
      'jsonValueEquals: cyclic containers compare by identical, not traversal',
      () {
        final (root, other) = twoCycles();
        // A generous budget: the answer must come from cycle tracking, not the
        // budget. Distinct cycles are not equal (identical == false).
        expect(jsonValueEquals(root, other, maxVisitedValues: 100000), isFalse);
        // The same object compared to itself is equal (identity fast path).
        expect(jsonValueEquals(root, root, maxVisitedValues: 100000), isTrue);
      },
    );

    test(
      'jsonValueEquals: diamond DAG over the budget answers false, bounded',
      () {
        final a = diamond(30);
        final b = diamond(30); // equal structure, distinct objects
        expect(jsonValueEquals(a, b, maxVisitedValues: 1000), isFalse);
      },
    );

    test('jsonValueEquals: small DAG under a generous budget still equals', () {
      final a = diamond(10);
      final b = diamond(10);
      expect(jsonValueEquals(a, b, maxVisitedValues: 100000), isTrue);
    });

    test(
      'jsonValueHash: diamond DAG over the budget is bounded, not exponential',
      () {
        final a = diamond(30);
        expect(jsonValueHash(a, maxVisitedValues: 1000), 0);
      },
    );
  });
}
