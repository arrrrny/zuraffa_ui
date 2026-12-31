part of 'ui_expression_evaluator.dart';

/// Compiles expression sources into reactive [UiExpression] values.
final class UiExpressionEvaluator {
  /// An evaluator that scopes its computeds to [owner] and resolves
  /// references with [resolve].
  const UiExpressionEvaluator({
    required this.owner,
    required this.resolve,
    this.limits = const UiExpressionLimits(),
  });

  /// The owner of the emitted `ZfaComputed` nodes.
  final Object owner;

  /// Resolves `store:`, `ui:`, `domain:` and `local:` references.
  final UiExpressionResolver resolve;

  /// The safety caps applied to every compiled expression.
  final UiExpressionLimits limits;

  /// Compiles [source].
  ///
  /// Never throws for bad input: a syntax error or an exceeded limit yields
  /// an expression whose [UiExpression.value] is constantly `false` and whose
  /// [UiExpression.diagnostic] explains the fault.
  UiExpression compile(String source) {
    if (source.length > limits.maxSourceLength) {
      return _invalid(
        source,
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'source exceeds ${limits.maxSourceLength} code units',
          offset: limits.maxSourceLength,
        ),
      );
    }
    try {
      final tokens = _tokenize(source, limits);
      final root = _Parser(tokens, limits).parse();
      return UiExpression._(
        source: source,
        owner: owner,
        root: root,
        resolve: resolve,
        limits: limits,
        parseDiagnostic: null,
      );
    } on _ParseError catch (error) {
      return _invalid(source, error.diagnostic);
    }
  }

  UiExpression _invalid(String source, UiExpressionDiagnostic diagnostic) {
    return UiExpression._(
      source: source,
      owner: owner,
      root: _Literal(false, diagnostic.offset),
      resolve: resolve,
      limits: limits,
      parseDiagnostic: diagnostic,
    );
  }
}

// ---------------------------------------------------------------------------
// Diagnostics helpers
// ---------------------------------------------------------------------------

final class _EvaluationError implements Exception {
  const _EvaluationError(this.diagnostic);

  final UiExpressionDiagnostic diagnostic;
}

final class _ParseError implements Exception {
  const _ParseError(this.diagnostic);

  final UiExpressionDiagnostic diagnostic;
}

String _describe(Object? value) {
  if (value == null) return 'null';
  if (value is bool) return 'bool';
  if (value is num) return 'number';
  if (value is String) return 'String';
  if (value is List) return 'List';
  if (value is Map) return 'Map';
  if (value is Set) return 'Set';
  return 'an unsupported value';
}

/// Structural equality for the values the evaluator resolves.
///
/// Iterative: an explicit frame stack replaces the recursion, so cyclic and
/// deeply nested `ui:`/`domain:`/`local:` values cannot overflow the Dart
/// stack. A pair that is already on the comparison path is a cycle (checked by
/// object identity, so acyclic shared substructures are not mistaken for
/// cycles) and fails closed to `false` with a `limitExceeded` diagnostic. The
/// depth and step budgets come from [UiExpressionLimits] and are enforced the
/// same way: exceeding them throws `_EvaluationError`, which `_compute` turns
/// into a `false` value with a diagnostic.
bool _equals(Object? left, Object? right, UiExpressionLimits limits) {
  if (left is num && right is num) {
    return left == right;
  }
  if (identical(left, right)) {
    // Containers compare by identity; for the value types the evaluator
    // resolves (String, bool, null) identical implies `==` as well. Numbers
    // are handled above so `NaN == NaN` still fails closed.
    return true;
  }
  final leftIsContainer = left is List || left is Map;
  final rightIsContainer = right is List || right is Map;
  if (!leftIsContainer) {
    return !rightIsContainer && left == right;
  }
  if (!rightIsContainer) {
    return false;
  }
  return _equalsIterative(left, right, limits);
}

/// One structural-comparison frame: the two containers being compared and the
/// values paired by their traversal order (maps pair each left key with the
/// same key in the right map, so key order does not matter).
class _EqFrame {
  _EqFrame(this.left, this.right, this.leftValues, this.rightValues);

  /// The containers this frame compares; the identity cycle key.
  final Object? left;
  final Object? right;

  /// The paired values, in traversal order.
  final List<Object?> leftValues;
  final List<Object?> rightValues;

  /// Next paired value to compare.
  int cursor = 0;
}

/// Opens the frame for [left] and [right], or returns `null` when the pair is
/// not structurally comparable (length mismatch or a key missing on the right).
_EqFrame? _openFrame(Object? left, Object? right) {
  if (left is Map && right is Map) {
    final leftKeys = left.keys.toList();
    if (leftKeys.length != right.length) return null;
    final leftValues = <Object?>[];
    final rightValues = <Object?>[];
    for (final key in leftKeys) {
      if (!right.containsKey(key)) return null;
      leftValues.add(left[key]);
      rightValues.add(right[key]);
    }
    return _EqFrame(left, right, leftValues, rightValues);
  }
  if (left is List && right is List) {
    if (left.length != right.length) return null;
    return _EqFrame(
      left,
      right,
      List<Object?>.from(left),
      List<Object?>.from(right),
    );
  }
  return null;
}

/// The iterative walk behind [_equals]; throws `_EvaluationError` on a cycle
/// or when the depth/step budget is exceeded.
bool _equalsIterative(Object? left, Object? right, UiExpressionLimits limits) {
  final root = _openFrame(left, right);
  if (root == null) return false;
  final stack = <_EqFrame>[root];
  var steps = 0;
  while (stack.isNotEmpty) {
    steps++;
    if (steps > limits.maxEvaluations) {
      throw const _EvaluationError(
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'structural comparison exceeded the step budget',
          offset: 0,
        ),
      );
    }
    if (stack.length > limits.maxDepth) {
      throw const _EvaluationError(
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'structural comparison exceeded the depth budget',
          offset: 0,
        ),
      );
    }
    final frame = stack.last;
    if (frame.cursor >= frame.leftValues.length) {
      stack.removeLast();
      continue;
    }
    final childLeft = frame.leftValues[frame.cursor];
    final childRight = frame.rightValues[frame.cursor];
    frame.cursor++;
    final childIsContainer =
        (childLeft is List || childLeft is Map) &&
        (childRight is List || childRight is Map);
    if (!childIsContainer) {
      // Leaf pair (or mixed): a leaf equality, never a frame. A leaf cannot
      // participate in a cycle.
      if (!_leafEqual(childLeft, childRight)) return false;
      continue;
    }
    if (stack.any(
      (other) =>
          identical(other.left, childLeft) &&
          identical(other.right, childRight),
    )) {
      throw const _EvaluationError(
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'cyclic ui:/domain:/local: value',
          offset: 0,
        ),
      );
    }
    final child = _openFrame(childLeft, childRight);
    if (child == null) return false;
    stack.add(child);
  }
  return true;
}

/// Equality for a pair that holds at least one non-container: numbers by
/// value, everything else by identity-or-`==` (List/Map never reach here as
/// leaves). Mirrors the leaf branch of the original recursive `_equals`.
bool _leafEqual(Object? left, Object? right) {
  if (left is num && right is num) {
    return left == right;
  }
  if (identical(left, right)) {
    return true;
  }
  final leftIsContainer = left is List || left is Map;
  final rightIsContainer = right is List || right is Map;
  if (leftIsContainer || rightIsContainer) {
    return false;
  }
  return left == right;
}

// ---------------------------------------------------------------------------
// Tokens
// ---------------------------------------------------------------------------
