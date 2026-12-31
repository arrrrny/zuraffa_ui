import 'dart:convert';

/// A declarative binding URI, parsed without reflection.
///
/// Five schemes are supported, each addressing one reactive source:
///
/// * `store:<EntityType>/<principalKey>/<jsonPointer>` — one entity field.
/// * `store-query:<EntityType>?where=<wire>&sort=<wire>` — a filtered,
///   ordered query over one entity type.
/// * `ui:<jsonPointer>` — one slice of the host's two-way UI state.
/// * `domain:<jsonPointer>` — one slice of the host's domain state.
/// * `local:<jsonPointer>` — one slice of the screen document's local
///   parameters (`UiScreenDocument.initialLocalParams`), the data an agent
///   synthesizes inline instead of compiling an entity for it.
///
/// This is the single strict parser for the binding grammar: the boundary
/// validator and the runtime resolvers all go through [parse].
///
/// Parsing never throws: a URI that cannot be understood becomes a
/// [ZfaInvalidBindingUri] carrying the reason, and the resolver turns that
/// into an explicit boundary diagnostic instead of a null-safety crash.
sealed class ZfaBindingUri {
  const ZfaBindingUri({required this.raw});

  /// Every scheme [parse] understands.
  ///
  /// Kept beside the [parse] switch so a new scheme is added in one place;
  /// callers that must distinguish an unknown scheme from a malformed URI
  /// read this set.
  static const Set<String> schemes = <String>{
    'store',
    'store-query',
    'ui',
    'domain',
    'local',
  };

  /// The URI exactly as it was written, kept for diagnostics.
  final String raw;

