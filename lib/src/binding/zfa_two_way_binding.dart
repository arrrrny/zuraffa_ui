/// Two-way bindings between a UI-state slice and a text input.
///
/// A [ZfaTwoWayBinding] pairs one [ZorphyLens] (a typed, JSON-Pointer-addressed
/// field accessor over an immutable state root) with a [ZfaSignal] holding that
/// root. Reading goes through [ZorphyLens.get]; writing goes through
/// [ZorphyLens.set] and is handed to the host's patch function (the v8
/// `ZfaController.patchUiState` seam), so the state is replaced immutably and
/// every sibling field of the root is preserved.
///
/// [ZfaTwoWayTextEditingController] adapts a binding to a `TextField`: local
/// edits are coerced and written back, while remote patches are applied
/// without moving the caret or dropping an in-flight IME composition.
library;

import 'package:flutter/widgets.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';

/// A parsed `ui:<jsonPointer>` binding.
///
/// The pointer is an RFC 6901 JSON Pointer into the UI-state root, e.g.
/// `ui:/editDraft/price`. Parsing never throws through [tryParse]: anything
/// that is not a well-formed `ui:` binding answers `null`.
@immutable
final class ZfaUiPointer {
  const ZfaUiPointer._(this.raw, this.pointer);

  /// The binding as written, e.g. `ui:/editDraft/price`.
  final String raw;

  /// The normalized pointer, e.g. `/editDraft/price`.
  ///
  /// An empty pointer addresses the state root.
  final String pointer;

  /// The pointer's reference tokens, RFC 6901 unescaped.
  List<String> get segments => pointer.isEmpty
      ? const <String>[]
      : pointer.split('/').skip(1).map(_unescape).toList(growable: false);

  /// Parses [raw], or returns `null` when it is not a `ui:<jsonPointer>`.
  ///
  /// Delegates to [ZfaBindingUri.parse], the single strict parser for the
  /// binding grammar, so the two-way binder and the boundary validator can
  /// never disagree about what a `ui:` pointer is.
  static ZfaUiPointer? tryParse(String raw) {
    final uri = ZfaBindingUri.parse(raw);
    if (uri is! ZfaUiBindingUri) return null;
    return ZfaUiPointer._(raw, uri.jsonPointer);
  }

  /// Parses [raw], throwing a [FormatException] when it is not a `ui:` binding.
  static ZfaUiPointer parse(String raw) {
    final parsed = tryParse(raw);
    if (parsed == null) {
      throw FormatException('not a ui:<jsonPointer> binding', raw);
    }
    return parsed;
  }

  static String _unescape(String token) =>
      token.replaceAll('~1', '/').replaceAll('~0', '~');

  @override
  bool operator ==(Object other) =>
      other is ZfaUiPointer && other.pointer == pointer;

  @override
  int get hashCode => pointer.hashCode;

  @override
  String toString() => raw;
}

/// The outcome of coercing a text field's text into a binding's value type.
sealed class ZfaCoercionResult<V> {
  const ZfaCoercionResult();
}

/// A [ZfaCoercionResult] carrying the parsed value.
final class ZfaCoerced<V> extends ZfaCoercionResult<V> {
  const ZfaCoerced(this.value);

  /// The parsed value.
  final V value;
}

/// A [ZfaCoercionResult] carrying a human-readable validation message.
final class ZfaCoercionFailure<V> extends ZfaCoercionResult<V> {
  const ZfaCoercionFailure(this.message);

  /// Why the text is not a [V].
  final String message;
}

/// Typed text-to-value conversion for one input node.
abstract interface class ZfaInputCoercion<V> {
  /// The `valueType` wire name this coercion answers to.
  String get wireName;

  /// Parses [text], or explains why it is not a [V].
  ZfaCoercionResult<V> parse(String text);

  /// Renders [value] as text.
  String format(V value);

  /// The coercion registered for [wireName], when one exists and produces a
  /// [V].
  static ZfaInputCoercion<V>? fromWireName<V>(String wireName) {
    final coercion = switch (wireName) {
      'string' => const ZfaStringCoercion(),
      'double' => const ZfaDoubleCoercion(),
      'int' => const ZfaIntCoercion(),
      'bool' => const ZfaBoolCoercion(),
      'dateTime' => const ZfaDateTimeCoercion(),
      _ => null,
    };
    return coercion is ZfaInputCoercion<V> ? coercion : null;
  }
}

