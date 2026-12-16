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
