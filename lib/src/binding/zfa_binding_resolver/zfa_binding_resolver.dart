part of '../zfa_binding_resolver.dart';

/// Turns binding URIs into [ZfaBoundSignal]s over a [ZfaStore] and the host's
/// domain state.
///
/// Nothing here reflects: entity types are registered explicitly with
/// [registerType], and field access comes from generated descriptors or
/// generated `resolvePath` switch-tables. The resolver owns the reactive
/// island of every binding it mints through [owner].
final class ZfaBindingResolver {
  /// Creates a resolver scoped to [owner].
  ///
  /// [localParams] is the read side of the screen document's inline JSON
  /// (`UiScreenDocument.initialLocalParams`): a `local:<jsonPointer>` binding
  /// resolves against it. It is a callback rather than a snapshot so a reader
  /// always sees the current document, and it is called inside the binding's
  /// reactive effect: a provider that itself reads a signal makes `local:`
  /// bindings reactive to that signal's writes.
  ZfaBindingResolver({
    required this.owner,
    ZfaStore? store,
    ZfaDomainState? domainState,
    Map<String, Object?> Function()? localParams,
  }) : _store = store,
       _domainState = domainState,
       _localParams = localParams;

  /// The object every minted signal and effect is scoped to.
  final Object owner;

  final ZfaStore? _store;
  final ZfaDomainState? _domainState;
  final Map<String, Object?> Function()? _localParams;
  final Map<String, ZfaBindingType<ZorphyEntityBase<Object?>>> _types =
      <String, ZfaBindingType<ZorphyEntityBase<Object?>>>{};

  /// Whether this resolver carries a document `localParams` provider for
  /// `local:` bindings.
  ///
  /// A resolver without it cannot answer a `local:` URI, so a host resolver
  /// must not seize `local:` bindings the document can answer itself.
  bool get hasLocalParams => _localParams != null;

  /// Whether [reference] is a `local:` binding, classified by the same
  /// [ZfaBindingUri.parse] the resolver stack uses everywhere, so a scheme
  /// check never diverges on whitespace or a malformed URI.
  ///
  /// Shared by the render context and the X-Ray capture resolver: a part
  /// cannot import the URI library directly, so the classification lives here
  /// and both callers agree on it.
  static bool isLocalBindingReference(String reference) =>
      ZfaBindingUri.parse(reference) is ZfaLocalBindingUri;

  /// The store's own identity for [key]: canonical for a value, never an
  /// address.
  ///
  /// Two equal composite (`Map` / `List`) keys built separately are the same
  /// principal key, but `==` on them is identity; the canonical text is what
  /// [ZfaStore] buckets a row by, so caching on it restores value semantics.
  String _keyText(Object key) {
    try {
      return zfaCanonicalKeyText(key);
    } on AppFailure {
      // A key kind with no canonical form still gets a stable-per-instance
      // bucket rather than a crash out of a preview or a bind.
      return '${key.runtimeType}:$key';
    }
  }

  /// One document per `(typeName, principal key)`, reused across bindings.
  ///
  /// [ZfaDocument] registers a [ZfaComputed] in the store's island and has no
  /// dispose, so minting one per bind would accumulate a computed and its
  /// subscriptions per bind (one per list row). The resolver owns its
  /// documents for its own lifetime instead. The key is the canonical key
  /// text, so an equal composite key parsed from another URI reuses it.
  final Map<(String, String), ZfaDocument<ZorphyEntityBase<Object?>>>
  _documents = <(String, String), ZfaDocument<ZorphyEntityBase<Object?>>>{};

  /// The maximum number of documents kept per resolver.
  ///
  /// A long-lived resolver binds rows that never come back, so an unbounded
  /// cache grows with every entity ever bound. An evicted document is rebuilt
  /// on the next read (the store re-registers it), so eviction costs a
  /// re-registration, never correctness.
  static const int maxDocuments = 256;

  /// Optimistic overlays, one signal per principal key. A bound entity reads
  /// its preview instead of the stored document until the overlay is cleared.
  ///
  /// A signal per key (rather than one map signal) keeps a preview change
  /// scoped to the bindings of that key: with one map signal every store
  /// binding re-ran whenever any preview changed. Keys keep their signal after
  /// a clear (holding `null`) so an effect's subscription stays stable. The
  /// key is the canonical key text: a host may call [preview] with an equal
  /// composite map built separately, and identity-keying would silently miss.
  final Map<String, ZfaSignal<ZorphyEntityBase<Object?>?>> _preview =
      <String, ZfaSignal<ZorphyEntityBase<Object?>?>>{};

