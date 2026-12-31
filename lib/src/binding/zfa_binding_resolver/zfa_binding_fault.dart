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
