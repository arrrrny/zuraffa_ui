import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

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

/// A diamond DAG: each new level references the previous level twice, so the
/// walk doubles its paths per level (2^depth) before any depth bound.
Map<String, Object?> diamond(int depth) {
  var node = <String, Object?>{'leaf': depth};
  for (var level = 0; level < depth; level++) {
    node = {'l': node, 'r': node};
  }
  return node;
}

/// Verbatim pre-fix jsonValueHash (depth-bound only, no budget/cycle), used to
/// prove the fix leaves acyclic in-budget hashes identical. Compared in-process
/// because the hash is not stable across separate process runs.
class _RefFrame {
  const _RefFrame.value(this.value, this.depth)
    : kind = _RefKind.value,
      count = 0,
      keys = const [];
  const _RefFrame.list(this.count)
    : kind = _RefKind.list,
      value = null,
      depth = 0,
      keys = const [];
  const _RefFrame.map(this.keys)
    : kind = _RefKind.map,
      value = null,
      count = 0,
      depth = 0;
  final Object? value;
  final int depth;
  final _RefKind kind;
  final int count;
  final List<Object?> keys;
}

enum _RefKind { value, list, map }

int _referenceHash(Object? value, {int maxDepth = 64}) {
  final results = <int>[];
  final stack = <_RefFrame>[_RefFrame.value(value, 0)];
  while (stack.isNotEmpty) {
    final frame = stack.removeLast();
    switch (frame.kind) {
      case _RefKind.value:
        final current = frame.value;
        if (current is List) {
          if (frame.depth > maxDepth) {
            results.add(0);
            continue;
          }
          stack.add(_RefFrame.list(current.length));
          for (var i = current.length - 1; i >= 0; i--) {
            stack.add(_RefFrame.value(current[i], frame.depth + 1));
          }
          continue;
        }
        if (current is Map) {
          if (frame.depth > maxDepth) {
            results.add(0);
            continue;
          }
          final keys = current.keys.toList(growable: false);
          stack.add(_RefFrame.map(keys));
          for (var i = keys.length - 1; i >= 0; i--) {
            stack.add(_RefFrame.value(current[keys[i]], frame.depth + 1));
          }
          continue;
        }
        results.add(current.hashCode);
      case _RefKind.list:
        final start = results.length - frame.count;
        final items = results.sublist(start);
        results.length = start;
        results.add(Object.hashAll(items));
      case _RefKind.map:
        final start = results.length - frame.keys.length;
        var hash = 0;
        for (var i = 0; i < frame.keys.length; i++) {
          hash ^= Object.hash(frame.keys[i], results[start + i]);
        }
        results.length = start;
        results.add(hash);
    }
  }
  return results.single;
}

void main() {
  group('wire_result', () {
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

  group('hash stability', () {
    test(
      'acyclic in-budget hashes match the original algorithm (in-process)',
      () {
        final inputs = <Object?>[
          {'a': 1, 'b': 2},
          {'b': 2, 'a': 1},
          [1, 2, 3],
          [
            [1],
            [2, 3],
          ],
          {
            'x': {
              'y': [
                1,
                2,
                {'z': null},
              ],
            },
          },
          <String, Object?>{},
          <Object?>[],
          null,
          true,
          3.14,
          List.generate(500, (i) => i),
          diamond(8), // acyclic with sharing (DAG), under the budget
        ];
        for (final i in inputs) {
          expect(
            jsonValueHash(i),
            _referenceHash(i),
            reason: 'hash drift for $i',
          );
        }
      },
    );

    test('map order aside: equal maps hash equal', () {
      expect(jsonValueHash({'a': 1, 'b': 2}), jsonValueHash({'b': 2, 'a': 1}));
    });

    test('cyclic hash is bounded and stable (no blowup)', () {
      final (root, other) = twoCycles();
      // Completes quickly and is deterministic within a process; the unfixed
      // walk hangs here.
      expect(jsonValueHash(root), jsonValueHash(root));
      expect(jsonValueHash(root), isA<int>());
    });
  });

  group('default budget', () {
    test('jsonValueEquals: default budget handles a normal DAG', () {
      // 2^9 container pairs, well under the default 50000 budget.
      expect(jsonValueEquals(diamond(8), diamond(8)), isTrue);
    });
  });
}
