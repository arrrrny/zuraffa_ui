/// The declarative intent dispatcher (ZUI-007).
///
/// Dynamic nodes trigger typed commands through raw wire JSON. The pipeline
/// is one trust boundary wide:
///
/// 1. [UiActionTemplate.resolve] interpolates `${…}` references into typed
///    values;
/// 2. [ZfaIntentCodecRegistry] resolves the payload's `kind` to the
///    `@ZorphyIntent`'s generated `fromWire` decoder;
/// 3. [UiActionDispatcher] calls the [ZfaIntentController] with the decoded
///    intent and the node's `contractId`.
///
/// The raw interpolated map never reaches the controller and never becomes a
/// renderer property model, and a duplicate tap while the same intent digest
/// is in flight dispatches nothing.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';

/// A typed command decoded from an intent payload at the trust boundary.
///
/// The consuming app's generated `@ZorphyIntent` classes implement this (or
/// are adapted to it): [kind] is the wire discriminator the codec registry is
/// keyed on, and [intentDigest] is the stable identity used to suppress a
/// duplicate dispatch while the first is still executing.
abstract interface class ZfaIntent {
  /// The wire discriminator, e.g. `delete_product`.
  String get kind;

  /// A deterministic, value-based identity for this command.
  ///
  /// Value-equal intents must digest equal; see [intentDigestOf] for the
  /// default used by value types.
  String intentDigest();
}

/// The framework's default digest for value types: `toString` plus
/// `hashCode`.
///
/// This is exact for zorphy's generated types, whose `toString`, `==` and
/// `hashCode` are all field-based. It is only as good as those three: a
/// hand-written intent whose `toString` is not value-based (or includes a
/// field its `==` ignores) can digest differently for equal values and
/// silently miss duplicate suppression, while a `hashCode` collision can block
/// a legitimate different action. Override [ZfaIntent.intentDigest] with a
/// canonical form (e.g. the wire payload) in that case.
String intentDigestOf(Object? intent) =>
    intent == null ? 'null' : '$intent@${intent.hashCode}';

/// A generated `fromWire` boundary decoder for one intent kind.
///
/// It returns a [ZorphyBoundaryResult] so a malformed payload is a structured
/// [BoundaryErr] with [FieldViolation]s, never a thrown `TypeError`.
typedef ZfaIntentDecoder =
    ZorphyBoundaryResult<ZfaIntent> Function(Map<String, Object?> payload);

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

/// The controller surface the dispatcher drives.
///
/// It is the `ZfaController` seam: the concrete controller (the framework's
/// generated one in the consuming app) owns the transition and publishes the
/// digests it is currently executing on [inFlightIntentDigests].
abstract interface class ZfaIntentController {
  /// Digests of the intents this controller is executing right now.
  Set<String> get inFlightIntentDigests;

  /// Executes [intent], attributing it to [sourceContractId].
  Future<void> dispatch(
    ZfaIntent intent, {
    required String sourceContractId,
  });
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
  final ZfaIntent intent;
}

/// The same intent digest was already in flight, so nothing dispatched.
@immutable
final class UiActionBlockedInFlight extends UiActionOutcome {
  /// Creates a blocked outcome.
  const UiActionBlockedInFlight(this.intent);

  /// The intent that was suppressed.
  final ZfaIntent intent;
}

/// The action never reached the controller; [violations] names every reason.
@immutable
final class UiActionRejected extends UiActionOutcome {
  /// Creates a rejected outcome.
  const UiActionRejected(this.violations);

  /// Every violation found, in traversal order.
  final List<FieldViolation> violations;
}

/// Resolves a node's raw intent template and dispatches the typed intent.
///
/// The dispatcher holds no domain state of its own beyond the digests it is
/// actively dispatching: the controller's [ZfaIntentController
/// .inFlightIntentDigests] is the authority the renderer reads to disable a
/// button, and the dispatcher also tracks its own pending digests so the
/// suppression holds even if a controller publishes late.
class UiActionDispatcher {
  /// Creates a dispatcher over [codecs] and [controller].
  UiActionDispatcher({required this.codecs, required this.controller});

  /// The intent boundary decoders.
  final ZfaIntentCodecRegistry codecs;

  /// The controller receiving decoded intents.
  final ZfaIntentController controller;

  final Set<String> _pending = <String>{};

  /// How many recent preparations are remembered.
  ///
  /// Every button on a screen prepares its own template, so a single slot
  /// would evict the others and re-decode on every rebuild; the small cache
  /// keeps each live button's preparation hit.
  static const int _prepareCacheLimit = 8;
  final List<_PreparedCacheEntry> _prepareCache = <_PreparedCacheEntry>[];

  /// Whether [intent] is currently in flight (pending here or reported by
  /// the controller) and must not be dispatched again.
  bool isInFlight(ZfaIntent intent) {
    final digest = intent.intentDigest();
    return _pending.contains(digest) ||
        controller.inFlightIntentDigests.contains(digest);
  }

  /// The intent [rawIntent] decodes to under [context], or `null` when the
  /// template or payload is rejected at the boundary.
  ///
  /// A renderer uses it to ask [isInFlight] about the exact intent it would
  /// dispatch (the spinner state) without duplicating the boundary decoding.
  /// Like [isEnabled], recent preparations are cached by the identity of
  /// [rawIntent] and [context].
  ZfaIntent? intentFor(
    Map<String, Object?> rawIntent,
    UiActionContext context,
  ) {
    final prepared = _prepareCached(rawIntent, context);
    return prepared is _PreparedIntent ? prepared.intent : null;
  }

