/// Sandboxed boolean expressions for `UiNode.visibleWhen` and
/// `InteractiveUiNode.enabledWhen` (ZUI-006).
///
/// The language is closed: literals (`true`, `false`, `null`, numbers,
/// quoted strings), references (`store:`, `ui:`, `domain:` and `local:`), the
/// accessors `.length` and `.isEmpty`, comparisons (`==`, `!=`, `<`, `<=`,
/// `>`, `>=`), boolean logic (`&&`, `||`, `!`) and parentheses. There is no
/// function call, no arithmetic, no assignment and no way to reach an
/// arbitrary getter, method, constructor or import.
///
/// [UiExpression.value] is a `ZfaComputed<bool>`: the resolver runs inside the
/// computed, so a resolver that reads a `ZfaSignal` subscribes the expression
/// to it and the boolean recomputes when that signal changes.
///
/// Every coercion rule is explicit:
///
///  * `&&`, `||` and `!` accept only `bool`; they short-circuit, so the
///    right-hand side is neither evaluated nor subscribed when the left-hand
///    side decides the result.
///  * `==` and `!=` are total and null-safe; numbers compare by value,
///    lists and maps compare structurally.
///  * `<`, `<=`, `>` and `>=` accept two numbers or two strings.
///  * `.length` accepts a string, list, map or set; `.isEmpty` the same.
///  * Anything else is a `typeMismatch` diagnostic, and the value fails
///    closed to `false` (hidden / disabled).
library;

import 'package:zuraffa_ast/zuraffa_ast.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

part 'ui_expression_compiler.part.dart';
part 'ui_expression_tokens.part.dart';
part 'ui_expression_parser.part.dart';

/// Resolves an expression reference such as `store:Product/{id}/inStock`,
/// `ui:/selectedIds`, `domain:/cart/total` or `local:/criteria` to its
/// current value.
///
/// The resolver is called during evaluation of `UiExpression.value`. A
/// resolver that reads a `ZfaSignal` (or another reactive source) subscribes
/// the expression to it, so the computed boolean follows the source. Return
/// `null` for a reference that has no value yet.
typedef UiExpressionResolver = Object? Function(String reference);

/// The class of an [UiExpressionDiagnostic].
enum UiExpressionFault {
  /// The source is not a well-formed expression.
  syntax,

  /// The source or the work of evaluating it exceeded a safety limit.
  limitExceeded,

  /// An operator or accessor received a value it cannot accept.
  typeMismatch,
}

/// A non-throwing explanation of why an expression could not produce a bool.
final class UiExpressionDiagnostic {
  /// A diagnostic of [fault] at [offset] in the source.
  const UiExpressionDiagnostic({
    required this.fault,
    required this.message,
    required this.offset,
  });

  /// The class of the fault.
  final UiExpressionFault fault;

  /// A human-readable explanation.
  final String message;

  /// The source offset the fault points at.
  final int offset;

  @override
  String toString() =>
      'UiExpressionDiagnostic(${fault.name}@$offset: '
      '$message)';
}

/// The safety caps applied to an expression.
///
/// Hostile input is bounded at parse time ([maxSourceLength], [maxTokens],
/// [maxDepth]) and at evaluation time ([maxEvaluations]), so a hostile
/// expression cannot stall rendering.
final class UiExpressionLimits {
  /// Caps with the defaults the evaluator uses.
  const UiExpressionLimits({
    this.maxSourceLength = 2048,
    this.maxTokens = 512,
    this.maxDepth = 32,
    this.maxEvaluations = 2048,
  });

  /// The longest accepted source, in code units.
  final int maxSourceLength;

  /// The most tokens a source may produce.
  final int maxTokens;

  /// The deepest accepted nesting of parentheses or `!`.
  final int maxDepth;

  /// The most AST nodes one evaluation may visit.
  final int maxEvaluations;
}

/// One read of an expression: the boolean and the diagnostic of that read.
final class UiExpressionEvaluation {
  /// A read result.
  const UiExpressionEvaluation({required this.value, this.diagnostic});

  /// The boolean, failing closed to `false` on a diagnostic.
  final bool value;

  /// Why this read faulted, or `null` when it produced a clean bool.
  final UiExpressionDiagnostic? diagnostic;
}

/// A compiled expression: a reactive boolean plus its parse diagnostic.
final class UiExpression {
  UiExpression._({
    required this.source,
    required Object owner,
    required _Expression root,
    required UiExpressionResolver resolve,
    required UiExpressionLimits limits,
    required UiExpressionDiagnostic? parseDiagnostic,
  }) : _root = root,
       _resolve = resolve,
       _limits = limits,
       _parseDiagnostic = parseDiagnostic {
    value = ZfaComputed<bool>(owner, _compute);
  }

  /// The source this expression was compiled from.
  final String source;

  /// The reactive boolean, `false` while the expression is invalid.
  late final ZfaComputed<bool> value;

  final _Expression _root;
  final UiExpressionResolver _resolve;
  final UiExpressionLimits _limits;
  final UiExpressionDiagnostic? _parseDiagnostic;

  UiExpressionDiagnostic? _latestDiagnostic;
  int _work = 0;

  /// Whether the source parsed within the limits.
  bool get isValid => _parseDiagnostic == null;

  /// The parse diagnostic, or the diagnostic of the latest evaluation.
  ///
  /// A snapshot, not a reactive value: read [value] (or call [evaluate]) to
  /// refresh it.
  UiExpressionDiagnostic? get diagnostic =>
      _latestDiagnostic ?? _parseDiagnostic;

