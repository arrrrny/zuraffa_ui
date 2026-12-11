import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';

/// The kinds of boundary fault a binding can resolve to.
enum ZfaBindingFault {
  /// The URI's scheme is not one of `store:`, `store-query:` or `domain:`.
  unknownScheme,

  /// The URI is structurally malformed.
  malformedUri,

  /// No descriptor is registered for the URI's entity type.
  unknownType,

  /// The JSON Pointer addresses no field of the entity.
  invalidPointer,

  /// The addressed entity is not in the store.
  missingDocument,

  /// The URI's principal-key segment is not a key of the entity type.
  invalidKey,

  /// A `where` / `sort` wire payload could not be decoded.
  invalidQuery,

  /// The domain state carries no slice under the pointer.
  missingDomainSlice,

  /// The resolver was not given the source the URI needs.
  missingSource,
}

/// An explicit, non-throwing boundary result for a binding that cannot
/// produce a value.
///
/// A diagnostic is the bound value until the source recovers, so a bad
/// pointer or an absent document renders an error card instead of crashing
/// on a null dereference.
final class ZfaBindingDiagnostic {
  const ZfaBindingDiagnostic({
    required this.fault,
    required this.binding,
    required this.message,
  });

  /// Which boundary fault was reached.
  final ZfaBindingFault fault;

  /// The URI that produced the fault.
  final String binding;

  /// A human-readable explanation.
  final String message;

  @override
  String toString() => 'ZfaBindingDiagnostic(${fault.name}: $message)';
}

String _describeViolation(FieldViolation violation) =>
    '${violation.path} (expected ${violation.expected}, '
    'got ${violation.actual})';

/// Structural equality for bound values: two diagnostics with the same fault
/// are the same value, and two lists are the same value when their elements
/// are, so a recompute that changes nothing does not notify.
///
/// The list case matters: `ZfaStore.watchQuery` mints a fresh
/// `List.unmodifiable` on every recompute, so two equal query results are
/// never `==` and identity comparison would notify on every mutation of the
/// type.
bool _sameValue(Object? a, Object? b) {
  if (a is ZfaBindingDiagnostic && b is ZfaBindingDiagnostic) {
    return a.fault == b.fault &&
        a.binding == b.binding &&
        a.message == b.message;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (!_sameValue(a[index], b[index])) return false;
    }
    return true;
  }
  return a == b;
}

/// Resolves an entity type name and JSON Pointer to a [ZorphyLens].
///
/// Generated `resolvePath` switch-tables have this shape, so a host registers
/// `Entity.resolvePath` once and every nested pointer is resolved by
/// compile-time switch instead of reflection.
typedef ZfaPathResolver<T extends ZorphyEntityBase<Object?>> =
    ZorphyLens<T, Object?>? Function(String jsonPointer);

/// A pointer-addressed registry over the host's domain state.
///
/// The kernel's `ZfaController` exposes its state as [ZfaSignal]s, so a
/// `domain:` binding is a lookup from a JSON Pointer to the signal that
/// carries that slice. Registration is explicit and zero-reflection, and an
/// unregistered pointer resolves to a [ZfaBindingFault.missingDomainSlice]
/// diagnostic rather than a null.
final class ZfaDomainState {
  /// Creates an empty domain state.
  ZfaDomainState();

  final Map<String, ZfaSignal<Object?>> _slices =
      <String, ZfaSignal<Object?>>{};

  /// Registers [slice] under [jsonPointer], replacing any previous signal.
  void register(String jsonPointer, ZfaSignal<Object?> slice) {
    _slices[normalizeJsonPointer(jsonPointer)] = slice;
  }

  /// Removes the slice under [jsonPointer], when one is registered.
  ZfaSignal<Object?>? remove(String jsonPointer) =>
      _slices.remove(normalizeJsonPointer(jsonPointer));

  /// The signal registered under [jsonPointer], or `null`.
  ZfaSignal<Object?>? select(String jsonPointer) =>
      _slices[normalizeJsonPointer(jsonPointer)];

  /// Every registered pointer, in registration order.
  List<String> get pointers => List<String>.unmodifiable(_slices.keys);
}

/// A [ZfaSignal] bound to a declarative URI, plus the lifecycle that keeps it
/// surgical and leak-free.
///
/// The reactive engine is one [ZfaEffect] owned by the resolver's owner: it
/// re-reads the source when that source changes and publishes into [signal]
/// only when the selected value actually changed. A write to a sibling field
/// therefore recomputes the read but never notifies a listener.
final class ZfaBoundSignal {
  ZfaBoundSignal._({
    required this.uri,
    required this.owner,
    required this.signal,
    void Function()? release,
  }) : _release = release;

