part of 'ui_expression_evaluator.dart';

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

final Set<String> _schemes = UiScreenBoundaryParser.bindingSchemes
    .where((scheme) => scheme != 'store-query')
    .toSet();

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
    if (_isDigit(char) ||
        (char == 0x2D &&
            index + 1 < source.length &&
            _isDigit(source.codeUnitAt(index + 1)))) {
      final start = index;
      if (char == 0x2D) {
        index++;
      }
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
      final text = source.substring(start, cursor);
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