  /// Releases the reactive boolean this expression owns.
  ///
  /// Idempotent ([ZfaComputed.dispose] is): a caller that already disposed
  /// [value] itself is not double-disposed. After this call [value] throws a
  /// [StateError] on read, so only call it once every reader is gone.
  void dispose() => value.dispose();

  /// Reads [value] and returns it together with the diagnostic of that read.
  UiExpressionEvaluation evaluate() {
    final current = value.value;
    return UiExpressionEvaluation(
      value: current,
      diagnostic: _latestDiagnostic,
    );
  }

  bool _compute() {
    _latestDiagnostic = _parseDiagnostic;
    if (_parseDiagnostic != null) {
      return false;
    }
    _work = 0;
    try {
      final result = _evaluate(_root);
      if (result is bool) {
        return result;
      }
      _latestDiagnostic = UiExpressionDiagnostic(
        fault: UiExpressionFault.typeMismatch,
        message: 'expression must produce a bool, not ${_describe(result)}',
        offset: _root.offset,
      );
      return false;
    } on _EvaluationError catch (error) {
      _latestDiagnostic = error.diagnostic;
      return false;
    }
  }

  Object? _evaluate(_Expression expression) {
    _work++;
    if (_work > _limits.maxEvaluations) {
      throw _EvaluationError(
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'evaluation exceeded ${_limits.maxEvaluations} steps',
          offset: expression.offset,
        ),
      );
    }
    return switch (expression) {
      _Literal(:final value) => value,
      _Reference(:final uri, :final accessors, :final offset) =>
        _resolveReference(uri, accessors, offset),
      _Negation(:final operand, :final offset) => _negate(operand, offset),
      _Binary(
        :final operator,
        :final left,
        :final right,
        :final offset,
      ) =>
        _binary(operator, left, right, offset),
    };
  }

  Object? _resolveReference(
    String uri,
    List<_Accessor> accessors,
    int offset,
  ) {
    var current = _resolve(uri);
    for (final accessor in accessors) {
      current = switch (accessor) {
        _Accessor.length => _length(current, offset),
        _Accessor.isEmpty => _isEmpty(current, offset),
      };
    }
    return current;
  }

  Object? _negate(_Expression operand, int offset) {
    final value = _evaluate(operand);
    if (value is bool) {
      return !value;
    }
    throw _typeMismatch('! expects a bool, got ${_describe(value)}', offset);
  }

  Object? _binary(
    _Operator operator,
    _Expression left,
    _Expression right,
    int offset,
  ) {
    switch (operator) {
      case _Operator.or:
        final leftValue = _evaluate(left);
        if (leftValue is! bool) {
          throw _typeMismatch(
            '|| expects a bool, got ${_describe(leftValue)}',
            offset,
          );
        }
        if (leftValue) {
          return true;
        }
        final rightValue = _evaluate(right);
        if (rightValue is! bool) {
          throw _typeMismatch(
            '|| expects a bool, got ${_describe(rightValue)}',
            offset,
          );
        }
        return rightValue;
      case _Operator.and:
        final leftValue = _evaluate(left);
        if (leftValue is! bool) {
          throw _typeMismatch(
            '&& expects a bool, got ${_describe(leftValue)}',
            offset,
          );
        }
        if (!leftValue) {
          return false;
        }
        final rightValue = _evaluate(right);
        if (rightValue is! bool) {
          throw _typeMismatch(
            '&& expects a bool, got ${_describe(rightValue)}',
            offset,
          );
        }
        return rightValue;
      case _Operator.equal:
        return _equals(_evaluate(left), _evaluate(right), _limits);
      case _Operator.notEqual:
        return !_equals(_evaluate(left), _evaluate(right), _limits);
      case _Operator.less:
        return _ordered(
          _evaluate(left),
          _evaluate(right),
          (comparison) => comparison < 0,
          '<',
          offset,
        );
      case _Operator.lessOrEqual:
        return _ordered(
          _evaluate(left),
          _evaluate(right),
          (comparison) => comparison <= 0,
          '<=',
          offset,
        );
      case _Operator.greater:
        return _ordered(
          _evaluate(left),
          _evaluate(right),
          (comparison) => comparison > 0,
          '>',
          offset,
        );
      case _Operator.greaterOrEqual:
        return _ordered(
          _evaluate(left),
          _evaluate(right),
          (comparison) => comparison >= 0,
          '>=',
          offset,
        );
    }
  }

  bool _ordered(
    Object? left,
    Object? right,
    bool Function(int comparison) accept,
    String symbol,
    int offset,
  ) {
    if (left is num && right is num) {
      return accept(left.compareTo(right));
    }
    if (left is String && right is String) {
      return accept(left.compareTo(right));
    }
    throw _typeMismatch(
      '$symbol expects two numbers or two strings, got '
      '${_describe(left)} and ${_describe(right)}',
      offset,
    );
  }

  int _length(Object? value, int offset) {
    if (value is String) return value.length;
    if (value is List) return value.length;
    if (value is Map) return value.length;
    if (value is Set) return value.length;
    throw _typeMismatch(
      '.length expects a String, List, Map or Set, got ${_describe(value)}',
      offset,
    );
  }

  bool _isEmpty(Object? value, int offset) {
    if (value is String) return value.isEmpty;
    if (value is List) return value.isEmpty;
    if (value is Map) return value.isEmpty;
    if (value is Set) return value.isEmpty;
    throw _typeMismatch(
      '.isEmpty expects a String, List, Map or Set, got ${_describe(value)}',
      offset,
    );
  }

  _EvaluationError _typeMismatch(String message, int offset) {
    return _EvaluationError(
      UiExpressionDiagnostic(
        fault: UiExpressionFault.typeMismatch,
        message: message,
        offset: offset,
      ),
    );
  }
}
