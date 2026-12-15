part of 'ui_expression_evaluator.dart';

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
