import 'dart:convert';

/// A declarative binding URI, parsed without reflection.
///
/// Three schemes are supported, each addressing one reactive source:
///
/// * `store:<EntityType>/<principalKey>/<jsonPointer>` — one entity field.
/// * `store-query:<EntityType>?where=<wire>&sort=<wire>` — a filtered,
///   ordered query over one entity type.
/// * `domain:<jsonPointer>` — one slice of the host's domain state.
///
/// Parsing never throws: a URI that cannot be understood becomes a
/// [ZfaInvalidBindingUri] carrying the reason, and the resolver turns that
/// into an explicit boundary diagnostic instead of a null-safety crash.
sealed class ZfaBindingUri {
  const ZfaBindingUri({required this.raw});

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
      'domain' => ZfaDomainBindingUri(
        raw: raw,
        jsonPointer: normalizeJsonPointer(rest),
      ),
      _ => ZfaInvalidBindingUri(
        raw: raw,
        scheme: scheme,
        reason: 'unknown binding scheme "$scheme"',
      ),
    };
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
    final principalKey = _decode(segments[1]);
    if (entityType == null || principalKey == null) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store',
        reason:
            'the entity type and principal key must be valid '
            'percent-encoded text',
      );
    }
    if (entityType.isEmpty || principalKey.isEmpty) {
      return ZfaInvalidBindingUri(
        raw: raw,
        scheme: 'store',
        reason: 'the entity type and principal key must not be empty',
      );
    }
    final pointer = segments.length <= 2
        ? ''
        : '/${segments.skip(2).join('/')}';
    return ZfaStoreBindingUri(
      raw: raw,
      entityType: entityType,
      principalKey: principalKey,
      jsonPointer: pointer,
    );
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
    Map<String, dynamic>? where;
    final sorts = <Map<String, dynamic>>[];
    for (final pair in _queryPairs(queryPart)) {
      final value = pair.$2;
      switch (pair.$1) {
        case 'where':
          final decoded = _decodeWire(value);
          if (decoded is! Map<String, dynamic>) {
            return ZfaInvalidBindingUri(
              raw: raw,
              scheme: 'store-query',
              reason: 'where must be a JSON object',
            );
          }
          where = decoded;
        case 'sort':
          final decoded = _decodeWire(value);
          if (decoded is Map<String, dynamic>) {
            sorts.add(decoded);
          } else if (decoded is List) {
            for (final entry in decoded) {
              if (entry is! Map<String, dynamic>) {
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
      sorts: List<Map<String, dynamic>>.unmodifiable(sorts),
    );
  }

  static Iterable<(String, String)> _queryPairs(String query) sync* {
    if (query.isEmpty) return;
    for (final part in query.split('&')) {
      if (part.isEmpty) continue;
      final equals = part.indexOf('=');
      final name = equals < 0 ? part : part.substring(0, equals);
      final value = equals < 0 ? '' : part.substring(equals + 1);
      yield (Uri.decodeQueryComponent(name), value);
    }
  }

  static Object? _decodeWire(String value) {
    try {
      return jsonDecode(Uri.decodeQueryComponent(value));
    } on FormatException {
      return null;
    }
  }

  static String? _decode(String segment) {
    try {
      return Uri.decodeComponent(segment);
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

/// One entity field of a `ZfaStore`: `store:Product/sku-1/price`.
final class ZfaStoreBindingUri extends ZfaBindingUri {
  const ZfaStoreBindingUri({
    required super.raw,
    required this.entityType,
    required this.principalKey,
    required this.jsonPointer,
  });

  /// The registered entity type name, e.g. `Product`.
  final String entityType;

  /// The entity's principal key, e.g. `sku-1`.
  ///
  /// A URI can only carry the key as text, so a `store:` binding addresses a
  /// `String` principal key. The store digests keys type-tagged (`i1` is not
  /// `s"1"`), and a non-String key (an int, a composite map) has no text form
  /// this URI could decode back into the key the store knows: such an entity
  /// needs a host-side binding API rather than a `store:` URI.
  final String principalKey;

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
  final Map<String, dynamic>? where;

  /// The `ZorphySort.toWire` maps, in URI order.
  final List<Map<String, dynamic>> sorts;

  @override
  String toString() => 'ZfaStoreQueryBindingUri($raw)';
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
