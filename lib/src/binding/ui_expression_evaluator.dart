/// Sandboxed boolean expressions for `UiNode.visibleWhen` and
/// `InteractiveUiNode.enabledWhen` (ZUI-006).
///
/// The language is closed: literals (`true`, `false`, `null`, numbers,
/// quoted strings), references (`store:`, `ui:` and `domain:`), the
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

import 'package:zuraffa_core/zuraffa_core.dart';

/// Resolves an expression reference such as `store:Product/{id}/inStock`,
/// `ui:/selectedIds` or `domain:/cart/total` to its current value.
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
        return _equals(_evaluate(left), _evaluate(right));
      case _Operator.notEqual:
        return !_equals(_evaluate(left), _evaluate(right));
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

  /// Resolves `store:`, `ui:` and `domain:` references.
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

enum _TokenKind {
  reference,
  number,
  string,
  trueLiteral,
  falseLiteral,
  nullLiteral,
  leftParen,
  rightParen,
  not,
  equal,
  notEqual,
  less,
  lessOrEqual,
  greater,
  greaterOrEqual,
  and,
  or,
  end,
}

final class _Token {
  const _Token(this.kind, this.offset)
    : uri = '',
      accessors = const <_Accessor>[],
      literal = null;

  const _Token.literal(this.kind, this.offset, this.literal)
    : uri = '',
      accessors = const <_Accessor>[];

  const _Token.reference(this.offset, this.uri, this.accessors)
    : kind = _TokenKind.reference,
      literal = null;

  final _TokenKind kind;
  final int offset;
  final String uri;
  final List<_Accessor> accessors;
  final Object? literal;
}

enum _Accessor { length, isEmpty }

const Set<String> _schemes = <String>{'store', 'ui', 'domain'};

bool _isWhitespace(int char) =>
    char == 0x20 || char == 0x09 || char == 0x0A || char == 0x0D;

bool _isDigit(int char) => char >= 0x30 && char <= 0x39;

bool _isIdentifierStart(int char) =>
    (char >= 0x41 && char <= 0x5A) ||
    (char >= 0x61 && char <= 0x7A) ||
    char == 0x5F;

bool _isIdentifierPart(int char) => _isIdentifierStart(char) || _isDigit(char);

bool _isReferenceDelimiter(int char) {
  return _isWhitespace(char) ||
      char == 0x28 || // (
      char == 0x29 || // )
      char == 0x21 || // !
      char == 0x3D || // =
      char == 0x3C || // <
      char == 0x3E || // >
      char == 0x26 || // &
      char == 0x7C; // |
}

