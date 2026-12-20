/// The declarative intent dispatcher (ZUI-007).
///
/// Dynamic nodes trigger typed commands through raw wire JSON. The pipeline
/// is one trust boundary wide:
///
/// 1. [UiActionTemplate.resolve] interpolates `${…}` references into typed
///    values;
/// 2. [ZfaIntentCodecRegistry] resolves the payload's `kind` to the
///    `@ZorphyIntent`'s generated `fromWire` decoder;
/// 3. [UiActionDispatcher] hands the decoded intent to the kernel
///    [ZfaController] with the node's `contractId` on the [ZfaContext].
///
/// The raw interpolated map never reaches the controller and never becomes a
/// renderer property model, and a duplicate tap while the same intent digest
/// is in flight dispatches nothing.
library;

import 'dart:collection';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';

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

/// Resolves a node's raw intent template and dispatches the typed intent.
///
/// The dispatcher holds no domain state of its own beyond the digests it is
/// actively dispatching: [inFlightIntentDigests] is the authority the
/// renderer reads to disable a button, and the kernel [ZfaController] owns the
/// transition itself.
class UiActionDispatcher {
  /// Creates a dispatcher over [codecs] and [controller].
  ///
  /// [context] links every dispatch to the trace, deadline, cancellation and
  /// budget of the widget that initiated it. When absent one root context is
  /// minted and shared, so every tap from this dispatcher lands in the same
  /// trace with its own child span instead of an unrelated trace per tap.
  UiActionDispatcher({
    required this.codecs,
    required this.controller,
    ZfaContext? context,
  }) : _context = context;

  /// The intent boundary decoders.
  final ZfaIntentCodecRegistry codecs;

  /// The kernel presentation controller receiving decoded intents.
  ///
  /// It is the same contract the render context carries, so the package has
  /// one controller surface instead of a parallel one.
  final ZfaController<Object, ZorphyIntentBase, Object> controller;

  ZfaContext? _context;

  /// The context every dispatch derives from.
  ZfaContext get _rootContext => _context ??= ZfaContext.root();

  final Set<String> _pending = <String>{};

  late final Set<String> _pendingView = UnmodifiableSetView<String>(_pending);

  late final ZfaSignal<int> _inFlightRevision = ZfaSignal<int>(this, 0);

  /// The most preparations one render pass may retain when a host never
  /// calls [beginFrame].
  ///
  /// The cache is normally bounded by a render pass (the renderers call
  /// [beginFrame] per build). A host that drives the dispatcher without ever
  /// starting a frame would otherwise retain every raw intent/context pair,
  /// and their references, for the dispatcher's lifetime, so the cache is
  /// cleared once it holds this many preparations. Clearing is always safe:
  /// a preparation is pure for immutable inputs, so the worst case is one
  /// re-evaluation.
  static const int _maxFrameCacheEntries = 512;

  int _frameCacheEntries = 0;

  /// The preparations of the current render pass.
  ///
  /// Keyed by the identity of the raw template and then of the context: a
  /// renderer re-asks about the same binding many times per pass (enabled,
  /// spinner, violations), and a preparation is pure for immutable inputs, so
  /// one evaluation serves every ask. [beginFrame] drops the previous pass, so
  /// the cache stays bounded by what one pass actually renders instead of
  /// evicting live bindings (the old one-slot/LRU cache thrashed a tree with
  /// more interactive nodes than slots).
  final Map<Object, Map<Object, _Prepared>> _frameCache =
      Map<Object, Map<Object, _Prepared>>.identity();

  /// Digests of the intents this dispatcher is executing right now.
  ///
  /// The view is live and read-only: it reflects each start and finish
  /// without allocating a copy per call.
  Set<String> get inFlightIntentDigests => _pendingView;