  /// Parses [raw] into one of the binding URI shapes.
  static ZfaBindingUri parse(String raw) {
    final colon = raw.indexOf(':');
    if (colon <= 0) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: '',
        reason: 'a binding URI needs a scheme, e.g. "store:Entity/key/field"',
      );
    }
    final scheme = raw.substring(0, colon);
    final rest = raw.substring(colon + 1);
    return switch (scheme) {
      'store' => _parseStore(raw, rest),
      'store-query' => _parseStoreQuery(raw, rest),
      'ui' => _parseUi(raw, rest),
      // The local parameters are plain JSON the document carries, so the
      // pointer travels verbatim exactly like `domain:`: the map is addressed
      // by RFC 6901 text, and percent-decoding would retarget a key spelled
      // with a `%`.
      'local' => _parseLocal(raw, rest),
      // The domain registry is keyed by the JSON Pointer text itself, not by
      // a URI: `ZfaDomainState.register/select` store `normalizeJsonPointer`
      // output verbatim. Percent-decoding here would retarget a registered
      // `'/a%20b'` to `'/a b'` (and turn a stray `%` into a parse error), so
      // the pointer travels untouched and the registry stays authoritative.
      'domain' => _parseDomain(raw, rest),
      _ => ZfaInvalidBindingUri(
        raw: raw,
        scheme: scheme,
        reason: 'unknown binding scheme "$scheme"',
      ),
    };
  }

  static ZfaBindingUri _parseDomain(String raw, String rest) {
    final pointer = normalizeJsonPointer(rest);
    if (!isValidJsonPointer(pointer)) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'domain',
        reason: 'expected domain:<jsonPointer>',
      );
    }
    return ZfaDomainBindingUri(raw: raw, jsonPointer: pointer);
  }

  static ZfaBindingUri _parseUi(String raw, String rest) {
    final pointer = normalizeJsonPointer(rest);
    if (!isValidJsonPointer(pointer)) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'ui',
        reason: 'expected ui:<jsonPointer>',
      );
    }
    return ZfaUiBindingUri(raw: raw, jsonPointer: pointer);
  }

  static ZfaBindingUri _parseLocal(String raw, String rest) {
    final pointer = normalizeJsonPointer(rest);
    if (!isValidJsonPointer(pointer)) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'local',
        reason: 'expected local:<jsonPointer>',
      );
    }
    return ZfaLocalBindingUri(raw: raw, jsonPointer: pointer);
  }

  static ZfaBindingUri _parseStore(String raw, String rest) {
    final segments = rest.split('/');
    if (segments.length < 2 || segments[0].isEmpty || segments[1].isEmpty) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store',
        reason: 'expected store:<EntityType>/<principalKey>[/<jsonPointer>]',
      );
    }
    final entityType = _decode(segments[0]);
    final principalKeyText = _decode(segments[1]);
    if (entityType == null || principalKeyText == null) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store',
        reason:
            'the entity type and principal key must be valid '
            'percent-encoded text',
      );
    }
    if (entityType.isEmpty || principalKeyText.isEmpty) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store',
        reason: 'the entity type and principal key must not be empty',
      );
    }
    final pointerSegments = <String>[];
    for (final segment in segments.skip(2)) {
      final decoded = _decode(segment);
      if (decoded == null) {
        return ZfaInvalidBindingUri(
          raw: raw,
          scheme: 'store',
          reason:
              'every JSON pointer segment must be valid '
              'percent-encoded text',
        );
      }
      pointerSegments.add(decoded);
    }
    final pointer = pointerSegments.isEmpty
        ? ''
        : '/${pointerSegments.join('/')}';
    if (!isValidJsonPointer(pointer)) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store',
        reason:
            'the JSON Pointer after the principal key must be well-formed '
            '(a "~" is only valid as "~0" or "~1")',
      );
    }
    return ZfaStoreBindingUri(
      raw: raw,
      entityType: entityType,
      principalKey: principalKeyText,
      principalKeyValue: _decodeKey(principalKeyText),
      jsonPointer: pointer,
    );
  }

  /// Decodes a principal-key segment into the typed value it names.
  ///
  /// A URI carries text, while a store keys by a typed principal key
  /// (`1` is not `'1'`). The segment is therefore read as JSON when it is
  /// one: `1` is an `int`, `true` a `bool`, `"1"` the `String` `1`, and a
  /// `{...}` object the components map of a composite key. Text that is not
  /// JSON stays a `String`, so `Product/sku-1` keeps addressing the string
  /// key `sku-1`.
  static Object _decodeKey(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic> ||
          decoded is List ||
          decoded is String ||
          decoded is num ||
          decoded is bool) {
        return decoded as Object;
      }
      // `null` has no key form: the text is the key.
    } on FormatException {
      // Not JSON: the raw text is the key.
    }
    return text;
  }

  static ZfaBindingUri _parseStoreQuery(String raw, String rest) {
    final question = rest.indexOf('?');
    final typePart = question < 0 ? rest : rest.substring(0, question);
    final queryPart = question < 0 ? '' : rest.substring(question + 1);
    final entityType = _decode(typePart);
    if (entityType == null || entityType.isEmpty) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store-query',
        reason: 'expected store-query:<EntityType>?where=…&sort=…',
      );
    }
    final pairs = _queryPairs(queryPart);
    if (pairs == null) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store-query',
        reason: 'the query parameter names must be valid percent-encoded text',
      );
    }
    Map<String, Object?>? where;
    final sorts = <Map<String, Object?>>[];
    for (final (name, value) in pairs) {
      switch (name) {
        case 'where':
          final wire = _decodeWire(value);
          if (wire.malformed) {
            return ZfaInvalidBindingUri(
              raw: raw,
              scheme: 'store-query',
              reason: 'where must be valid percent-encoded JSON',
            );
          }
          final decoded = wire.json;
          if (decoded is! Map<String, Object?>) {
            return ZfaInvalidBindingUri(
              raw: raw,
              scheme: 'store-query',
              reason: 'where must be a JSON object',
            );
          }
          where = decoded;
        case 'sort':
          final wire = _decodeWire(value);
          if (wire.malformed) {
            return ZfaInvalidBindingUri(
              raw: raw,
              scheme: 'store-query',
              reason: 'sort must be valid percent-encoded JSON',
            );
          }
          final decoded = wire.json;
          if (decoded is Map<String, Object?>) {
            sorts.add(decoded);
          } else if (decoded is List) {
            for (final entry in decoded) {
              if (entry is! Map<String, Object?>) {
                return ZfaInvalidBindingUri(
                  raw: raw,
                  scheme: 'store-query',
                  reason: 'every sort entry must be a JSON object',
                );
              }
              sorts.add(entry);
            }
          } else {
            return ZfaInvalidBindingUri(
              raw: raw,
              scheme: 'store-query',
              reason: 'sort must be a JSON object or a list of them',
            );
          }
      }
    }
    return ZfaStoreQueryBindingUri(
      raw: raw,
      entityType: entityType,
      where: where,
      sorts: List<Map<String, Object?>>.unmodifiable(sorts),
    );
  }

  /// The pairs of [query] with each name decoded; values stay raw for
  /// `_decodeWire`.
  ///
  /// Null when a name is not valid percent-encoded text: a malformed escape
  /// is a parse failure, never a crash.
  static List<(String, String)>? _queryPairs(String query) {
    if (query.isEmpty) return const <(String, String)>[];
    final pairs = <(String, String)>[];
    for (final part in query.split('&')) {
      if (part.isEmpty) continue;
      final equals = part.indexOf('=');
      final name = equals < 0 ? part : part.substring(0, equals);
      final decoded = _decodeQueryComponent(name);
      if (decoded == null) return null;
      pairs.add((decoded, equals < 0 ? '' : part.substring(equals + 1)));
    }
    return pairs;
  }

  /// [text] as a decoded query component, or null when it is not valid
  /// percent-encoded text.
  static String? _decodeQueryComponent(String text) {
    try {
      return Uri.decodeQueryComponent(text);
      // Malformed input surfaces as ArgumentError/FormatException;
      // these narrow catches map a parse failure to null, not a crash.
      // ignore: avoid_catching_errors
    } on ArgumentError {
      // Uri reports malformed percent-encoding as an ArgumentError; a bad
      // escape is a parse failure, not a crash.
      return null;
    } on FormatException {
      return null;
    }
  }

  /// The decoded wire of one query value.
  ///
  /// `malformed` is true when [text] is not valid percent-encoded text at
  /// all; `json` is null when the decoded text is not JSON.
  static ({Object? json, bool malformed}) _decodeWire(String text) {
    final decoded = _decodeQueryComponent(text);
    if (decoded == null) return (json: null, malformed: true);
    try {
      return (json: jsonDecode(decoded), malformed: false);
    } on FormatException {
      return (json: null, malformed: false);
    }
  }

  static String? _decode(String segment) {
    try {
      return Uri.decodeComponent(segment);
      // Same as _decodeQueryComponent: Uri.decodeComponent reports malformed
      // segments as ArgumentError; the narrow catch is deliberate parse-failure
      // handling, not a swallowed crash, so the Error-subclass catch stands.
      // ignore: avoid_catching_errors
    } on ArgumentError {
      // Uri.decodeComponent reports malformed percent-encoding as an
      // ArgumentError; a bad URI segment is a parse failure, not a crash.
      return null;
    } on FormatException {
      return null;
    }
  }
}