  ZfaSignal<ZorphyEntityBase<Object?>?> _previewFor(Object principalKey) {
    final key = _keyText(principalKey);
    final existing = _preview[key];
    if (existing != null) return existing;
    if (_preview.length >= maxPreviews) _evictPreview();
    return _preview[key] = ZfaSignal<ZorphyEntityBase<Object?>?>(owner, null);
  }

  /// The maximum number of optimistic overlays kept per resolver.
  ///
  /// Overlays are kept after a clear (holding `null`) so an effect's
  /// subscription stays stable, which means a long-lived resolver accumulates
  /// one entry per key ever previewed.
  static const int maxPreviews = 256;

  /// Drops one overlay entry to stay under [maxPreviews].
  ///
  /// A cleared entry (holding `null`) is dropped first: it carries no draft a
  /// binding could lose. Only when every entry is a live overlay is the oldest
  /// one dropped, and its draft is LOST: the next [preview] for that key
  /// re-establishes the entry, but not the unsaved draft it held. Raising
  /// [maxPreviews] narrows that window; it cannot close it.
  ///
  /// The scan runs inside a `visibleWhen` computed, so the reads are
  /// untracked: subscribing the expression to every preview the eviction scan
  /// touches would recompute it on unrelated preview changes and keep those
  /// (now evicted) signals reachable through its dependency set.
  void _evictPreview() {
    for (final entry in _preview.entries) {
      if (zfaUntracked(() => entry.value.value) == null) {
        _preview.remove(entry.key);
        return;
      }
    }
    _preview.remove(_preview.keys.first);
  }

  ZfaDocument<ZorphyEntityBase<Object?>> _documentFor(
    ZfaBindingType<ZorphyEntityBase<Object?>> type,
    ZfaStore store,
    Object key,
  ) {
    final cacheKey = (type.typeName, _keyText(key));
    final existing = _documents.remove(cacheKey);
    if (existing != null) {
      // Re-insert so the map stays in least-recently-used order.
      _documents[cacheKey] = existing;
      return existing;
    }
    if (_documents.length >= maxDocuments) {
      _documents.remove(_documents.keys.first);
    }
    return _documents[cacheKey] = type.document(store, key);
  }

  /// Releases every cache this resolver owns. Idempotent.
  ///
  /// Documents and signals are owned by the reactive island of [owner] and
  /// have no dispose of their own, so this only drops the resolver's
  /// references: a binding still held elsewhere keeps working.
  void dispose() {
    _documents.clear();
    _preview.clear();
    _parsedUris.clear();
    _types.clear();
  }

  /// Registers [descriptor]'s entity type for `store:` and `store-query:`.
  ///
  /// [resolvePath] is the generated switch-table (`Entity.resolvePath`); when
  /// omitted only top-level fields resolve through the descriptor.
  void registerType<T extends ZorphyEntityBase<Object?>>(
    ZorphyEntityDescriptor<T> descriptor, {
    ZfaPathResolver<T>? resolvePath,
  }) {
    _types[descriptor.typeName] = _ZfaBindingType<T>(descriptor, resolvePath);
  }

  /// The registered adapter for [typeName], or `null` when none is.
  ///
  /// Collection renderers hold rows erased over the entity base, so they read
  /// a row's identity and wire map through this typed seam instead of casting
  /// a descriptor themselves.
  ZfaBindingType<ZorphyEntityBase<Object?>>? bindingType(String typeName) =>
      _types[typeName];

  /// Whether [typeName] resolves [jsonPointer] through its registered
  /// `Entity.resolvePath` switch-table.
  bool canResolvePath(String typeName, String jsonPointer) {
    final type = _types[typeName];
    return type != null && type.canResolve(jsonPointer);
  }

  /// Reads [jsonPointer] out of [entity] as [typeName].
  ///
  /// Resolution runs through the generated `Entity.resolvePath` when the host
  /// registered it, so nested pointers (`/address/city`) resolve without
  /// reflection. Answers `null` for an unregistered type, a foreign entity or
  /// an unresolvable pointer.
  Object? selectPath(
    String typeName,
    ZorphyEntityBase<Object?> entity,
    String jsonPointer,
  ) {
    final type = _types[typeName];
    if (type == null ||
        !type.accepts(entity) ||
        !type.canResolve(jsonPointer)) {
      return null;
    }
    return type.select(entity, jsonPointer);
  }

  /// The reactive document for [key] under [typeName], or `null` without a
  /// store / registered type.
  ///
  /// Documents are cached per `(type, key)` for the resolver's lifetime, so
  /// every row and every binding of one entity share it.
  ZfaDocument<ZorphyEntityBase<Object?>>? documentFor(
    String typeName,
    Object key,
  ) {
    final store = _store;
    final type = _types[typeName];
    if (store == null || type == null) return null;
    return _documentFor(type, store, key);
  }