  /// A revision that changes whenever [inFlightIntentDigests] does.
  ///
  /// The dispatcher has no change stream of its own, so a widget effect that
  /// must refresh its spinner when a digest starts or finishes elsewhere reads
  /// this signal inside its tracked scope: the kernel signal graph re-runs the
  /// effect on every in-flight change, not only on a controller state publish
  /// (the controller publishes `state` at the end of a dispatch).
  ZfaSignal<int> get inFlightRevision => _inFlightRevision;

  /// Starts a new render pass, dropping the previous pass's preparations.
  ///
  /// The renderers call it when they build their root; a host that drives the
  /// dispatcher itself may call it per frame. Calling it more often than
  /// necessary only costs a re-evaluation, never correctness.
  void beginFrame() {
    _frameCache.clear();
    _frameCacheEntries = 0;
  }

  /// Whether [intent] is currently in flight and must not be dispatched again.
  bool isInFlight(ZorphyIntentBase intent) =>
      _pending.contains(intentDigestOf(intent));

  /// The intent [rawIntent] decodes to under [context], or `null` when the
  /// template or payload is rejected at the boundary.
  ///
  /// A renderer uses it to ask [isInFlight] about the exact intent it would
  /// dispatch (the spinner state) without duplicating the boundary decoding.
  ZorphyIntentBase? intentFor(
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
    _PreparedIntent() || _PreparedNavigation() => const <FieldViolation>[],
  };

  /// Whether a tap on [rawIntent] would dispatch right now.
  ///
  /// False while the resolved intent or navigation is in flight and false for
  /// a rejected template or payload (a rejected action can never dispatch
  /// anything).
  /// A well-formed navigation action stays enabled even without a port: the
  /// tap must run so the missing capability is reported, not silently
  /// swallowed by a disabled button.
  /// A renderer asks this per build, so preparations are cached for the
  /// render pass by the identity of [rawIntent] and [context]: repeated calls
  /// with the same objects do not interpolate and decode again. Mutating
  /// either in place defeats the cache (and the classes' ownership contract).
  bool isEnabled(Map<String, Object?> rawIntent, UiActionContext context) {
    final prepared = _prepareCached(rawIntent, context);
    return switch (prepared) {
      _PreparedIntent(:final intent) => !isInFlight(intent),
      _PreparedNavigation(:final navigationIntent) => !_pending.contains(
        _navigationDigest(navigationIntent),
      ),
      _PreparedViolations() => false,
    };
  }

  _Prepared _prepareCached(
    Map<String, Object?> rawIntent,
    UiActionContext context,
  ) {
    if (_frameCacheEntries >= _maxFrameCacheEntries) {
      _frameCache.clear();
      _frameCacheEntries = 0;
    }
    final byContext = _frameCache.putIfAbsent(
      rawIntent,
      Map<Object, _Prepared>.identity,
    );
    final cached = byContext[context];
    if (cached != null) return cached;
    final prepared = _prepare(rawIntent, context);
    byContext[context] = prepared;
    _frameCacheEntries++;
    return prepared;
  }

  void _setPending(String digest, {required bool inFlight}) {
    final changed = inFlight ? _pending.add(digest) : _pending.remove(digest);
    if (changed) _inFlightRevision.value = _inFlightRevision.value + 1;
  }

