/// The host seam that turns `ui:<jsonPointer>` bindings into two-way lenses.
///
/// An interactive node names its value by pointer only (`ui:/editDraft/price`),
/// never by a lens: the node is wire data and a lens is typed code. The host
/// registers the lens for each pointer it exposes, and the renderer resolves
/// the pointer against this registry. Every registration is a
/// [ZfaTwoWayBinding] over the host's UI-state root, so a read goes through
/// [ZorphyLens.get] and a write goes through [ZorphyLens.set] plus the root
/// signal's patch.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';

/// The outcome of writing text through a [ZfaUiStateBinding].
sealed class ZfaUiWriteResult {
  const ZfaUiWriteResult();
}

/// The text coerced to the binding's value type and was written.
final class ZfaUiWriteAccepted extends ZfaUiWriteResult {
  /// Creates an accepted result; [changed] is false when the text spelled the
  /// value already held (nothing was patched).
  const ZfaUiWriteAccepted({required this.changed});

  /// Whether the write actually changed the bound slice.
  final bool changed;
}

/// The text did not coerce to the binding's value type; nothing was written.
final class ZfaUiWriteRejected extends ZfaUiWriteResult {
  /// Creates a rejected result carrying the validation message.
  const ZfaUiWriteRejected(this.message);

  /// The human-readable validation message.
  final String message;
}

/// One registered `ui:<jsonPointer>` binding, erased over its state and value
/// types so a wire-driven renderer can hold it.
///
/// The erased surface is deliberately read/write/text only: the typed lens and
/// coercion stay inside the closure that [ZfaUiStateBinder.register] created.
final class ZfaUiStateBinding {
  ZfaUiStateBinding._({
    required this.pointer,
    required Object? Function() read,
    required String Function() text,
    required int Function() revision,
    required String Function(Object? value) format,
    required ZfaUiWriteResult Function(String text) writeText,
  }) : _read = read,
       _text = text,
       _revision = revision,
       _format = format,
       _writeText = writeText;

  /// The normalized pointer, e.g. `/editDraft/price`.
  final String pointer;

  final Object? Function() _read;
  final String Function() _text;
  final int Function() _revision;
  final String Function(Object? value) _format;
  final ZfaUiWriteResult Function(String text) _writeText;

  /// The current value of the bound slice.
  ///
  /// Reading it inside a `ZfaComputed` or `ZfaEffect` subscribes that node to
  /// the UI-state root, so a write to any field of the root recomputes it.
  Object? get value => _read();

  /// The current value rendered as text.
  String get text => _text();

  /// How many accepted writes have been patched through this binding.
  int get revision => _revision();

  /// Renders [value] as text, or `''` when it is not this binding's type.
  String format(Object? value) => _format(value);

  /// Coerces [text] and writes it through the lens, or reports why not.
  ZfaUiWriteResult writeText(String text) => _writeText(text);
}

/// Registers the typed lenses an interactive node's `ui:` pointer resolves to.
///
/// The registry holds no state root of its own: each `register` call is the
/// host's statement that `pointer` addresses `lens` inside `state`, and writes
/// patch that same `state` signal. An unregistered pointer is a null binding:
/// the node renders read-only from its static props instead of failing.
final class ZfaUiStateBinder {
  /// Creates an empty binder.
  ZfaUiStateBinder();

  final Map<String, ZfaUiStateBinding> _bindings =
      <String, ZfaUiStateBinding>{};

  /// The registered pointers, normalized and in registration order.
  Iterable<String> get pointers => _bindings.keys;

  /// Registers [lens] for [pointer] over [state], coercing text through
  /// [coercion].
  ///
  /// Replaces any previous registration for the same pointer. Throws an
  /// [ArgumentError] when [pointer] is not a `ui:<jsonPointer>` binding.
  void register<S, V>({
    required String pointer,
    required ZfaSignal<S> state,
    required ZorphyLens<S, V> lens,
    required ZfaInputCoercion<V> coercion,
  }) {
    final parsed = ZfaUiPointer.tryParse(pointer);
    if (parsed == null) {
      throw ArgumentError.value(
        pointer,
        'pointer',
        'not a ui:<jsonPointer> binding',
      );
    }
    final binding = ZfaTwoWayBinding<S, V>.direct(
      pointer: parsed,
      lens: lens,
      state: state,
      coercion: coercion,
    );
    _bindings[parsed.pointer] = ZfaUiStateBinding._(
      pointer: parsed.pointer,
      read: () => binding.value,
      text: () => binding.text,
      revision: () => binding.revision,
      format: (value) => value is V ? coercion.format(value) : '',
      writeText: (text) => switch (binding.writeText(text)) {
        ZfaWriteAccepted<S, V>(:final changed) => ZfaUiWriteAccepted(
          changed: changed,
        ),
        ZfaWriteRejected<S, V>(:final message) => ZfaUiWriteRejected(message),
      },
    );
  }

  /// The binding registered for [pointer], or `null` when none is.
  ZfaUiStateBinding? binding(String pointer) {
    final parsed = ZfaUiPointer.tryParse(pointer);
    return _bindings[parsed?.pointer ?? pointer];
  }

  /// The current value at [pointer], or `null` when it is not registered.
  Object? read(String pointer) => binding(pointer)?.value;

  /// Every registered pointer's current value as one nested map.
  ///
  /// The shape is what an action context's `ui` namespace addresses with
  /// JSON pointers, so an intent template can interpolate
  /// `${ui:/editDraft/price}` from the same bindings the form edits.
  Map<String, Object?> snapshot() {
    final root = <String, Object?>{};
    for (final entry in _bindings.entries) {
      final segments = entry.key.split('/').skip(1).toList(growable: false);
      var current = root;
      for (var index = 0; index < segments.length; index++) {
        final key = segments[index];
        if (index == segments.length - 1) {
          current[key] = entry.value.value;
        } else {
          current =
              (current[key] ??= <String, Object?>{}) as Map<String, Object?>;
        }
      }
    }
    return root;
  }
}
