part of 'ui_screen_boundary_parser.dart';

/// A binding-URI token outside string literals: a scheme, a colon, and a
/// non-empty target that stops at expression delimiters. The negative
/// lookbehind keeps an identifier prefix (`xui:/name`) or an object key
/// (`foo:`) from being read as a URI; the target stops at whitespace and at
/// the boolean/comparison delimiters so a compound expression splits into
/// one token per binding URI.
final RegExp _bindingToken = RegExp(
  r'(?<![A-Za-z0-9_.\-/])([A-Za-z][A-Za-z0-9+.\-]*):([^\s()&|!=<>,?;]+)',
);

/// True when [value] is a compound expression rather than a single binding
/// token: whitespace, a quoted string, or a boolean operator. A bare token
/// (`store:Entity/key/field`) is fast-pathed whole.
///
/// A bare ternary `?` is deliberately not a trigger: it is ambiguous with a
/// `store-query:` query string (`Product?where=x`) and would otherwise
/// truncate that standalone URI. `&&`/`||` cannot appear inside a binding
/// URI (the target stops at them), so they are safe triggers.
bool _hasExpressionSyntax(String value) {
  if (value.isEmpty) return false;
  if (value.contains(' ') ||
      value.contains('\t') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return true;
  }
  if (value.contains("'") || value.contains('"')) return true;
  return value.contains('&&') || value.contains('||');
}

/// Removes single- and double-quoted string literals (respecting `\` escapes)
/// so their contents are never scanned as binding URIs. Each literal is
/// replaced by a space so adjacent tokens are not joined across it.
String _stripStringLiterals(String value) {
  final buffer = StringBuffer();
  var index = 0;
  while (index < value.length) {
    final ch = value[index];
    if (ch == '"' || ch == "'") {
      buffer.write(' ');
      index++;
      while (index < value.length) {
        if (value[index] == r'\') {
          index += 2; // skip the escaped character (incl. \" or \')
          continue;
        }
        if (value[index] == ch) {
          index++;
          break;
        }
        index++;
      }
      continue;
    }
    buffer.write(ch);
    index++;
  }
  return buffer.toString();
}

/// True when an unknown-scheme target is URI-shaped (a leading path or a
/// fragment) rather than a plain object-literal key.
bool _looksLikeUriTarget(String target) =>
    target.startsWith('/') || target.contains('#');

class _RawFrame {
  const _RawFrame(this.value, this.path, this.depth, {this.leaving = false});

  final Object? value;
  final String path;
  final int depth;
  final bool leaving;
}

class _NodeFrame {
  const _NodeFrame(this.node, this.path);

  final UiNode node;
  final String path;
}

/// `scheme:` prefix of a binding URI; a plain expression has none.
final RegExp _schemePrefix = RegExp(r'^([A-Za-z][A-Za-z0-9+.\-]*):');

/// Validates [expression] as a binding URI when it carries a URI scheme.
///
/// A value with no scheme prefix (`user.signedIn`, `a ? b : c`) is a plain
/// expression and is left to the expression engine. A value with a scheme
/// prefix is parsed by [ZfaBindingUri], the same strict parser the runtime
/// uses: an unknown scheme or a malformed URI is a violation naming the
/// field (the path) and the scheme, never silently accepted.
void _checkBinding(
  String? expression,
  String path,
  List<FieldViolation> violations,
) {
  if (expression == null) {
    return;
  }
  _checkBindingValue(expression, path, violations);
}

void _checkBindingValue(
  String value,
  String path,
  List<FieldViolation> violations, {
  bool isTemplateSpan = false,
}) {
  final trimmed = value.trim();
  if (!_hasExpressionSyntax(trimmed)) {
    // A single binding token (or a bare template span like `store:`):
    // validate the whole string, exactly as the direct fast path did.
    final match = _schemePrefix.firstMatch(trimmed);
    if (match == null) {
      return;
    }
    _reportInvalidBinding(trimmed, match.group(1)!, path, violations);
    return;
  }
  // A compound expression: every binding URI token outside string literals
  // must validate. Quoted strings are stripped first so a URL or colon
  // inside one is never read as a binding.
  final scanned = _stripStringLiterals(trimmed);
  for (final match in _bindingToken.allMatches(scanned)) {
    final scheme = match.group(1)!;
    final target = match.group(2)!;
    if (!ZfaBindingUri.schemes.contains(scheme)) {
      // Inside a template span the expression engine owns plain keys, so a
      // non-scheme token is not a binding. Outside, only a URI-shaped target
      // (a leading path or a fragment) is a binding, not a plain object key.
      if (isTemplateSpan || !_looksLikeUriTarget(target)) continue;
    }
    _reportInvalidBinding('$scheme:$target', scheme, path, violations);
  }
}

/// Reports [candidate] when it is not a valid binding URI, using the scheme
/// from its prefix: a known scheme that fails to parse is
/// `invalid_binding_uri`, an unknown scheme is `unknown_binding_scheme`. A
/// well-formed candidate is silent.
void _reportInvalidBinding(
  String candidate,
  String scheme,
  String path,
  List<FieldViolation> violations,
) {
  final uri = ZfaBindingUri.parse(candidate);
  if (uri is! ZfaInvalidBindingUri) {
    return;
  }
  final known = ZfaBindingUri.schemes.contains(scheme);
  violations.add(
    FieldViolation(
      path: path,
      expected: known
          ? 'well-formed $scheme binding URI'
          : 'binding URI scheme (${ZfaBindingUri.schemes.join(', ')})',
      actual: known
          ? 'malformed $scheme binding URI: ${uri.reason}'
          : 'unknown binding scheme "$scheme"',
      code: known ? 'invalid_binding_uri' : 'unknown_binding_scheme',
    ),
  );
}

/// Validates every `${…}` span of [template] as a binding or expression.
///
/// An unterminated or empty span is rejected, and a span carrying a binding
/// scheme is validated exactly like a dedicated binding field.
void _checkTemplate(
  String? template,
  String path,
  List<FieldViolation> violations,
) {
  if (template == null) {
    return;
  }
  var cursor = 0;
  while (true) {
    final start = template.indexOf(r'${', cursor);
    if (start < 0) {
      return;
    }
    // The renderer's own grammar: a span ends at the first `}` and needs
    // one content character. Never count braces here, or the boundary and
    // the renderer disagree on `${'{'}` and `${foo({a: 1})}`.
    final match = templatePlaceholder.matchAsPrefix(template, start);
    if (match != null) {
      final span = match.group(1)!.trim();
      if (span.isEmpty) {
        violations.add(
          FieldViolation(
            path: path,
            expected: 'non-empty template span',
            actual: 'empty template span',
            code: 'invalid_template_span',
          ),
        );
      } else {
        _checkBindingValue(span, path, violations, isTemplateSpan: true);
      }
      cursor = match.end;
      continue;
    }
    final close = template.indexOf('}', start + 2);
    if (close < 0) {
      violations.add(
        FieldViolation(
          path: path,
          expected: r'closed ${…} template span',
          actual: 'unterminated template span',
          code: 'invalid_template_span',
        ),
      );
      return;
    }
    // `${}`: the renderer's grammar needs one content character.
    violations.add(
      FieldViolation(
        path: path,
        expected: 'non-empty template span',
        actual: 'empty template span',
        code: 'invalid_template_span',
      ),
    );
    cursor = close + 1;
  }
}