  /// Interpolates [rawIntent], decodes it through the registered `fromWire`,
  /// and dispatches the typed intent through the kernel controller.
  ///
  /// A [rawIntent] whose kind is [uiNavigationIntentKind] is a navigation
  /// action instead: it is executed against [navigation] (the port the caller
  /// read from its render context) and never reaches the codec registry or the
  /// controller. When [navigation] is null that hop fails deterministically as
  /// a [UiActionNavigationFailed] carrying a [BoundaryViolationFailure] — a
  /// tree rendered without a router (a slice preview, an isolated widget
  /// test) reports the missing capability instead of throwing or dropping it.
  ///
  /// The node's [sourceContractId] travels on the [ZfaContext] metadata, so
  /// the controller attributes the transition without a second dispatch
  /// signature. Never throws on a malformed template or payload: both end as
  /// [UiActionRejected] with [FieldViolation]s and dispatch nothing. A
  /// duplicate of an in-flight intent ends as [UiActionBlockedInFlight], and
  /// a duplicate of an in-flight navigation as
  /// [UiActionNavigationBlockedInFlight].
  Future<UiActionOutcome> dispatch(
    Map<String, Object?> rawIntent, {
    required UiActionContext context,
    required String sourceContractId,
    ZfaNavigationPort? navigation,
  }) async {
    final prepared = _prepareCached(rawIntent, context);
    switch (prepared) {
      case _PreparedViolations(:final violations):
        return UiActionRejected(violations);
      case _PreparedNavigation(:final navigationIntent):
        final digest = _navigationDigest(navigationIntent);
        if (_pending.contains(digest)) {
          return UiActionNavigationBlockedInFlight(
            mode: navigationIntent.mode,
            name: navigationIntent.name,
          );
        }
        _setPending(digest, inFlight: true);
        try {
          return await _navigate(
            navigationIntent,
            navigation,
            sourceContractId,
          );
        } finally {
          _setPending(digest, inFlight: false);
        }
      case _PreparedIntent(:final intent):
        final digest = intentDigestOf(intent);
        if (_pending.contains(digest)) {
          return UiActionBlockedInFlight(intent);
        }
        _setPending(digest, inFlight: true);
        try {
          final result = await controller.dispatch(
            intent,
            _rootContext.child(
              metadata: <String, Object>{
                'sourceContractId': sourceContractId,
              },
            ),
          );
          final failure = result.errorOrNull;
          if (failure != null) return UiActionFailed(intent, failure);
        } finally {
          _setPending(digest, inFlight: false);
        }
        return UiActionDispatched(intent);
    }
  }

  /// Executes one prepared navigation action against [navigation].
  ///
  /// The port answers a typed [Result], so a router refusal surfaces as
  /// [UiActionNavigationFailed] with the router's own [AppFailure], never as
  /// a thrown exception.
  Future<UiActionOutcome> _navigate(
    _NavigationIntent navigationIntent,
    ZfaNavigationPort? navigation,
    String sourceContractId,
  ) async {
    final mode = navigationIntent.mode;
    final name = navigationIntent.name;
    if (navigation == null) {
      return UiActionNavigationFailed(
        mode: mode,
        name: name,
        failure: BoundaryViolationFailure(
          message:
              'navigation action "$mode${name == null ? '' : ' $name'}" '
              'has no ZfaNavigationPort in its render context',
          violations: <FieldViolation>[
            const FieldViolation(
              path: '/navigation',
              expected: 'ZfaNavigationPort',
              actual: 'null',
              code: 'navigation_unavailable',
            ),
          ],
          code: 'navigation_unavailable',
        ),
      );
    }
    final zfaContext = _rootContext.child(
      metadata: <String, Object>{'sourceContractId': sourceContractId},
    );
    final result = switch (mode) {
      'push' => await navigation.pushNamed(
        name!,
        pathParameters: navigationIntent.pathParameters,
        queryParameters: navigationIntent.queryParameters,
        context: zfaContext,
      ),
      'replace' => await navigation.replaceNamed(
        name!,
        pathParameters: navigationIntent.pathParameters,
        queryParameters: navigationIntent.queryParameters,
        context: zfaContext,
      ),
      'pop' => await navigation.pop(zfaContext),
      _ => await navigation.goNamed(
        name!,
        pathParameters: navigationIntent.pathParameters,
        queryParameters: navigationIntent.queryParameters,
        context: zfaContext,
      ),
    };
    final failure = result.errorOrNull;
    if (failure != null) {
      return UiActionNavigationFailed(
        mode: mode,
        name: name,
        failure: failure,
      );
    }
    return UiActionNavigated(mode: mode, name: name);
  }

