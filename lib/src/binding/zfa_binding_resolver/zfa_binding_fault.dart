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