  /// The violations that keep [rawIntent] from dispatching under [context],
  /// empty when it prepares to a dispatchable intent.
  ///
  /// A renderer uses it to explain a disabled action instead of dropping the
  /// reason silently.
  List<FieldViolation> violationsFor(
    Map<String, Object?> rawIntent,
    UiActionContext context,
  ) => switch (_prepareCached(rawIntent, context)) {
    _PreparedViolations(:final violations) => violations,
    _PreparedIntent() => const <FieldViolation>[],
  };

  /// Whether a tap on [rawIntent] would dispatch right now.
  ///
  /// False while the resolved intent is in flight and false for a rejected
  /// template or payload (a rejected action can never dispatch anything).
  /// A renderer asks this per build, so recent preparations are cached by the
  /// identity of [rawIntent] and [context]: repeated calls with the same
  /// objects do not interpolate and decode again. Mutating either in place
  /// defeats the cache (and the classes' ownership contract).
  bool isEnabled(Map<String, Object?> rawIntent, UiActionContext context) {
    final prepared = _prepareCached(rawIntent, context);
    return prepared is _PreparedIntent && !isInFlight(prepared.intent);
  }

  _Prepared _prepareCached(
    Map<String, Object?> rawIntent,
    UiActionContext context,
  ) {
    for (var index = 0; index < _prepareCache.length; index++) {
      final entry = _prepareCache[index];
      if (identical(rawIntent, entry.rawIntent) &&
          identical(context, entry.context)) {
        if (index > 0) {
          _prepareCache
            ..removeAt(index)
            ..insert(0, entry);
        }
        return entry.prepared;
      }
    }
    final prepared = _prepare(rawIntent, context);
    _prepareCache.insert(0, _PreparedCacheEntry(rawIntent, context, prepared));
    if (_prepareCache.length > _prepareCacheLimit) {
      _prepareCache.removeLast();
    }
    return prepared;
  }

  /// Interpolates [rawIntent], decodes it through the registered `fromWire`,
  /// and dispatches the typed intent with [sourceContractId].
  ///
  /// Never throws on a malformed template or payload: both end as
  /// [UiActionRejected] with [FieldViolation]s and dispatch nothing. A
  /// duplicate of an in-flight intent ends as [UiActionBlockedInFlight].
  Future<UiActionOutcome> dispatch(
    Map<String, Object?> rawIntent, {
    required UiActionContext context,
    required String sourceContractId,
  }) async {
    final prepared = _prepare(rawIntent, context);
    switch (prepared) {
      case _PreparedViolations(:final violations):
        return UiActionRejected(violations);
      case _PreparedIntent(:final intent):
        final digest = intent.intentDigest();
        if (_pending.contains(digest) ||
            controller.inFlightIntentDigests.contains(digest)) {
          return UiActionBlockedInFlight(intent);
        }
        _pending.add(digest);
        try {
          await controller.dispatch(
            intent,
            sourceContractId: sourceContractId,
          );
        } finally {
          _pending.remove(digest);
        }
        return UiActionDispatched(intent);
    }
  }

  _Prepared _prepare(
    Map<String, Object?> rawIntent,
    UiActionContext context,
  ) {
    final resolved = UiActionTemplate(rawIntent).resolve(context);
    switch (resolved) {
      case UiActionTemplateViolations(:final violations):
        return _PreparedViolations(violations);
      case UiActionTemplateOk(:final payload):
        final kind = payload['kind'];
        if (kind is! String || kind.isEmpty) {
          return _PreparedViolations(<FieldViolation>[
            FieldViolation(
              path: '/kind',
              expected: 'non-empty String intent kind',
              actual: kind == null ? 'null' : '${kind.runtimeType}',
              code: kind == null
                  ? 'missing_intent_kind'
                  : 'invalid_intent_kind',
            ),
          ]);
        }
        final decoder = codecs.decoderFor(kind);
        if (decoder == null) {
          return _PreparedViolations(<FieldViolation>[
            FieldViolation(
              path: '/kind',
              expected: 'registered intent kind',
              actual: 'unknown "$kind"',
              code: 'unknown_intent_kind',
            ),
          ]);
        }
        ZorphyBoundaryResult<ZfaIntent> decoded;
        try {
          decoded = decoder(payload);
        } on Object catch (error) {
          return _PreparedViolations(<FieldViolation>[
            FieldViolation(
              path: '/',
              expected: 'ZorphyBoundaryResult',
              actual: 'decoder threw ${error.runtimeType}',
              code: 'decoder_threw',
            ),
          ]);
        }
        return switch (decoded) {
          BoundaryOk<ZfaIntent>(:final value) => _PreparedIntent(value),
          final BoundaryErr<ZfaIntent> error => _PreparedViolations(
            error.violations,
          ),
        };
    }
  }
}

final class _PreparedCacheEntry {
  const _PreparedCacheEntry(this.rawIntent, this.context, this.prepared);

  final Map<String, Object?> rawIntent;
  final UiActionContext context;
  final _Prepared prepared;
}

@immutable
sealed class _Prepared {
  const _Prepared();
}

final class _PreparedIntent extends _Prepared {
  const _PreparedIntent(this.intent);

  final ZfaIntent intent;
}

final class _PreparedViolations extends _Prepared {
  const _PreparedViolations(this.violations);

  final List<FieldViolation> violations;
}
