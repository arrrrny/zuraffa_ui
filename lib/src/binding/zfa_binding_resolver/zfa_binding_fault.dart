part of '../zfa_binding_resolver.dart';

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

/// A value pair for the [ _sameValue ] open-set: identity on both slots, so
/// re-entering the SAME two object instances is a cycle, while two distinct
/// but equal instances are not.
@immutable
class _ValuePair {
  const _ValuePair(this.a, this.b);

  final Object? a;
  final Object? b;

  @override
  bool operator ==(Object other) =>
      other is _ValuePair && identical(a, other.a) && identical(b, other.b);

  @override
  int get hashCode => Object.hash(identityHashCode(a), identityHashCode(b));
}

/// One entry on the [ _sameValue ] work stack: a pair to compare, or the
/// closing marker that drops a container's pair from the open set once its
/// children have been processed.
class _ValueItem {
  _ValueItem(this.a, this.b, this.closing);

  final Object? a;
  final Object? b;

  /// True when this item closes the container pair (a, b) rather than being
  /// one more pair to compare.
  final bool closing;
}

/// Structural equality for bound values: two diagnostics with the same fault
/// are the same value, and two lists/maps are the same value when their
/// elements/entries are, so a recompute that changes nothing does not notify.
///
/// The list/map case matters: `ZfaStore.watchQuery` mints a fresh
/// `List.unmodifiable` on every recompute, so two equal query results are
/// never `==` and identity comparison would notify on every mutation of the
/// type. `Map`s now compare by content too, so an equal Map copy no longer
/// notifies.
///
/// The walk is iterative over an explicit stack, so a deeply nested value
/// cannot overflow the stack, and an open-set keyed by value identity
/// terminates cycles (a re-entered pair is a cycle and the structures agree
/// there). Scalars and diagnostics keep their previous comparison.
bool _sameValue(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is ZfaBindingDiagnostic && b is ZfaBindingDiagnostic) {
    return a.fault == b.fault &&
        a.binding == b.binding &&
        a.message == b.message;
  }
  final open = <_ValuePair>{};
  final stack = <_ValueItem>[_ValueItem(a, b, false)];
  while (stack.isNotEmpty) {
    final item = stack.last;
    if (item.closing) {
      open.remove(_ValuePair(item.a, item.b));
      stack.removeLast();
      continue;
    }
    final x = item.a;
    final y = item.b;
    if (identical(x, y)) {
      stack.removeLast();
      continue;
    }
    if (x is ZfaBindingDiagnostic && y is ZfaBindingDiagnostic) {
      if (x.fault == y.fault &&
          x.binding == y.binding &&
          x.message == y.message) {
        stack.removeLast();
        continue;
      }
      return false;
    }
    if (x is List && y is List) {
      if (x.length != y.length) return false;
      _pushContainer(stack, open, x, y, [
        for (var i = 0; i < x.length; i++) _ValueItem(x[i], y[i], false),
      ]);
    } else if (x is Map && y is Map) {
      if (x.length != y.length) return false;
      if (x.keys.any((k) => !y.containsKey(k))) return false;
      _pushContainer(stack, open, x, y, [
        for (final k in x.keys) _ValueItem(x[k], y[k], false),
      ]);
    } else if (x is List || x is Map || y is List || y is Map) {
      return false; // a container against a non-container, or List vs Map
    } else {
      if (x != y) return false;
      stack.removeLast();
      continue;
    }
  }
  return true;
}

/// Pushes a container pair [x]/[y] and its pre-built [children] onto [stack],
/// marking the pair open and, on a re-entry (cycle), dropping it as equal.
/// The closing marker removes the pair from [open] once all children run.
void _pushContainer(
  List<_ValueItem> stack,
  Set<_ValuePair> open,
  Object? x,
  Object? y,
  List<_ValueItem> children,
) {
  final key = _ValuePair(x, y);
  if (!open.add(key)) {
    // A re-entered container is a cycle; treat it as equal and drop it.
    stack.removeLast();
    return;
  }
  stack.removeLast();
  stack.add(_ValueItem(x, y, true)); // close marker, below the children
  children.reversed.forEach(stack.add);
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
  /// never fail with a [TypeError], and bounds the walk so a crafted
  /// `store-query:` wire cannot overflow the stack.
  ///
  /// The walk is iterative (explicit stack, no recursion) and caps depth and
  /// node count; both throw the documented [FormatException], which
  /// `_bindStoreQuery` maps to an `invalidQuery` diagnostic. Rejections match
  /// the old per-node shape checks exactly; the caps only bound the work.
  static void _validateFilterWire(Map<String, Object?> wire) {
    const maxDepth = 64;
    const maxNodes = 2000;
    final nodes = [wire];
    final depths = [1];
    var count = 1;
    while (nodes.isNotEmpty) {
      final node = nodes.last;
      final depth = depths.last;
      nodes.removeLast();
      depths.removeLast();
      if (depth > maxDepth) {
        throw FormatException(
          'ZorphyFilter wire is nested too deeply (max depth $maxDepth, '
          'reached depth $depth)',
        );
      }
      final op = node['op'];
      if (op != null && op is! String) {
        throw FormatException(
          'Invalid ZorphyFilter wire (op must be text) at depth $depth',
        );
      }
      final field = node['field'];
      if (field != null && field is! String) {
        throw FormatException(
          'Invalid ZorphyFilter wire (field must be text) at depth $depth',
        );
      }
      switch (op) {
        case 'nested':
        case 'not':
          final filter = node['filter'];
          if (filter is! Map<String, Object?>) {
            throw FormatException(
              'Invalid ZorphyFilter wire (filter must be a map) at depth '
              '$depth',
            );
          }
          if (++count > maxNodes) {
            throw const FormatException(
              'ZorphyFilter wire is too large (max nodes $maxNodes)',
            );
          }
          nodes.add(filter);
          depths.add(depth + 1);
        case 'and':
        case 'or':
          final filters = node['filters'];
          if (filters is! List) {
            throw FormatException(
              'Invalid ZorphyFilter wire (filters must be a list) at depth '
              '$depth',
            );
          }
          for (final entry in filters) {
            if (entry is! Map<String, Object?>) {
              throw FormatException(
                'Invalid ZorphyFilter wire (every filter must be a map) at '
                'depth $depth',
              );
            }
            if (++count > maxNodes) {
              throw const FormatException(
                'ZorphyFilter wire is too large (max nodes $maxNodes)',
              );
            }
            nodes.add(entry);
            depths.add(depth + 1);
          }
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