  /// The URI this signal was resolved from.
  final ZfaBindingUri uri;

  /// The object the reactive island is scoped to.
  final Object owner;

  /// The push-style value stream.
  final ZfaSignal<Object?> signal;

  final void Function()? _release;
  final List<WeakReference<void Function()>> _listeners =
      <WeakReference<void Function()>>[];
  final List<void Function()> _detachers = <void Function()>[];
  ZfaEffect? _effect;
  bool _disposed = false;

  /// Weak-keyed owner -> detachers. An [Expando] never strongly holds its
  /// key, so a collected element takes its attachment entry with it.
  static final Expando<List<void Function()>> _ownerAttachments =
      Expando<List<void Function()>>('zfa.binding.attachments');

  /// The current value, a [ZfaBindingDiagnostic] when the binding is broken.
  Object? get value => signal.value;

  /// Whether [dispose] has released this binding.
  bool get isDisposed => _disposed;

  /// The diagnostic currently carried by [value], when there is one.
  ZfaBindingDiagnostic? get diagnostic {
    final current = value;
    return current is ZfaBindingDiagnostic ? current : null;
  }

  /// Registers [listener] against [listenerOwner], returning a detach
  /// callback.
  ///
  /// [listenerOwner] is the object the listener belongs to (a widget's
  /// element); it is deliberately not the [owner] field, which scopes the
  /// reactive island.
  ///
  /// The listener is held weakly: the owner of the closure (a widget's state)
  /// already keeps it alive for exactly as long as it should live, so the
  /// binding never becomes the GC root that retains a deactivated element.
  void Function() observe(Object listenerOwner, void Function() listener) {
    final reference = WeakReference<void Function()>(listener);
    _listeners.add(reference);
    final attachments = _ownerAttachments[listenerOwner] ??=
        <void Function()>[];
    void detach() {
      _listeners.remove(reference);
      _detachers.remove(detach);
      final current = _ownerAttachments[listenerOwner];
      if (current == null) return;
      current.remove(detach);
      if (current.isEmpty) _ownerAttachments[listenerOwner] = null;
    }

    attachments.add(detach);
    _detachers.add(detach);
    return detach;
  }

  /// Releases the effect and every source watch behind it. Idempotent.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final detach in List<void Function()>.of(_detachers)) {
      detach();
    }
    _detachers.clear();
    _listeners.clear();
    _effect?.dispose();
    _effect = null;
    _release?.call();
  }

  void _notify() {
    _listeners.removeWhere((reference) => reference.target == null);
    for (final reference in List<WeakReference<void Function()>>.of(
      _listeners,
    )) {
      reference.target?.call();
    }
  }
}

/// The typed operations a registered entity type offers to the resolver.
///
/// Every method is virtual and keeps `T` on both sides of its signature, so
/// storing an adapter as [ZfaBindingType] over the base entity is sound:
/// Dart's covariant check runs at the call, where the argument really is a
/// `T`, instead of on an erased closure field where it would fail.
abstract interface class ZfaBindingType<T extends ZorphyEntityBase<Object?>> {
  /// The registered entity type name.
  String get typeName;

  /// Opens the reactive document for [key].
  ZfaDocument<T> document(ZfaStore store, Object key);

  /// Decodes a URI's principal-key segment into the typed key [T] is stored
  /// under, through the entity descriptor.
  ///
  /// The segment is already JSON-typed by [ZfaBindingUri.parse]; a scalar is
  /// wrapped under the descriptor's key field and a composite components map
  /// is passed through, so `zfaDecodePrincipalKey` validates the shape and a
  /// malformed key answers a boundary error instead of throwing.
  ZorphyBoundaryResult<Object> decodeKey(Object keyText);

  /// Whether [jsonPointer] addresses a field of this entity.
  bool canResolve(String jsonPointer);

  /// Whether [entity] is an instance of this adapter's registered `T`.
  ///
  /// The resolver holds adapters erased over the entity base, so a value that
  /// came from the untyped preview overlay must be checked here before it is
  /// handed to a `T`-typed operation.
  bool accepts(ZorphyEntityBase<Object?> entity);

  /// Reads the field at [jsonPointer] out of [entity].
  Object? select(T entity, String jsonPointer);

  /// Watches the query described by wire maps.
  ZfaWatch<List<T>> watchQuery(
    ZfaStore store,
    Map<String, dynamic>? where,
    List<Map<String, dynamic>> sorts,
  );
}

