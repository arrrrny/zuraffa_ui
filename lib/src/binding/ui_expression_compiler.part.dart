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

bool _equals(Object? left, Object? right) {
  if (left is num && right is num) {
    return left == right;
  }
  if (left is List && right is List) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (!_equals(left[index], right[index])) return false;
    }
    return true;
  }
  if (left is Map && right is Map) {
    if (left.length != right.length) return false;
    for (final key in left.keys) {
      if (!right.containsKey(key)) return false;
      if (!_equals(left[key], right[key])) return false;
    }
    return true;
  }
  return left == right;
}

// ---------------------------------------------------------------------------
// Tokens
// ---------------------------------------------------------------------------
