part of '../ui_action_dispatcher.dart';

/// The structural identity of [intent] (ZUI-007).
///
/// A `@ZorphyIntent` generates `intentDigest()` over its canonical wire
/// (`ZorphyIntentDigest`: sorted-key JSON of the intent name and field
/// values, hashed with SHA-256), so two value-equal intents digest equal no
/// matter which instance they were built from. [ZorphyIntentBase] is a bare
/// marker in the resolved zorphy line declaring no members of its own: the
/// digest is the opt-in [ZorphyIntentDigestible] capability, and the
/// [ZorphyIntentDigestCall] extension restores the base-typed call site
/// without re-widening the marker. A value that is not an intent keeps its own
/// `toString` (the contract only holds for value types, which is what a
/// controller intent is).
/// A marker implementation without the generated member has no stable digest:
/// the extension answers a named [UnsupportedError] for it, which falls back
/// to `toString` instead of crashing a build from
/// [UiActionDispatcher.isEnabled].
/// `hashCode` is never part of the digest: it is identity-unstable across runs
/// and instances, so it cannot guard a double tap or an idempotent replay.
String intentDigestOf(Object? intent) {
  if (intent == null) return 'null';
  if (intent is ZorphyIntentBase) {
    try {
      return intent.intentDigest();
      // A part generated before the digest capability has no member to
      // dispatch to; the extension reports that as a named UnsupportedError
      // (an Error, not an Exception), and the identity fallback below keeps
      // this total.
      // A missing generated digest reports UnsupportedError; the identity
      // fallback below is the intended behavior for it.
    } catch (error) {
      if (error is! UnsupportedError) rethrow;
      // No generated digest: fall through to the identity fallback.
    }
  }
  return '$intent';
}

/// A generated `fromWire` boundary decoder for one intent kind.
///
/// It returns a [ZorphyBoundaryResult] so a malformed payload is a structured
/// [BoundaryErr] with [FieldViolation]s, never a thrown `TypeError`.
typedef ZfaIntentDecoder =
    ZorphyBoundaryResult<ZorphyIntentBase> Function(
      Map<String, Object?> payload,
    );

/// The `kind` → `fromWire` decoder map.
///
/// Registration is explicit: an intent kind that was never registered cannot
/// be dispatched, and the dispatcher reports it at `/kind` instead.
class ZfaIntentCodecRegistry {
  /// Creates a registry, optionally seeded with [decoders].
  ZfaIntentCodecRegistry({Map<String, ZfaIntentDecoder> decoders = const {}})
    : _decoders = Map<String, ZfaIntentDecoder>.of(decoders);

  final Map<String, ZfaIntentDecoder> _decoders;

  /// Every registered intent kind.
  Set<String> get kinds => Set<String>.unmodifiable(_decoders.keys);

  /// Registers (or replaces) the decoder for [kind].
  void register(String kind, ZfaIntentDecoder fromWire) {
    _decoders[kind] = fromWire;
  }

  /// Registers every entry of [decoders], replacing existing kinds.
  void registerAll(Map<String, ZfaIntentDecoder> decoders) {
    _decoders.addAll(decoders);
  }

  /// Removes the decoder for [kind], if any.
  void unregister(String kind) {
    _decoders.remove(kind);
  }

  /// Whether [kind] has a registered decoder.
  bool canDecode(String kind) => _decoders.containsKey(kind);

  /// The decoder for [kind], or null when it was never registered.
  ZfaIntentDecoder? decoderFor(String kind) => _decoders[kind];
}

/// The outcome of a [UiActionDispatcher.dispatch].
@immutable
sealed class UiActionOutcome {
  const UiActionOutcome();
}

/// The intent was decoded and handed to the controller.
@immutable
final class UiActionDispatched extends UiActionOutcome {
  /// Creates a dispatched outcome.
  const UiActionDispatched(this.intent);

  /// The intent that was dispatched.
  final ZorphyIntentBase intent;
}