final class _ZfaBindingType<T extends ZorphyEntityBase<Object?>>
    implements ZfaBindingType<T> {
  _ZfaBindingType(this._descriptor, this._resolvePath);

  final ZorphyEntityDescriptor<T> _descriptor;
  final ZfaPathResolver<T>? _resolvePath;

  @override
  String get typeName => _descriptor.typeName;

  @override
  ZfaDocument<T> document(ZfaStore store, Object key) =>
      store.document<T>(_descriptor, key);

  @override
  ZorphyBoundaryResult<Object> decodeKey(Object keyText) {
    final wire = keyText is Map<String, Object?>
        ? keyText
        : <String, Object?>{_descriptor.zfaPrincipalKeyField.name: keyText};
    return zfaDecodePrincipalKey(_descriptor, wire);
  }

  @override
  bool canResolve(String jsonPointer) => _lens(jsonPointer) != null;

  @override
  bool accepts(ZorphyEntityBase<Object?> entity) => entity is T;

  @override
  Object? select(T entity, String jsonPointer) =>
      _lens(jsonPointer)!.get(entity);

  @override
  ZfaWatch<List<T>> watchQuery(
    ZfaStore store,
    Map<String, dynamic>? where,
    List<Map<String, dynamic>> sorts,
  ) {
    // ZorphyFilter.fromWire casts with `as String?` / `as Map`, so a
    // structurally wrong wire escapes as a TypeError. Validate the shape
    // first and let the documented FormatException be the only failure the
    // decode can raise: a bad wire is a diagnostic, not a caught error.
    if (where != null) _validateFilterWire(where);
    final filter = where == null
        ? null
        : ZorphyFilter.fromWire<T>(where, _queryField);
    final sortSpecs = <ZorphySort<T>>[
      for (final sort in sorts) ZorphySort.fromWire<T>(sort, _queryField),
    ];
    final query = ZfaQuery<T>(
      store,
      _descriptor,
      filter: filter,
      sorts: sortSpecs,
    );
    return store.watchQuery<T>(query);
  }

  ZorphyLens<T, Object?>? _lens(String jsonPointer) {
    // The empty pointer addresses the whole entity. It is short-circuited
    // BEFORE the generated resolver: that switch-table starts with
    // `pointer.indexOf('/', 1)`, and `String.indexOf` throws `RangeError`
    // when `startIndex > length`, so `resolvePath('')` crashes instead of
    // answering the identity.
    if (jsonPointer.isEmpty) {
      return ZorphyLens<T, Object?>(
        path: '',
        get: (root) => root,
        set: (root, _) => root,
      );
    }
    final resolver = _resolvePath;
    if (resolver != null) return resolver(jsonPointer);
    final field = _descriptor.fieldByPath(jsonPointer);
    final get = field?.getValue;
    if (field == null || get == null) return null;
    final set = field.setValue;
    return ZorphyLens<T, Object?>(
      path: jsonPointer,
      get: get,
      set: set ?? (entity, _) => entity,
    );
  }

  /// Checks the wire shape [ZorphyFilter.fromWire] assumes, so its casts
  /// never fail with a [TypeError].
  ///
  /// The decode documents [FormatException] for a bad wire; every shape it
  /// would instead cast blindly (`op` / `field` text, a nested filter map, the
  /// `and`/`or` filter list) is rejected here with that same exception.
  static void _validateFilterWire(Map<String, dynamic> wire) {
    final op = wire['op'];
    if (op != null && op is! String) {
      throw FormatException(
        'Invalid ZorphyFilter wire (op must be text): $wire',
      );
    }
    final field = wire['field'];
    if (field != null && field is! String) {
      throw FormatException(
        'Invalid ZorphyFilter wire (field must be text): $wire',
      );
    }
    switch (op) {
      case 'nested':
      case 'not':
        final filter = wire['filter'];
        if (filter is! Map<String, dynamic>) {
          throw FormatException(
            'Invalid ZorphyFilter wire (filter must be a map): $wire',
          );
        }
        _validateFilterWire(filter);
      case 'and':
      case 'or':
        final filters = wire['filters'];
        if (filters is! List) {
          throw FormatException(
            'Invalid ZorphyFilter wire (filters must be a list): $wire',
          );
        }
        for (final entry in filters) {
          if (entry is! Map<String, dynamic>) {
            throw FormatException(
              'Invalid ZorphyFilter wire (every filter must be a map): $wire',
            );
          }
          _validateFilterWire(entry);
        }
    }
  }

  ZorphyField<T, Object?>? _queryField(String pointer) {
    final field = _descriptor.fieldByPath(pointer);
    final get = field?.getValue;
    if (field == null || get == null) return null;
    final set = field.setValue;
    return ZorphyField<T, Object?>(
      name: field.name,
      jsonKey: field.name,
      pointer: pointer.startsWith('/') ? pointer : '/${field.name}',
      get: get,
      set: set ?? (entity, _) => entity,
    );
  }
}

