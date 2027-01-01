part of 'ui_screen_boundary_parser.dart';

/// `scheme:` prefix of a binding URI; a plain expression has none.
final RegExp _schemePrefix = RegExp(r'^([A-Za-z][A-Za-z0-9+.\-]*):');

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