/// The controller rejected the intent; [failure] is the typed reason.
@immutable
final class UiActionFailed extends UiActionOutcome {
  /// Creates a failed outcome.
  const UiActionFailed(this.intent, this.failure);

  /// The intent whose transition failed.
  final ZorphyIntentBase intent;

  /// The typed failure the controller returned.
  final AppFailure failure;
}

/// The same intent digest was already in flight, so nothing dispatched.
@immutable
final class UiActionBlockedInFlight extends UiActionOutcome {
  /// Creates a blocked outcome.
  const UiActionBlockedInFlight(this.intent);

  /// The intent that was suppressed.
  final ZorphyIntentBase intent;
}

/// The action never reached the controller; [violations] names every reason.
@immutable
final class UiActionRejected extends UiActionOutcome {
  /// Creates a rejected outcome.
  const UiActionRejected(this.violations);

  /// Every violation found, in traversal order.
  final List<FieldViolation> violations;
}

/// A navigation action was handed to the host's [ZfaNavigationPort] and the
/// router accepted it.
@immutable
final class UiActionNavigated extends UiActionOutcome {
  /// Creates a navigated outcome.
  const UiActionNavigated({required this.mode, this.name});

  /// The navigation mode that ran: `go`, `push`, `replace` or `pop`.
  final String mode;

  /// The named route, absent for a [mode] of `pop`.
  final String? name;
}

/// A navigation action could not run; [failure] is the typed reason.
///
/// The port being absent is one such reason and is reported as a
/// [BoundaryViolationFailure] rather than a throw: a navigation is a boundary
/// hop out of this render tree, and a tree rendered without a router (a
/// preview, an isolated widget test) must fail that hop deterministically.
@immutable
final class UiActionNavigationFailed extends UiActionOutcome {
  /// Creates a failed navigation outcome.
  const UiActionNavigationFailed({
    required this.mode,
    this.name,
    required this.failure,
  });

  /// The navigation mode that was attempted.
  final String mode;

  /// The named route, absent for a [mode] of `pop`.
  final String? name;

  /// The typed failure: the missing-port boundary violation, or the router's
  /// own refusal.
  final AppFailure failure;
}

/// The same navigation digest was already in flight, so nothing navigated.
///
/// The navigation counterpart of [UiActionBlockedInFlight]: a double-fired
/// submit or a re-entrant caller cannot push (or pop) the same route twice.
@immutable
final class UiActionNavigationBlockedInFlight extends UiActionOutcome {
  /// Creates a blocked navigation outcome.
  const UiActionNavigationBlockedInFlight({required this.mode, this.name});

  /// The navigation mode that was suppressed.
  final String mode;

  /// The named route, absent for a [mode] of `pop`.
  final String? name;
}

/// The reserved intent kind that drives the host's [ZfaNavigationPort].
///
/// It is handled by [UiActionDispatcher] itself, before the codec registry: a
/// navigation is a host capability, not a domain intent the controller
/// decodes.
const String uiNavigationIntentKind = 'navigate';

/// One parsed navigation action: the port call a `navigate` intent describes.
@immutable
final class _NavigationIntent {
  const _NavigationIntent({
    required this.mode,
    required this.name,
    required this.pathParameters,
    required this.queryParameters,
  });

  final String mode;
  final String? name;
  final Map<String, String> pathParameters;
  final Map<String, String> queryParameters;
}

@immutable
sealed class _Prepared {
  const _Prepared();
}

final class _PreparedIntent extends _Prepared {
  const _PreparedIntent(this.intent);

  final ZorphyIntentBase intent;
}

final class _PreparedNavigation extends _Prepared {
  const _PreparedNavigation(this.navigationIntent);

  final _NavigationIntent navigationIntent;
}

final class _PreparedViolations extends _Prepared {
  const _PreparedViolations(this.violations);

  final List<FieldViolation> violations;
}