/// Turns binding URIs into [ZfaBoundSignal]s over a [ZfaStore] and the host's
/// domain state.
///
/// Nothing here reflects: entity types are registered explicitly with
/// [registerType], and field access comes from generated descriptors or
/// generated `resolvePath` switch-tables. The resolver owns the reactive
/// island of every binding it mints through [owner].
final class ZfaBindingResolver {
  /// Creates a resolver scoped to [owner].
  ZfaBindingResolver({
    required this.owner,
    ZfaStore? store,
    ZfaDomainState? domainState,
  }) : _store = store,
       _domainState = domainState;

  /// The object every minted signal and effect is scoped to.
  final Object owner;

  final ZfaStore? _store;
  final ZfaDomainState? _domainState;
  final Map<String, ZfaBindingType<ZorphyEntityBase<Object?>>> _types =
      <String, ZfaBindingType<ZorphyEntityBase<Object?>>>{};

  /// One document per `(typeName, principal key)`, reused across bindings.
  ///
  /// [ZfaDocument] registers a [ZfaComputed] in the store's island and has no
  /// dispose, so minting one per bind would accumulate a computed and its
  /// subscriptions per bind (one per list row). The resolver owns its
  /// documents for its own lifetime instead.
  final Map<(String, Object), ZfaDocument<ZorphyEntityBase<Object?>>>
  _documents = <(String, Object), ZfaDocument<ZorphyEntityBase<Object?>>>{};

  /// Optimistic overlays, one signal per principal key. A bound entity reads
  /// its preview instead of the stored document until the overlay is cleared.
  ///
  /// A signal per key (rather than one map signal) keeps a preview change
  /// scoped to the bindings of that key: with one map signal every store
  /// binding re-ran whenever any preview changed. Keys keep their signal after
  /// a clear (holding `null`) so an effect's subscription stays stable.
  final Map<Object, ZfaSignal<ZorphyEntityBase<Object?>?>> _preview =
      <Object, ZfaSignal<ZorphyEntityBase<Object?>?>>{};

  ZfaSignal<ZorphyEntityBase<Object?>?> _previewFor(Object principalKey) =>
      _preview.putIfAbsent(
        principalKey,
        () => ZfaSignal<ZorphyEntityBase<Object?>?>(owner, null),
      );

  ZfaDocument<ZorphyEntityBase<Object?>> _documentFor(
    ZfaBindingType<ZorphyEntityBase<Object?>> type,
    ZfaStore store,
    Object key,
  ) => _documents.putIfAbsent(
    (type.typeName, key),
    () => type.document(store, key),
  );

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
    _preview[principalKey]?.value = null;
  }

  /// Parsed URIs, one entry per distinct raw text.
  ///
  /// A leaf rebuild re-binds the same URI, so parsing it again on every bind
  /// is pure waste; the parsed value is immutable and safe to share. The
  /// cache lives with the resolver, so it dies with the binding island.
  final Map<String, ZfaBindingUri> _parsedUris = <String, ZfaBindingUri>{};

  /// Parses and resolves [raw].
  ZfaBoundSignal bind(String raw) => bindUri(
    _parsedUris.putIfAbsent(raw, () => ZfaBindingUri.parse(raw)),
  );

  /// Resolves an already-parsed [uri].
  ZfaBoundSignal bindUri(ZfaBindingUri uri) => switch (uri) {
    ZfaStoreBindingUri() => _bindStore(uri),
    ZfaStoreQueryBindingUri() => _bindStoreQuery(uri),
    ZfaDomainBindingUri() => _bindDomain(uri),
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
    return type.decodeKey(uri.principalKey).fold((principalKey) {
      final document = _documentFor(type, store, principalKey);
      return _mint(uri, () {
        final preview = _previewFor(principalKey).value;
        // The overlay is keyed by principal key alone, so a preview of another
        // entity type sharing the key must never reach the erased `select`,
        // whose covariant `T` would throw a TypeError out of the effect.
        final entity = preview != null && type.accepts(preview)
            ? preview
            : document.value;
        if (entity == null) {
          return ZfaBindingDiagnostic(
            fault: ZfaBindingFault.missingDocument,
            binding: uri.raw,
            message: 'no ${uri.entityType} stored under "$principalKey"',
          );
        }
        return type.select(entity, uri.jsonPointer);
      });
    }, (error) => _invalidKey(uri, error));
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
