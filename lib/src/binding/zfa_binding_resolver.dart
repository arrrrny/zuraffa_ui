import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ui/src/utils/json_pointer.dart';

/// The kinds of boundary fault a binding can resolve to.
enum ZfaBindingFault {
  /// The URI's scheme is not one of `store:`, `store-query:`, `ui:`,
  /// `domain:` or `local:`.
  unknownScheme,

  /// The URI is well-formed but this resolver does not resolve its scheme
  /// (`ui:` bindings resolve through `ZfaUiStateBinder`).
  unsupportedScheme,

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

  /// The ordered identity of [entity], read through the descriptor.
  Object principalKeyOf(T entity);

  /// A canonical, stable digest of [entity]'s identity.
  ///
  /// Unlike [principalKeyOf] on a composite identity (a fresh map on every
  /// call), the digest compares by value across emissions, so it is the
  /// identity a widget key or a document cache can use.
  String keyDigestOf(T entity);

  /// The wire form of [entity], the row map a collection template scopes as
  /// `${item.*}`.
  Map<String, Object?> toWire(T entity);

  /// Watches the query described by wire maps.
  ZfaWatch<List<T>> watchQuery(
    ZfaStore store,
    Map<String, Object?>? where,
    List<Map<String, Object?>> sorts,
  );
}

/// Optional capability of a [ZfaBindingType]: decode a URI's principal-key
/// segment into the typed key its entity is stored under.
///
/// It is a separate interface so adding it never breaks an external
/// implementer of [ZfaBindingType]; a type without it keeps the historical
/// behaviour and is addressed by the parsed key value as-is.
abstract interface class ZfaKeyDecoding {
  /// Decodes a URI's principal-key segment into the typed key the entity is
  /// stored under, through the entity descriptor.
  ///
  /// The segment is already JSON-typed by [ZfaBindingUri.parse]; a scalar is
  /// wrapped under the descriptor's key field and a composite components map
  /// is passed through, so `zfaDecodePrincipalKey` validates the shape and a
  /// malformed key answers a boundary error instead of throwing.
  ZorphyBoundaryResult<Object> decodeKey(Object keyText);
}

/// Forwards [ZfaBindingType.toWire] to the generated codec of the entity
/// descriptor a binding type is built over.
///
/// A binding type is an adapter, not a wire/persistence type: it owns no wire
/// shape. Keeping the forwarding here leaves the codec where it belongs (the
/// descriptor's generated Zorphy archetype) and the concrete binding class
/// free of a hand-written codec.
mixin _ZfaBindingWire<T extends ZorphyEntityBase<Object?>> {
  /// The generated descriptor this binding type addresses.
  ZorphyEntityDescriptor<T> get _descriptor;

  /// Encodes [entity] through the descriptor's generated wire codec.
  Map<String, Object?> toWire(T entity) => _descriptor.toWire(entity);
}

final class _ZfaBindingType<T extends ZorphyEntityBase<Object?>>
    with _ZfaBindingWire<T>
    implements ZfaBindingType<T>, ZfaKeyDecoding {
  _ZfaBindingType(this._descriptor, this._resolvePath);

  @override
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
    // This layer works at `ZorphyEntityBase<Object?>`, so the key type is
    // erased to `Object?` (the bound zuraffa_core#285 widened to accept a
    // nullable principal key). The descriptor validates the shape; this
    // layer owns only the non-null requirement below, because a null key
    // cannot address a document.
    final decoded = zfaDecodePrincipalKey<T, Object?>(_descriptor, wire);
    if (decoded is BoundaryOk<Object?>) {
      final value = decoded.value;
      if (value == null) {
        return BoundaryErr<Object>(
          targetType: _descriptor.typeName,
          violations: <FieldViolation>[
            FieldViolation(
              path: '',
              expected: 'a non-null principal key',
              actual: ZorphyPatchWire.describe(wire),
            ),
          ],
        );
      }
      // A COMPOSITE decode answers the key record, which the store cannot
      // re-encode (`zfaEncodePrincipalKey` refuses a record): the components
      // map it decoded from is the addressable identity, exactly as
      // zuraffa_core documents for a caller that must re-encode. A scalar
      // identity answers the typed value.
      if (_descriptor.principalKeyFields.length == 1) {
        return BoundaryOk<Object>(value);
      }
      final components = wire.length == 1 ? wire['@key'] : null;
      return BoundaryOk<Object>(
        components is Map<String, Object?> ? components : wire,
      );
    }
    final error = decoded as BoundaryErr<Object?>;
    return BoundaryErr<Object>(
      targetType: error.targetType,
      violations: error.violations,
    );
  }

  @override
  bool canResolve(String jsonPointer) => _lens(jsonPointer) != null;

  @override
  bool accepts(ZorphyEntityBase<Object?> entity) => entity is T;

  @override
  Object? select(T entity, String jsonPointer) =>
      _lens(jsonPointer)!.get(entity);

  @override
  Object principalKeyOf(T entity) => _descriptor.zfaPrincipalKeyOf(entity);

  @override
  String keyDigestOf(T entity) => _descriptor.keyDigest(entity);

  @override
  ZfaWatch<List<T>> watchQuery(
    ZfaStore store,
    Map<String, Object?>? where,
    List<Map<String, Object?>> sorts,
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
  static void _validateFilterWire(Map<String, Object?> wire) {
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
        if (filter is! Map<String, Object?>) {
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
          if (entry is! Map<String, Object?>) {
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
