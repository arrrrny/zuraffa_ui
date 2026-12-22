/// JSON-pointer token helpers (RFC 6901).
///
/// Both the wire boundary parser and the action-template trust boundary build
/// JSON-pointer paths into untrusted payloads, so the escaping lives here
/// once: a divergence between two copies would corrupt every reported path.
library;

/// Escapes one JSON-pointer token: `~` becomes `~0`, then `/` becomes `~1`.
String escapePointerToken(String token) =>
    token.replaceAll('~', '~0').replaceAll('/', '~1');

/// Unescapes one JSON-pointer token: `~1` becomes `/`, then `~0` becomes `~`.
String unescapePointerToken(String token) =>
    token.replaceAll('~1', '/').replaceAll('~0', '~');

/// Reads [pointer] out of [root], answering `null` when it addresses nothing.
///
/// A map token addresses a key, a list token an index, and anything else ends
/// the walk with `null`: a missing path is a diagnostic at the call site, never
/// a crash. An empty pointer addresses [root] itself. Empty tokens are
/// skipped, matching the reader the render context has always used for its
/// `ui:` fallback.
Object? readJsonPointer(Object? root, String pointer) {
  var current = root;
  for (final rawToken in pointer.split('/')) {
    if (rawToken.isEmpty) {
      continue;
    }
    final token = unescapePointerToken(rawToken);
    final value = current;
    if (value is Map<Object?, Object?>) {
      current = value[token];
    } else if (value is List) {
      final index = int.tryParse(token);
      if (index == null || index < 0 || index >= value.length) {
        return null;
      }
      current = value[index];
    } else {
      return null;
    }
  }
  return current;
}
