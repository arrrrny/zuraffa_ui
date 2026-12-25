part of 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';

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
