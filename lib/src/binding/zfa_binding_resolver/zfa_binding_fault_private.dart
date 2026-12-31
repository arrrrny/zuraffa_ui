part of '../zfa_binding_resolver.dart';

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