List<_Token> _tokenize(String source, UiExpressionLimits limits) {
  final tokens = <_Token>[];

  void add(_Token token) {
    if (tokens.length >= limits.maxTokens) {
      throw _ParseError(
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'expression exceeds ${limits.maxTokens} tokens',
          offset: token.offset,
        ),
      );
    }
    tokens.add(token);
  }

  _ParseError syntax(String message, int offset) {
    return _ParseError(
      UiExpressionDiagnostic(
        fault: UiExpressionFault.syntax,
        message: message,
        offset: offset,
      ),
    );
  }

  var index = 0;
  while (index < source.length) {
    final offset = index;
    final char = source.codeUnitAt(index);
    if (_isWhitespace(char)) {
      index++;
      continue;
    }
    if (char == 0x28) {
      index++;
      add(_Token(_TokenKind.leftParen, offset));
      continue;
    }
    if (char == 0x29) {
      index++;
      add(_Token(_TokenKind.rightParen, offset));
      continue;
    }
    if (char == 0x21) {
      index++;
      if (index < source.length && source.codeUnitAt(index) == 0x3D) {
        index++;
        add(_Token(_TokenKind.notEqual, offset));
      } else {
        add(_Token(_TokenKind.not, offset));
      }
      continue;
    }
    if (char == 0x3D) {
      index++;
      if (index >= source.length || source.codeUnitAt(index) != 0x3D) {
        throw syntax('expected "=="', offset);
      }
      index++;
      add(_Token(_TokenKind.equal, offset));
      continue;
    }
    if (char == 0x3C) {
      index++;
      if (index < source.length && source.codeUnitAt(index) == 0x3D) {
        index++;
        add(_Token(_TokenKind.lessOrEqual, offset));
      } else {
        add(_Token(_TokenKind.less, offset));
      }
      continue;
    }
    if (char == 0x3E) {
      index++;
      if (index < source.length && source.codeUnitAt(index) == 0x3D) {
        index++;
        add(_Token(_TokenKind.greaterOrEqual, offset));
      } else {
        add(_Token(_TokenKind.greater, offset));
      }
      continue;
    }
    if (char == 0x26) {
      index++;
      if (index >= source.length || source.codeUnitAt(index) != 0x26) {
        throw syntax('expected "&&"', offset);
      }
      index++;
      add(_Token(_TokenKind.and, offset));
      continue;
    }
    if (char == 0x7C) {
      index++;
      if (index >= source.length || source.codeUnitAt(index) != 0x7C) {
        throw syntax('expected "||"', offset);
      }
      index++;
      add(_Token(_TokenKind.or, offset));
      continue;
    }
    if (char == 0x22 || char == 0x27) {
      final quote = char;
      index++;
      final buffer = StringBuffer();
      var closed = false;
      while (index < source.length) {
        final current = source.codeUnitAt(index);
        index++;
        if (current == quote) {
          closed = true;
          break;
        }
        if (current == 0x5C) {
          if (index >= source.length) {
            throw syntax('unterminated escape', offset);
          }
          final escaped = source.codeUnitAt(index);
          index++;
          switch (escaped) {
            case 0x6E:
              buffer.write('\n');
            case 0x74:
              buffer.write('\t');
            case 0x72:
              buffer.write('\r');
            case 0x5C:
              buffer.write(r'\');
            case 0x22:
              buffer.write('"');
            case 0x27:
              buffer.write("'");
            default:
              throw syntax('unsupported escape', index - 2);
          }
        } else {
          buffer.writeCharCode(current);
        }
      }
      if (!closed) {
        throw syntax('unterminated string', offset);
      }
      add(_Token.literal(_TokenKind.string, offset, buffer.toString()));
      continue;
    }
    if (_isDigit(char)) {
      var cursor = index;
      while (cursor < source.length && _isDigit(source.codeUnitAt(cursor))) {
        cursor++;
      }
      var isDouble = false;
      if (cursor + 1 < source.length &&
          source.codeUnitAt(cursor) == 0x2E &&
          _isDigit(source.codeUnitAt(cursor + 1))) {
        isDouble = true;
        cursor += 2;
        while (cursor < source.length && _isDigit(source.codeUnitAt(cursor))) {
          cursor++;
        }
      }
      if (cursor < source.length &&
          (source.codeUnitAt(cursor) == 0x65 ||
              source.codeUnitAt(cursor) == 0x45)) {
        var exponent = cursor + 1;
        if (exponent < source.length &&
            (source.codeUnitAt(exponent) == 0x2B ||
                source.codeUnitAt(exponent) == 0x2D)) {
          exponent++;
        }
        if (exponent < source.length && _isDigit(source.codeUnitAt(exponent))) {
          isDouble = true;
          cursor = exponent;
          while (cursor < source.length &&
              _isDigit(source.codeUnitAt(cursor))) {
            cursor++;
          }
        }
      }
      final text = source.substring(index, cursor);
      index = cursor;
      Object number;
      try {
        number = isDouble ? double.parse(text) : int.parse(text);
      } on FormatException {
        throw syntax('number out of range', offset);
      }
      add(_Token.literal(_TokenKind.number, offset, number));
      continue;
    }
    if (_isIdentifierStart(char)) {
      var cursor = index;
      while (cursor < source.length &&
          _isIdentifierPart(source.codeUnitAt(cursor))) {
        cursor++;
      }
      final identifier = source.substring(index, cursor);
      index = cursor;
      if (index < source.length && source.codeUnitAt(index) == 0x3A) {
        if (!_schemes.contains(identifier)) {
          throw syntax('unknown reference scheme "$identifier"', offset);
        }
        index++;
        final pathStart = index;
        while (index < source.length &&
            !_isReferenceDelimiter(source.codeUnitAt(index))) {
          index++;
        }
        var path = source.substring(pathStart, index);
        if (path.isEmpty) {
          throw syntax('empty reference path', offset);
        }
        final accessors = <_Accessor>[];
        while (true) {
          if (path.endsWith('.length')) {
            accessors.insert(0, _Accessor.length);
            path = path.substring(0, path.length - '.length'.length);
          } else if (path.endsWith('.isEmpty')) {
            accessors.insert(0, _Accessor.isEmpty);
            path = path.substring(0, path.length - '.isEmpty'.length);
          } else {
            break;
          }
        }
        if (path.isEmpty) {
          throw syntax('empty reference path', offset);
        }
        add(_Token.reference(offset, '$identifier:$path', accessors));
        continue;
      }
      switch (identifier) {
        case 'true':
          add(_Token.literal(_TokenKind.trueLiteral, offset, true));
        case 'false':
          add(_Token.literal(_TokenKind.falseLiteral, offset, false));
        case 'null':
          add(_Token.literal(_TokenKind.nullLiteral, offset, null));
        default:
          throw syntax('expected a literal or a reference', offset);
      }
      continue;
    }
    throw syntax('unexpected character', offset);
  }
  tokens.add(_Token(_TokenKind.end, source.length));
  return tokens;
}