  /// Overlays [entity] over the stored entity under [principalKey] until
  /// [clearPreview].
  ///
  /// This is the optimistic half of a two-way binding: a form draft is visible
  /// to every bound leaf immediately, and the store remains the source of
  /// truth when the draft is cleared.
  void preview(Object principalKey, ZorphyEntityBase<Object?> entity) {
    _previewFor(principalKey).value = entity;
  }

  /// Drops the optimistic overlay for [principalKey].
  void clearPreview(Object principalKey) {
    _preview[_keyText(principalKey)]?.value = null;
  }

  /// The maximum number of parsed URIs kept per resolver.
  ///
  /// A resolver lives as long as its binding island, and a per-row dynamic
  /// URI is a distinct raw text, so an unbounded cache would grow with the
  /// rows ever bound. The parsed value is immutable and cheap to rebuild, so
  /// the oldest entry is dropped past this bound.
  static const int maxParsedUris = 256;

  /// Parsed URIs, one entry per distinct raw text, oldest first.
  ///
  /// A leaf rebuild re-binds the same URI, so parsing it again on every bind
  /// is pure waste; the parsed value is immutable and safe to share. The
  /// cache lives with the resolver, so it dies with the binding island.
  final Map<String, ZfaBindingUri> _parsedUris = <String, ZfaBindingUri>{};

  /// Parses and resolves [raw].
  ZfaBoundSignal bind(String raw) {
    final cached = _parsedUris[raw];
    if (cached != null) return bindUri(cached);
    if (_parsedUris.length >= maxParsedUris) {
      _parsedUris.remove(_parsedUris.keys.first);
    }
    final parsed = ZfaBindingUri.parse(raw);
    _parsedUris[raw] = parsed;
    return bindUri(parsed);
  }

  /// Resolves an already-parsed [uri].
  ZfaBoundSignal bindUri(ZfaBindingUri uri) => switch (uri) {
    ZfaStoreBindingUri() => _bindStore(uri),
    ZfaStoreQueryBindingUri() => _bindStoreQuery(uri),
    ZfaUiBindingUri() => _mint(
      uri,
      () => ZfaBindingDiagnostic(
        fault: ZfaBindingFault.unsupportedScheme,
        binding: uri.raw,
        message: 'ui: bindings resolve through ZfaUiStateBinder',
      ),
    ),
    ZfaDomainBindingUri() => _bindDomain(uri),
    ZfaLocalBindingUri() => _bindLocal(uri),
    ZfaInvalidBindingUri() => _mint(
      uri,
      () => ZfaBindingDiagnostic(
        fault: ZfaBindingFault.unknownScheme,
        binding: uri.raw,
        message: uri.reason,
      ),
    ),
  };

  ZfaBoundSignal _bindStore(ZfaStoreBindingUri uri) {
    final store = _store;
    if (store == null) {
      return _missingSource(uri, 'no ZfaStore was given to the resolver');
    }
    final type = _types[uri.entityType];
    if (type == null) {
      return _unknownType(uri, uri.entityType);
    }
    if (!type.canResolve(uri.jsonPointer)) {
      return _invalidPointer(uri, uri.jsonPointer);
    }
    final decoder = type is ZfaKeyDecoding ? type as ZfaKeyDecoding : null;
    if (decoder == null) {
      // A legacy external adapter cannot decode a typed key: address it by
      // the parsed value, exactly as before this capability existed.
      return _bindStoreKey(uri, type, store, uri.principalKeyValue);
    }
    return decoder
        .decodeKey(uri.principalKeyValue)
        .fold(
          (principalKey) => _bindStoreKey(uri, type, store, principalKey),
          (error) => _invalidKey(uri, error),
        );
  }

  ZfaBoundSignal _bindStoreKey(
    ZfaStoreBindingUri uri,
    ZfaBindingType<ZorphyEntityBase<Object?>> type,
    ZfaStore store,
    Object principalKey,
  ) {
    final document = _documentFor(type, store, principalKey);
    // A URI segment is text: `42` names the int key 42 for an int-keyed
    // entity, but the String key "42" for a String-keyed one, which is what
    // every URI addressed before keys became typed. The typed key wins; the
    // text form is the historical key and is consulted when it has no
    // document. Composite keys have no text form (`toString` is not a key),
    // so they get no fallback.
    final fallbackKey =
        principalKey is String || principalKey is Map<String, Object?>
        ? null
        : principalKey.toString();
    final fallback = fallbackKey == null
        ? null
        : _documentFor(type, store, fallbackKey);
    final previews = <ZfaSignal<ZorphyEntityBase<Object?>?>>[
      _previewFor(principalKey),
      if (fallbackKey != null) _previewFor(fallbackKey),
    ];
    return _mint(uri, () {
      // The overlay is keyed by principal key alone, so a preview of another
      // entity type sharing the key must never reach the erased `select`,
      // whose covariant `T` would throw a TypeError out of the effect.
      ZorphyEntityBase<Object?>? preview;
      for (final signal in previews) {
        final value = signal.value;
        if (value != null && type.accepts(value)) {
          preview = value;
          break;
        }
      }
      final entity = preview ?? document.value ?? fallback?.value;
      if (entity == null) {
        return ZfaBindingDiagnostic(
          fault: ZfaBindingFault.missingDocument,
          binding: uri.raw,
          message: 'no ${uri.entityType} stored under "$principalKey"',
        );
      }
      return type.select(entity, uri.jsonPointer);
    });
  }