/// Normalizes [pointer] to an RFC 6901 JSON Pointer: a leading `/` is added
/// when the text is not empty and does not already carry one.
String normalizeJsonPointer(String pointer) {
  if (pointer.isEmpty || pointer.startsWith('/')) return pointer;
  return '/$pointer';
}

/// Encodes [pointer] for a binding URI: every segment is percent-encoded, so
/// [ZfaBindingUri.parse] decodes it back to the same pointer.
///
/// The RFC 6901 escapes `~0` (a literal `~`) and `~1` (a literal `/`) are
/// part of the pointer text and stay as they are; only the URI transport
/// layer (`%`, a raw `/` inside a segment, …) is percent-encoded. This is the
/// exact inverse of the parse-side segment decoding:
///
/// ```dart
/// final pointer = '/a%2Fb/root~1title';
/// ZfaBindingUri.parse('store:T/k${encodeJsonPointer(pointer)}')
///     .jsonPointer; // '/a%2Fb/root~1title'
/// ```
String encodeJsonPointer(String pointer) {
  final normalized = normalizeJsonPointer(pointer);
  if (normalized.isEmpty) return '';
  return '/${normalized.substring(1).split('/').map(Uri.encodeComponent).join('/')}';
}

/// `~` must be followed by `0` or `1`; anything else is not a JSON Pointer.
final RegExp _invalidPointerEscape = RegExp('~(?![01])');