// ---------------------------------------------------------------------------
// AST
// ---------------------------------------------------------------------------

sealed class _Expression {
  const _Expression(this.offset);

  final int offset;
}

final class _Literal extends _Expression {
  const _Literal(this.value, super.offset);

  final Object? value;
}

final class _Reference extends _Expression {
  const _Reference(this.uri, this.accessors, super.offset);

  final String uri;
  final List<_Accessor> accessors;
}

final class _Negation extends _Expression {
  const _Negation(this.operand, super.offset);

  final _Expression operand;
}

enum _Operator {
  or,
  and,
  equal,
  notEqual,
  less,
  lessOrEqual,
  greater,
  greaterOrEqual,
}

final class _Binary extends _Expression {
  const _Binary(this.operator, this.left, this.right, super.offset);

  final _Operator operator;
  final _Expression left;
  final _Expression right;
}

// ---------------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------------

final class _Parser {
  _Parser(this._tokens, this._limits);

  final List<_Token> _tokens;
  final UiExpressionLimits _limits;
  var _index = 0;
  var _depth = 0;

  _Token get _current => _tokens[_index];

  _Expression parse() {
    final expression = _parseOr();
    if (_current.kind != _TokenKind.end) {
      throw _syntax('unexpected token', _current.offset);
    }
    return expression;
  }

  _Expression _parseOr() {
    var left = _parseAnd();
    while (_current.kind == _TokenKind.or) {
      final offset = _current.offset;
      _index++;
      left = _Binary(_Operator.or, left, _parseAnd(), offset);
    }
    return left;
  }

  _Expression _parseAnd() {
    var left = _parseEquality();
    while (_current.kind == _TokenKind.and) {
      final offset = _current.offset;
      _index++;
      left = _Binary(_Operator.and, left, _parseEquality(), offset);
    }
    return left;
  }

  _Expression _parseEquality() {
    var left = _parseComparison();
    while (true) {
      final kind = _current.kind;
      if (kind != _TokenKind.equal && kind != _TokenKind.notEqual) {
        return left;
      }
      final offset = _current.offset;
      _index++;
      final operator = kind == _TokenKind.equal
          ? _Operator.equal
          : _Operator.notEqual;
      left = _Binary(operator, left, _parseComparison(), offset);
    }
  }

  _Expression _parseComparison() {
    var left = _parseUnary();
    while (true) {
      final offset = _current.offset;
      final operator = switch (_current.kind) {
        _TokenKind.less => _Operator.less,
        _TokenKind.lessOrEqual => _Operator.lessOrEqual,
        _TokenKind.greater => _Operator.greater,
        _TokenKind.greaterOrEqual => _Operator.greaterOrEqual,
        _ => null,
      };
      if (operator == null) {
        return left;
      }
      _index++;
      left = _Binary(operator, left, _parseUnary(), offset);
    }
  }

  _Expression _parseUnary() {
    if (_current.kind == _TokenKind.not) {
      final offset = _current.offset;
      _index++;
      _enter(offset);
      final operand = _parseUnary();
      _depth--;
      return _Negation(operand, offset);
    }
    return _parsePrimary();
  }

  _Expression _parsePrimary() {
    final token = _current;
    switch (token.kind) {
      case _TokenKind.trueLiteral:
      case _TokenKind.falseLiteral:
      case _TokenKind.nullLiteral:
      case _TokenKind.number:
      case _TokenKind.string:
        _index++;
        return _Literal(token.literal, token.offset);
      case _TokenKind.reference:
        _index++;
        return _Reference(token.uri, token.accessors, token.offset);
      case _TokenKind.leftParen:
        _index++;
        _enter(token.offset);
        final inner = _parseOr();
        if (_current.kind != _TokenKind.rightParen) {
          throw _syntax('expected ")"', _current.offset);
        }
        _index++;
        _depth--;
        return inner;
      case _TokenKind.rightParen:
      case _TokenKind.not:
      case _TokenKind.equal:
      case _TokenKind.notEqual:
      case _TokenKind.less:
      case _TokenKind.lessOrEqual:
      case _TokenKind.greater:
      case _TokenKind.greaterOrEqual:
      case _TokenKind.and:
      case _TokenKind.or:
      case _TokenKind.end:
        throw _syntax('expected a value', token.offset);
    }
  }

  void _enter(int offset) {
    _depth++;
    if (_depth > _limits.maxDepth) {
      throw _ParseError(
        UiExpressionDiagnostic(
          fault: UiExpressionFault.limitExceeded,
          message: 'expression nesting exceeds ${_limits.maxDepth}',
          offset: offset,
        ),
      );
    }
  }

  _ParseError _syntax(String message, int offset) {
    return _ParseError(
      UiExpressionDiagnostic(
        fault: UiExpressionFault.syntax,
        message: message,
        offset: offset,
      ),
    );
  }
}