  /// The digest of one prepared navigation.
  ///
  /// Parameters are sorted so two maps with the same entries digest alike,
  /// whichever order the template built them in: the guard keys on the
  /// navigation's value, not on the raw template instance.
  String _navigationDigest(_NavigationIntent intent) {
    String canonical(Map<String, String> parameters) =>
        (parameters.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
            .map((entry) => '${entry.key}=${entry.value}')
            .join('&');
    return 'navigate:${intent.mode}:${intent.name ?? ''}:'
        '${canonical(intent.pathParameters)}?'
        '${canonical(intent.queryParameters)}';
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
        if (kind == uiNavigationIntentKind) {
          return _prepareNavigation(payload);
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
        ZorphyBoundaryResult<ZorphyIntentBase> decoded;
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
          BoundaryOk<ZorphyIntentBase>(:final value) => _PreparedIntent(value),
          final BoundaryErr<ZorphyIntentBase> error => _PreparedViolations(
            error.violations,
          ),
        };
    }
  }

  /// Parses a [uiNavigationIntentKind] payload into a navigation action.
  ///
  /// The wire shape is deliberately wire-safe (Oracle Guardrail 2/4): a
  /// String `name` and scalar-valued path/query maps (stringified at the
  /// boundary), so it round-trips through any JSON transport. Anything else
  /// is a violation, never a cast error.
  _Prepared _prepareNavigation(Map<String, Object?> payload) {
    final violations = <FieldViolation>[];
    final rawMode = payload['mode'];
    final mode = rawMode ?? 'go';
    if (mode is! String ||
        !const <String>{'go', 'push', 'replace', 'pop'}.contains(mode)) {
      violations.add(
        FieldViolation(
          path: '/mode',
          expected: 'one of go, push, replace, pop',
          actual: rawMode == null ? 'null' : '$rawMode',
          code: 'invalid_navigation_mode',
        ),
      );
    }
    final rawName = payload['name'];
    String? name;
    if (mode != 'pop') {
      if (rawName is String && rawName.isNotEmpty) {
        name = rawName;
      } else {
        violations.add(
          FieldViolation(
            path: '/name',
            expected: 'non-empty String route name',
            actual: rawName == null ? 'null' : '$rawName',
            code: 'invalid_navigation_name',
          ),
        );
      }
    }
    final pathParameters = _navigationParameters(
      payload['pathParameters'],
      '/pathParameters',
      violations,
    );
    final queryParameters = _navigationParameters(
      payload['queryParameters'],
      '/queryParameters',
      violations,
    );
    if (violations.isNotEmpty) return _PreparedViolations(violations);
    return _PreparedNavigation(
      _NavigationIntent(
        mode: mode as String,
        name: name,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
      ),
    );
  }

  /// Reads an optional parameter map, stringifying scalar values at this
  /// boundary and collecting a violation per entry that cannot be a route
  /// parameter.
  ///
  /// A template preserves JSON types (`'${item.id}'` interpolates to an `int`
  /// when the row id is numeric), and a route parameter is always a String, so
  /// accepting `num`/`bool` keeps the common `/product/:id` action usable
  /// without a stringify affordance in the template language. Maps, lists and
  /// null cannot be represented in a route parameter and stay violations.
  Map<String, String> _navigationParameters(
    Object? raw,
    String path,
    List<FieldViolation> violations,
  ) {
    if (raw == null) return const <String, String>{};
    if (raw is! Map) {
      violations.add(
        FieldViolation(
          path: path,
          expected: 'Map of String to scalar',
          actual: '${raw.runtimeType}',
          code: 'invalid_navigation_parameters',
        ),
      );
      return const <String, String>{};
    }
    final out = <String, String>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key is String && (value is String || value is num || value is bool)) {
        out[key] = '$value';
      } else {
        violations.add(
          FieldViolation(
            path: '$path/${entry.key}',
            expected: 'String, num or bool',
            actual: value == null ? 'null' : '${value.runtimeType}',
            code: 'invalid_navigation_parameters',
          ),
        );
      }
    }
    return out;
  }
}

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