/// [ZfaInputCoercion] for `String`: the text is the value.
final class ZfaStringCoercion implements ZfaInputCoercion<String> {
  const ZfaStringCoercion();

  @override
  String get wireName => 'string';

  @override
  ZfaCoercionResult<String> parse(String text) => ZfaCoerced(text);

  @override
  String format(String value) => value;
}

/// [ZfaInputCoercion] for `double`.
final class ZfaDoubleCoercion implements ZfaInputCoercion<double> {
  const ZfaDoubleCoercion();

  @override
  String get wireName => 'double';

  @override
  ZfaCoercionResult<double> parse(String text) {
    final value = double.tryParse(text.trim());
    if (value == null) {
      return const ZfaCoercionFailure('Enter a number, e.g. 49.90');
    }
    if (!value.isFinite) {
      return const ZfaCoercionFailure('Enter a finite number');
    }
    return ZfaCoerced(value);
  }

  @override
  String format(double value) => value.toString();
}

/// [ZfaInputCoercion] for `int`.
final class ZfaIntCoercion implements ZfaInputCoercion<int> {
  const ZfaIntCoercion();

  @override
  String get wireName => 'int';

  @override
  ZfaCoercionResult<int> parse(String text) {
    final value = int.tryParse(text.trim());
    return value == null
        ? const ZfaCoercionFailure('Enter a whole number')
        : ZfaCoerced(value);
  }

  @override
  String format(int value) => value.toString();
}

/// [ZfaInputCoercion] for `bool`: `true`/`false` in any case, or `1`/`0`.
final class ZfaBoolCoercion implements ZfaInputCoercion<bool> {
  const ZfaBoolCoercion();

  @override
  String get wireName => 'bool';

  @override
  ZfaCoercionResult<bool> parse(String text) =>
      switch (text.trim().toLowerCase()) {
        'true' || '1' => const ZfaCoerced(true),
        'false' || '0' => const ZfaCoerced(false),
        _ => const ZfaCoercionFailure('Enter true or false'),
      };

  @override
  String format(bool value) => value.toString();
}

/// [ZfaInputCoercion] for `DateTime`, read and written as ISO-8601.
final class ZfaDateTimeCoercion implements ZfaInputCoercion<DateTime> {
  const ZfaDateTimeCoercion();

  @override
  String get wireName => 'dateTime';

  @override
  ZfaCoercionResult<DateTime> parse(String text) {
    final value = DateTime.tryParse(text.trim());
    return value == null
        ? const ZfaCoercionFailure(
            'Enter an ISO-8601 date, e.g. 2026-12-10T20:30:00Z',
          )
        : ZfaCoerced(value);
  }

  @override
  String format(DateTime value) => value.toIso8601String();
}

/// The outcome of writing one value through a [ZfaTwoWayBinding].
sealed class ZfaWriteResult<S, V> {
  const ZfaWriteResult();
}

/// The write was valid and reached the host's patch function.
final class ZfaWriteAccepted<S, V> extends ZfaWriteResult<S, V> {
  const ZfaWriteAccepted({
    required this.value,
    required this.root,
    required this.changed,
  });

  /// The value that was written.
  final V value;

  /// The state root the write produced.
  final S root;

  /// Whether the value differed from the current one (and was patched).
  final bool changed;
}

/// The text did not coerce to the binding's value type; nothing was written.
final class ZfaWriteRejected<S, V> extends ZfaWriteResult<S, V> {
  const ZfaWriteRejected({required this.text, required this.message});

  /// The rejected text, verbatim.
  final String text;

  /// Why [text] is not a valid value.
  final String message;
}

/// One typed two-way binding over an immutable UI-state root [S].
///
/// The binding is the lens half of the `ui:<jsonPointer>` contract: [lens]
/// addresses exactly one slice of [state], [coercion] converts the text an
/// input carries, and [patch] installs a new root (the v8
/// `ZfaController.patchUiState` seam). Nothing here reflects over the state
/// type, and no property map is built at render time.
final class ZfaTwoWayBinding<S, V> {
  /// Creates a binding that writes through [patch].
  ZfaTwoWayBinding({
    required this.pointer,
    required this.lens,
    required this.state,
    required this.coercion,
    required this.patch,
  });

