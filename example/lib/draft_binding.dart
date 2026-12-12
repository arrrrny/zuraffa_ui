// The draft editor's two-way binding, shared by the catalog page and its e2e
// harness so the two can never drift.
//
// The document's `initialLocalParams.draft` map is the ONE source of the draft
// values: both callers seed [DraftBinding] from it, coercing each registered
// pointer to the type its input declares.
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/zfa.dart';

/// Raised when a registered draft pointer addresses no field of the root.
///
/// [ZorphyLens.get] is typed `V Function(S)`, so a missing (or null) field can
/// never be returned as `V`; this names the pointer instead of letting a bare
/// `TypeError` surface from a cast.
final class DraftPointerError extends Error {
  /// Creates the error for [pointer], whose read produced [actual].
  DraftPointerError(this.pointer, this.actual);

  /// The `ui:` JSON pointer that failed to read.
  final String pointer;

  /// What the pointer actually resolved to.
  final Object? actual;

  @override
  String toString() =>
      'DraftPointerError: "$pointer" resolved to $actual, not a non-null '
      'draft value';
}

/// The catalog's draft state root plus the text bindings registered over it.
final class DraftBinding {
  /// Creates the draft root from [draft] (an `initialLocalParams.draft` map).
  ///
  /// Every value is coerced to the type its registered input declares, so a
  /// wire string such as `"39.90"` seeds the `double` pointer as `39.9`.
  /// [onDraftChanged] receives the new draft map after every accepted write.
  ///
  /// The write hook lives on the lens, not in a `ZfaEffect`: a store write made
  /// from inside an effect subscribes that effect to the store's revision
  /// signal (the store reads `_revision.value` while notifying, under the
  /// effect as the current observer), so the effect reschedules itself on its
  /// own write and never settles. See arrrrny/zuraffa#2420.
  DraftBinding({
    required Object owner,
    Map<String, Object?> draft = const <String, Object?>{},
    void Function(Map<String, Object?> draft)? onDraftChanged,
  }) : state = ZfaSignal<Map<String, Object?>>(owner, _seed(draft)),
       _onDraftChanged = onDraftChanged {
    _register<String>('/draft/name', const ZfaStringCoercion());
    _register<double>('/draft/price', const ZfaDoubleCoercion());
    _register<bool>('/draft/inStock', const ZfaBoolCoercion());
    _register<String>('/draft/category', const ZfaStringCoercion());
    _register<double>('/draft/rating', const ZfaDoubleCoercion());
    _register<String>('/draft/search', const ZfaStringCoercion());
  }

  /// The live UI-state root, shaped `{'draft': {...}}`.
  final ZfaSignal<Map<String, Object?>> state;

  /// The binder the renderer resolves every `ui:` pointer against.
  final ZfaUiStateBinder binder = ZfaUiStateBinder();

  final void Function(Map<String, Object?> draft)? _onDraftChanged;

  /// The current draft values, as the entity sync and the intents read them.
  Map<String, Object?> get draft =>
      state.value['draft'] as Map<String, Object?>? ??
      const <String, Object?>{};

  void _register<V>(String pointer, ZfaInputCoercion<V> coercion) {
    binder.register<Map<String, Object?>, V>(
      pointer: 'ui:$pointer',
      state: state,
      lens: draftLens<V>(
        pointer,
        onWrite: (root) {
          final draft = root['draft'];
          if (draft is Map<String, Object?>) _onDraftChanged?.call(draft);
        },
      ),
      coercion: coercion,
    );
  }

  static Map<String, Object?> _seed(Map<String, Object?> draft) {
    return <String, Object?>{
      'draft': <String, Object?>{
        'name': _asString(draft['name']),
        'price': _asDouble(draft['price']),
        'inStock': _asBool(draft['inStock']),
        'category': _asString(draft['category']),
        'rating': _asDouble(draft['rating']),
        'search': _asString(draft['search']),
      },
    };
  }

  static String _asString(Object? value) => value == null ? '' : '$value';

  static double _asDouble(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text.trim()) ?? 0,
    _ => 0,
  };

  static bool _asBool(Object? value) => switch (value) {
    final bool flag => flag,
    final String text => text.trim().toLowerCase() == 'true',
    _ => false,
  };
}

/// A typed lens for one `ui:` draft pointer with a guarded read.
///
/// [onWrite] receives the new state root after a successful write, outside any
/// reactive observer, so a host can mirror the draft into another store.
ZorphyLens<Map<String, Object?>, V> draftLens<V>(
  String pointer, {
  void Function(Map<String, Object?> root)? onWrite,
}) {
  final tokens = pointer.split('/').where((token) => token.isNotEmpty).toList();
  return ZorphyLens<Map<String, Object?>, V>(
    path: pointer,
    get: (root) {
      final value = readDraft(root, tokens);
      if (value is! V) throw DraftPointerError(pointer, value);
      return value;
    },
    set: (root, value) {
      final next = writeDraft(root, tokens, value);
      onWrite?.call(next);
      return next;
    },
  );
}

/// Reads [tokens] from [current], or `null` when the path is absent.
Object? readDraft(Object? current, List<String> tokens) {
  var resolved = current;
  for (final token in tokens) {
    if (resolved is! Map) return null;
    resolved = resolved[token];
  }
  return resolved;
}

/// Immutably writes [value] at [tokens] under [root], preserving siblings.
Map<String, Object?> writeDraft(
  Map<String, Object?> root,
  List<String> tokens,
  Object? value,
) {
  final next = Map<String, Object?>.of(root);
  if (tokens.length == 1) {
    next[tokens.single] = value;
    return next;
  }
  final child = next[tokens.first];
  next[tokens.first] = writeDraft(
    child is Map<String, Object?> ? child : <String, Object?>{},
    tokens.sublist(1),
    value,
  );
  return next;
}
