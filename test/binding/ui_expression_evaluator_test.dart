// ZUI-006: the sandboxed `visibleWhen` / `enabledWhen` expression evaluator.
//
// Every assertion runs on the plain-Dart evaluator and the zuraffa_core signal
// graph: no mirrors, no dynamic property maps, no eval.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_ui/src/binding/ui_expression_evaluator.dart';

void main() {
  late Object owner;

  setUp(() {
    owner = Object();
  });

  UiExpression compile(
    String source, {
    UiExpressionResolver? resolve,
    UiExpressionLimits limits = const UiExpressionLimits(),
  }) {
    return UiExpressionEvaluator(
      owner: owner,
      resolve: resolve ?? (_) => null,
      limits: limits,
    ).compile(source);
  }

  UiExpressionResolver fromMap(
    Map<String, Object?> values, {
    List<String>? calls,
  }) {
    return (reference) {
      calls?.add(reference);
      return values[reference];
    };
  }

  bool valueOf(UiExpression expression) => expression.value.value;

  UiExpressionDiagnostic? diagnosticOf(UiExpression expression) {
    expression.value.value;
    return expression.diagnostic;
  }

  Matcher diagnosticOfFault(UiExpressionFault fault) {
    return isA<UiExpressionDiagnostic>().having((d) => d.fault, 'fault', fault);
  }

  group('literals and operators', () {
    test('boolean literals and negation', () {
      expect(valueOf(compile('true')), isTrue);
      expect(valueOf(compile('false')), isFalse);
      expect(valueOf(compile('!false')), isTrue);
      expect(valueOf(compile('!!true')), isTrue);
    });

    test('null checks', () {
      expect(valueOf(compile('null == null')), isTrue);
      expect(valueOf(compile('null != null')), isFalse);
      final resolve = fromMap({'ui:/name': null, 'ui:/other': 'x'});
      expect(valueOf(compile('ui:/name == null', resolve: resolve)), isTrue);
      expect(valueOf(compile('ui:/other != null', resolve: resolve)), isTrue);
    });

    test('numeric and string comparisons', () {
      expect(valueOf(compile('1 < 2')), isTrue);
      expect(valueOf(compile('2 <= 2')), isTrue);
      expect(valueOf(compile('3 > 2')), isTrue);
      expect(valueOf(compile('3 >= 4')), isFalse);
      expect(valueOf(compile('1 == 1.0')), isTrue);
      expect(valueOf(compile('"a" < "b"')), isTrue);
      expect(valueOf(compile('"a" != "b"')), isTrue);
    });

    test('lists and maps compare structurally', () {
      final resolve = fromMap({
        'ui:/ids': <Object?>[1, 2],
        'ui:/idsCopy': <Object?>[1, 2],
        'ui:/map': <String, Object?>{'a': 1},
        'ui:/mapCopy': <String, Object?>{'a': 1},
      });
      expect(
        valueOf(compile('ui:/ids == ui:/idsCopy', resolve: resolve)),
        isTrue,
      );
      expect(valueOf(compile('ui:/ids != ui:/map', resolve: resolve)), isTrue);
      expect(
        valueOf(compile('ui:/map == ui:/mapCopy', resolve: resolve)),
        isTrue,
      );
    });

    test('precedence: ! over && over || and == over &&', () {
      expect(valueOf(compile('true || false && false')), isTrue);
      expect(valueOf(compile('false && true || true')), isTrue);
      expect(valueOf(compile('false && (true || true)')), isFalse);
      expect(valueOf(compile('!true == false')), isTrue);
      expect(valueOf(compile('1 < 2 == true')), isTrue);
    });

    test('parentheses group', () {
      expect(valueOf(compile('(true || false) && false')), isFalse);
      expect(valueOf(compile('((true))')), isTrue);
    });
  });

  group('references and accessors', () {
    test('store, ui and domain references resolve through the resolver', () {
      final resolve = fromMap({
        'store:Product/{id}/inStock': true,
        'ui:/selectedIds': <Object?>['a'],
        'domain:/cart/total': 3,
      });
      expect(
        valueOf(
          compile(
            'store:Product/{id}/inStock == true && '
            'ui:/selectedIds.length > 0 && domain:/cart/total >= 3',
            resolve: resolve,
          ),
        ),
        isTrue,
      );
    });

    test('.length and .isEmpty over strings, lists and maps', () {
      final resolve = fromMap({
        'ui:/name': 'abc',
        'ui:/ids': <Object?>[1],
        'ui:/empty': <Object?>[],
        'ui:/map': <String, Object?>{},
      });
      expect(
        valueOf(compile('ui:/name.length == 3', resolve: resolve)),
        isTrue,
      );
      expect(valueOf(compile('ui:/ids.length > 0', resolve: resolve)), isTrue);
      expect(valueOf(compile('ui:/empty.isEmpty', resolve: resolve)), isTrue);
      expect(valueOf(compile('ui:/map.isEmpty', resolve: resolve)), isTrue);
      expect(valueOf(compile('ui:/name.isEmpty', resolve: resolve)), isFalse);
    });
  });

  group('reactivity', () {
    test('visibleWhen toggles when the underlying signals change', () {
      final inStock = ZfaSignal<bool>(owner, true);
      final selected = ZfaSignal<List<String>>(owner, <String>[]);
      final expression = compile(
        'store:Product/{id}/inStock == true && ui:/selectedIds.length > 0',
        resolve: (reference) {
          switch (reference) {
            case 'store:Product/{id}/inStock':
              return inStock.value;
            case 'ui:/selectedIds':
              return selected.value;
          }
          return null;
        },
      );

      expect(valueOf(expression), isFalse);

      selected.value = <String>['a'];
      expect(valueOf(expression), isTrue);

      inStock.value = false;
      expect(valueOf(expression), isFalse);

      inStock.value = true;
      expect(valueOf(expression), isTrue);
    });

    test('enabledWhen toggles with a single boolean signal', () {
      final enabled = ZfaSignal<bool>(owner, false);
      final expression = compile(
        'ui:/enabled',
        resolve: (_) => enabled.value,
      );
      expect(valueOf(expression), isFalse);
      enabled.value = true;
      expect(valueOf(expression), isTrue);
    });

    test('a short-circuit recompute re-subscribes to the branch it reads', () {
      final left = ZfaSignal<bool>(owner, false);
      final right = ZfaSignal<bool>(owner, false);
      final calls = <String>[];
      final expression = compile(
        'ui:/left || ui:/right',
        resolve: (reference) {
          calls.add(reference);
          return reference == 'ui:/left' ? left.value : right.value;
        },
      );

      expect(valueOf(expression), isFalse);
      expect(calls, <String>['ui:/left', 'ui:/right']);

      // left decides true: right is no longer read or subscribed.
      left.value = true;
      calls.clear();
      expect(valueOf(expression), isTrue);
      expect(calls, <String>['ui:/left']);

      // right changing must not dirty the computed any more.
      right.value = true;
      calls.clear();
      expect(valueOf(expression), isTrue);
      expect(calls, isEmpty);
    });

    test('the computed caches until a dependency changes', () {
      final calls = <String>[];
      final expression = compile(
        'ui:/a == 1 && ui:/b == 2',
        resolve: fromMap({'ui:/a': 1, 'ui:/b': 2}, calls: calls),
      );

      expect(valueOf(expression), isTrue);
      expect(calls, <String>['ui:/a', 'ui:/b']);
      expect(valueOf(expression), isTrue);
      expect(valueOf(expression), isTrue);
      expect(calls, <String>['ui:/a', 'ui:/b']);
    });
  });

  group('diagnostics', () {
    test('syntax errors are reported, never thrown, and fail closed', () {
      for (final source in <String>[
        'true &&',
        '(true',
        'true)',
        'foo:bar',
        "'unterminated",
        '1 ==',
        '&& true',
      ]) {
        final expression = compile(source);
        expect(valueOf(expression), isFalse, reason: source);
        expect(
          diagnosticOf(expression),
          diagnosticOfFault(UiExpressionFault.syntax),
          reason: source,
        );
      }
    });

    test('a syntax diagnostic carries a message and an offset', () {
      final expression = compile('true &&');
      final diagnostic = diagnosticOf(expression);
      expect(diagnostic, isNotNull);
      expect(diagnostic!.message, isNotEmpty);
      expect(diagnostic.offset, greaterThanOrEqualTo(0));
    });

    test('type mismatches are diagnostics and fail closed', () {
      final resolve = fromMap({'ui:/missing': null, 'ui:/name': 'abc'});
      for (final source in <String>[
        '1 && true',
        '!1',
        '1 < "a"',
        'ui:/missing.length > 0',
        'ui:/name > 1',
      ]) {
        final expression = compile(source, resolve: resolve);
        expect(valueOf(expression), isFalse, reason: source);
        expect(
          diagnosticOf(expression),
          diagnosticOfFault(UiExpressionFault.typeMismatch),
          reason: source,
        );
      }
    });

    test('a valid expression has no diagnostic', () {
      expect(diagnosticOf(compile('true && false')), isNull);
    });
  });

  group('safety limits', () {
    test('source length is capped', () {
      final expression = compile(
        'true && false',
        limits: const UiExpressionLimits(maxSourceLength: 5),
      );
      expect(valueOf(expression), isFalse);
      expect(
        diagnosticOf(expression),
        diagnosticOfFault(UiExpressionFault.limitExceeded),
      );
    });

    test('token count is capped', () {
      final expression = compile(
        'true && false',
        limits: const UiExpressionLimits(maxTokens: 2),
      );
      expect(
        diagnosticOf(expression),
        diagnosticOfFault(UiExpressionFault.limitExceeded),
      );
    });

    test('AST depth is capped', () {
      final expression = compile(
        '((((true))))',
        limits: const UiExpressionLimits(maxDepth: 3),
      );
      expect(valueOf(expression), isFalse);
      expect(
        diagnosticOf(expression),
        diagnosticOfFault(UiExpressionFault.limitExceeded),
      );
    });

    test('evaluation work is capped', () {
      final expression = compile(
        'true && true && true && true',
        limits: const UiExpressionLimits(maxEvaluations: 3),
      );
      expect(valueOf(expression), isFalse);
      expect(
        diagnosticOf(expression),
        diagnosticOfFault(UiExpressionFault.limitExceeded),
      );
    });
  });

  test('the evaluator uses no mirrors and no dynamic property maps', () {
    final source = File(
      'lib/src/binding/ui_expression_evaluator.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('dart:mirrors')));
    expect(source, isNot(matches(RegExp(r'\bdynamic\b'))));
    expect(source, isNot(contains('Function.apply')));
  });
}