  /// Creates a binding whose [patch] assigns [ZfaSignal.value] directly.
  factory ZfaTwoWayBinding.direct({
    required ZfaUiPointer pointer,
    required ZorphyLens<S, V> lens,
    required ZfaSignal<S> state,
    required ZfaInputCoercion<V> coercion,
  }) => ZfaTwoWayBinding<S, V>(
    pointer: pointer,
    lens: lens,
    state: state,
    coercion: coercion,
    patch: (next) => state.value = next,
  );

  /// The `ui:<jsonPointer>` this binding was declared for.
  final ZfaUiPointer pointer;

  /// The typed accessor for one slice of [state].
  final ZorphyLens<S, V> lens;

  /// The live UI-state root.
  final ZfaSignal<S> state;

  /// The text conversion for [V].
  final ZfaInputCoercion<V> coercion;

  /// Installs [root] as the new UI state.
  ///
  /// This is the host's patch seam. It must publish the root into [state]
  /// synchronously, so a preview computed over the signal sees the optimistic
  /// value while the user types.
  final void Function(S root) patch;

  int _revision = 0;

  /// How many accepted writes have been patched through this binding.
  int get revision => _revision;

  /// The current UI-state root.
  S get root => state.value;

  /// The current value of the bound slice.
  V get value => lens.get(root);

  /// The bound slice rendered as text.
  String get text => coercion.format(value);

  /// Writes [value] immutably through [lens] and [patch].
  ///
  /// Writing the value already held is a no-op: the patch is not called and
  /// [revision] does not advance, so re-typing an equivalent spelling never
  /// rebuilds a bound leaf nor moves its caret.
  ZfaWriteResult<S, V> write(V value) {
    if (value == lens.get(root)) {
      return ZfaWriteAccepted(value: value, root: root, changed: false);
    }
    final next = lens.set(root, value);
    patch(next);
    _revision++;
    return ZfaWriteAccepted(value: value, root: next, changed: true);
  }

  /// Coerces [text] then [write]s it, or reports the validation message.
  ZfaWriteResult<S, V> writeText(String text) {
    final parsed = coercion.parse(text);
    if (parsed is ZfaCoerced<V>) return write(parsed.value);
    return ZfaWriteRejected(
      text: text,
      message: (parsed as ZfaCoercionFailure<V>).message,
    );
  }
}

/// How a [ZfaTwoWayTextEditingController] resolves a remote edit that arrives
/// while the field holds uncommitted text.
enum ZfaConflictPolicy {
  /// Keep what the user typed; the remote value waits in `pendingExternal`.
  localWins,

  /// Replace the field text with the remote value immediately.
  remoteWins,
}

/// What [ZfaTwoWayTextEditingController.applyExternal] did with a patch.
enum ZfaExternalUpdate {
  /// The revision is not newer than one already applied.
  stale,

  /// The patch did not touch this binding's slice; text and caret are intact.
  unrelated,

  /// The patch's value replaced the field text.
  applied,

  /// The patch's value conflicts with in-progress text and was held back.
  deferred,
}

/// A [TextEditingController] that two-way binds one [ZfaTwoWayBinding].
///
/// Local edits are coerced on every change: a valid text is written through the
/// binding, an invalid one stays in the field with [validationError] set.
/// Remote patches are applied with [applyExternal], which preserves the caret
/// and never overwrites text the user is still editing (see [conflictPolicy]).
final class ZfaTwoWayTextEditingController<S, V> extends TextEditingController {
  /// Creates a controller seeded from [binding]'s current text.
  ZfaTwoWayTextEditingController({
    required this.binding,
    this.conflictPolicy = ZfaConflictPolicy.localWins,
  }) : super(text: binding.text) {
    _lastSeenValue = binding.value;
    _lastAcceptedText = text;
    addListener(_onLocalEdit);
  }

  /// The binding this field edits.
  final ZfaTwoWayBinding<S, V> binding;

  /// How a remote edit that conflicts with local text is resolved.
  final ZfaConflictPolicy conflictPolicy;

  late V _lastSeenValue;
  late String _lastAcceptedText;
  int _appliedRevision = 0;
  String? _validationError;
  V? _pendingExternal;
  bool _suppress = false;

  /// The last validation message, or `null` when the field text is valid.
  String? get validationError => _validationError;

  /// The last value this controller reconciled: an accepted local write or an
  /// applied external patch. When it equals the binding's current value the
  /// field already reflects it and an external re-apply would be redundant.
  V get lastReconciledValue => _lastSeenValue;