  ZfaBoundSignal _bindStoreQuery(ZfaStoreQueryBindingUri uri) {
    final store = _store;
    if (store == null) {
      return _missingSource(uri, 'no ZfaStore was given to the resolver');
    }
    final type = _types[uri.entityType];
    if (type == null) {
      return _unknownType(uri, uri.entityType);
    }
    final ZfaWatch<List<ZorphyEntityBase<Object?>>> watch;
    try {
      watch = type.watchQuery(store, uri.where, uri.sorts);
    } on FormatException catch (error) {
      // The wire is shape-validated before the decode, so the documented
      // FormatException is the only failure a bad query can raise.
      return _invalidQuery(uri, error.message);
    }
    return _mint(uri, () => watch.value, release: watch.dispose);
  }

  ZfaBoundSignal _bindDomain(ZfaDomainBindingUri uri) {
    final slice = _domainState?.select(uri.jsonPointer);
    if (slice == null) {
      return _mint(
        uri,
        () => ZfaBindingDiagnostic(
          fault: ZfaBindingFault.missingDomainSlice,
          binding: uri.raw,
          message: 'no domain slice registered under "${uri.jsonPointer}"',
        ),
      );
    }
    return _mint(uri, () => slice.value);
  }

  ZfaBoundSignal _bindLocal(ZfaLocalBindingUri uri) {
    final read = _localParams;
    if (read == null) {
      return _missingSource(
        uri,
        'no local parameters were given to the resolver',
      );
    }
    // read() runs inside the effect: a provider backed by a signal
    // subscribes this binding to it, so a document patch that changes the
    // local parameters re-reads the pointer.
    return _mint(uri, () => readJsonPointer(read(), uri.jsonPointer));
  }

  ZfaBoundSignal _mint(
    ZfaBindingUri uri,
    Object? Function() read, {
    void Function()? release,
  }) {
    final signal = ZfaSignal<Object?>(owner, read());
    final bound = ZfaBoundSignal._(
      uri: uri,
      owner: owner,
      signal: signal,
      release: release,
    );
    bound._effect = ZfaEffect(owner, () {
      final next = read();
      if (!_sameValue(next, signal.value)) {
        signal.value = next;
        bound._notify();
      }
    });
    return bound;
  }

  ZfaBoundSignal _missingSource(ZfaBindingUri uri, String message) => _mint(
    uri,
    () => ZfaBindingDiagnostic(
      fault: ZfaBindingFault.missingSource,
      binding: uri.raw,
      message: message,
    ),
  );

  ZfaBoundSignal _unknownType(ZfaBindingUri uri, String typeName) => _mint(
    uri,
    () => ZfaBindingDiagnostic(
      fault: ZfaBindingFault.unknownType,
      binding: uri.raw,
      message: 'no descriptor registered for "$typeName"',
    ),
  );

  ZfaBoundSignal _invalidQuery(ZfaBindingUri uri, String message) => _mint(
    uri,
    () => ZfaBindingDiagnostic(
      fault: ZfaBindingFault.invalidQuery,
      binding: uri.raw,
      message: message,
    ),
  );

  ZfaBoundSignal _invalidKey(
    ZfaBindingUri uri,
    BoundaryErr<Object> error,
  ) => _mint(
    uri,
    () => ZfaBindingDiagnostic(
      fault: ZfaBindingFault.invalidKey,
      binding: uri.raw,
      message:
          'the principal key is not a key of "${error.targetType}": '
          '${error.violations.map(_describeViolation).join('; ')}',
    ),
  );

  ZfaBoundSignal _invalidPointer(ZfaBindingUri uri, String pointer) => _mint(
    uri,
    () => ZfaBindingDiagnostic(
      fault: ZfaBindingFault.invalidPointer,
      binding: uri.raw,
      message: '"$pointer" addresses no field of the bound entity',
    ),
  );
}