/// Whether [pointer] is a well-formed RFC 6901 JSON Pointer.
///
/// The only escape rule a pointer carries is `~0` / `~1`; a bare `~` or
/// `~2` addresses nothing, so a binding that carries one is rejected here
/// rather than failing later in the state root.
bool isValidJsonPointer(String pointer) =>
    !_invalidPointerEscape.hasMatch(pointer);

/// One entity field of a `ZfaStore`: `store:Product/sku-1/price`.
final class ZfaStoreBindingUri extends ZfaBindingUri {
  const ZfaStoreBindingUri({
    required super.raw,
    required this.entityType,
    required this.principalKey,
    required this.principalKeyValue,
    required this.jsonPointer,
  });

  /// The registered entity type name, e.g. `Product`.
  final String entityType;

  /// The principal-key segment as decoded text, e.g. `sku-1`.
  ///
  /// This is the historical key form and stays a [String] for every reader
  /// written against it. A store addresses typed keys, so the resolver uses
  /// [principalKeyValue] instead.
  final String principalKey;

  /// The entity's principal key, in the typed form the segment named.
  ///
  /// The segment is JSON when it is one, so `1` is an `int`, `true` a `bool`,
  /// `"1"` the `String` `1`, and `{"sellerId":"a","sku":"b"}` the components
  /// of a composite key; text that is not JSON stays a `String`. The resolver
  /// folds the value through `zfaDecodePrincipalKey`, so the key the store
  /// digests is the one this URI names.
  final Object principalKeyValue;

  /// The RFC 6901 pointer to the bound field; empty addresses the entity.
  final String jsonPointer;

  @override
  String toString() => 'ZfaStoreBindingUri($raw)';
}

/// A filtered, ordered query over one entity type:
/// `store-query:Product?where=…&sort=…`.
final class ZfaStoreQueryBindingUri extends ZfaBindingUri {
  const ZfaStoreQueryBindingUri({
    required super.raw,
    required this.entityType,
    required this.where,
    required this.sorts,
  });

  /// The registered entity type name, e.g. `Product`.
  final String entityType;

  /// The `ZorphyFilter.toWire` map, when the URI carried a `where`.
  final Map<String, Object?>? where;

  /// The `ZorphySort.toWire` maps, in URI order.
  final List<Map<String, Object?>> sorts;

  @override
  String toString() => 'ZfaStoreQueryBindingUri($raw)';
}

/// One slice of the host's two-way UI state: `ui:/editDraft/price`.
final class ZfaUiBindingUri extends ZfaBindingUri {
  const ZfaUiBindingUri({required super.raw, required this.jsonPointer});

  /// The RFC 6901 pointer into the UI-state root; empty addresses the root.
  final String jsonPointer;

  @override
  String toString() => 'ZfaUiBindingUri($raw)';
}

/// One slice of the host's domain state: `domain:/listIds`.
final class ZfaDomainBindingUri extends ZfaBindingUri {
  const ZfaDomainBindingUri({
    required super.raw,
    required this.jsonPointer,
  });

  /// The RFC 6901 pointer into the domain state.
  final String jsonPointer;

  @override
  String toString() => 'ZfaDomainBindingUri($raw)';
}

/// One slice of the screen document's local parameters:
/// `local:/criteria`.
///
/// The parameters are the document's own inline JSON
/// (`UiScreenDocument.initialLocalParams`), so a binding addresses an agent-
/// synthesized value without any compiled entity type being registered.
final class ZfaLocalBindingUri extends ZfaBindingUri {
  const ZfaLocalBindingUri({required super.raw, required this.jsonPointer});

  /// The RFC 6901 pointer into the local parameters; empty addresses the root.
  final String jsonPointer;

  @override
  String toString() => 'ZfaLocalBindingUri($raw)';
}

/// A URI that could not be understood, carrying why.
final class ZfaInvalidBindingUri extends ZfaBindingUri {
  const ZfaInvalidBindingUri({
    required super.raw,
    required this.scheme,
    required this.reason,
  });

  /// The scheme that was read, empty when the URI had none.
  final String scheme;

  /// A human-readable explanation of the parse failure.
  final String reason;

  @override
  String toString() => 'ZfaInvalidBindingUri($raw: $reason)';
}