  /// Whether a remote value is waiting for [acceptExternal].
  bool get hasPendingExternal => _pendingExternal != null;

  /// The remote value held back by an in-progress local edit, when any.
  V? get pendingExternal => _pendingExternal;

  /// Applies the binding's current value as a remote patch stamped [revision].
  ///
  /// The caller has already installed the patch into [ZfaTwoWayBinding.state];
  /// this only reconciles the field. A patch that leaves the bound slice equal
  /// is [ZfaExternalUpdate.unrelated] and touches neither text nor selection.
  /// A patch that changes it while the user is editing (or composing) is held
  /// back as [pendingExternal] under [ZfaConflictPolicy.localWins], and applied
  /// at once under [ZfaConflictPolicy.remoteWins].
  ZfaExternalUpdate applyExternal({required int revision}) {
    if (revision <= _appliedRevision) return ZfaExternalUpdate.stale;
    _appliedRevision = revision;
    final next = binding.value;
    if (next == _lastSeenValue) {
      _pendingExternal = null;
      return ZfaExternalUpdate.unrelated;
    }
    final editing = value.text != _lastAcceptedText || value.composing.isValid;
    if (!editing) {
      _lastSeenValue = next;
      _replaceText(binding.coercion.format(next));
      _lastAcceptedText = text;
      _validationError = null;
      return ZfaExternalUpdate.applied;
    }
    _pendingExternal = next;
    if (conflictPolicy == ZfaConflictPolicy.remoteWins) {
      acceptExternal();
      return ZfaExternalUpdate.applied;
    }
    return ZfaExternalUpdate.deferred;
  }

  /// Applies the held-back remote value, dropping the local in-progress text.
  void acceptExternal() {
    final pending = _pendingExternal;
    if (pending == null) return;
    _pendingExternal = null;
    _lastSeenValue = pending;
    _replaceText(binding.coercion.format(pending), preserveComposing: false);
    _lastAcceptedText = text;
    _validationError = null;
  }

  @override
  void dispose() {
    removeListener(_onLocalEdit);
    super.dispose();
  }

  void _onLocalEdit() {
    if (_suppress) return;
    final current = value.text;
    if (current == _lastAcceptedText) {
      _validationError = null;
      return;
    }
    final parsed = binding.coercion.parse(current);
    if (parsed is ZfaCoerced<V>) _lastSeenValue = parsed.value;
    final result = binding.writeText(current);
    if (result is ZfaWriteAccepted<S, V>) {
      _lastSeenValue = result.value;
      _lastAcceptedText = current;
      _validationError = null;
    } else if (result is ZfaWriteRejected<S, V>) {
      _validationError = result.message;
    }
  }

  void _replaceText(String nextText, {bool preserveComposing = true}) {
    final current = value;
    final selection = _selectionFor(
      current.selection,
      current.text,
      nextText,
    );
    final composing = preserveComposing
        ? _composingFor(current.composing, nextText)
        : TextRange.empty;
    _suppress = true;
    value = TextEditingValue(
      text: nextText,
      selection: selection,
      composing: composing,
    );
    _suppress = false;
  }

  /// Keeps the caret where it was, clamped to the new text.
  ///
  /// A caret that sat at the end of the old text stays at the end of the new
  /// one, so a remote edit that grows the value does not strand it mid-text.
  TextSelection _selectionFor(
    TextSelection selection,
    String oldText,
    String newText,
  ) {
    if (!selection.isValid) {
      return TextSelection.collapsed(offset: newText.length);
    }
    if (selection.baseOffset == oldText.length &&
        selection.extentOffset == oldText.length) {
      return TextSelection.collapsed(
        offset: newText.length,
        affinity: selection.affinity,
      );
    }
    int clamp(int offset) => offset.clamp(0, newText.length);
    return TextSelection(
      baseOffset: clamp(selection.baseOffset),
      extentOffset: clamp(selection.extentOffset),
      affinity: selection.affinity,
      isDirectional: selection.isDirectional,
    );
  }

  TextRange _composingFor(TextRange composing, String newText) {
    if (!composing.isValid || composing.isCollapsed) return TextRange.empty;
    final end = composing.end.clamp(0, newText.length);
    final start = composing.start.clamp(0, end);
    return TextRange(start: start, end: end);
  }
}
