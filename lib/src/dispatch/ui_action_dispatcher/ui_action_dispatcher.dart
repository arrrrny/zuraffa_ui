part of '../ui_action_dispatcher.dart';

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

  /// The in-flight revision signal, created lazily on first use so [dispose]
  /// can release it without having instantiated one it never needed.
  ZfaSignal<int>? _inFlightRevisionSignal;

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
  ZfaSignal<int> get inFlightRevision =>
      _inFlightRevisionSignal ??= ZfaSignal<int>(this, 0);

  /// Starts a new render pass, dropping the previous pass's preparations.
  ///
  /// The renderers call it when they build their root; a host that drives the
  /// dispatcher itself may call it per frame. Calling it more often than
  /// necessary only costs a re-evaluation, never correctness.
  void beginFrame() {
    _frameCache.clear();
    _frameCacheEntries = 0;
  }

  /// Releases reactive state and clears retained frame caches.
  ///
  /// Disposes the in-flight revision signal (when it was created) and drops
  /// every cached preparation and pending intent, so a dispatcher that is no
  /// longer attached to a widget tree does not retain them. Calling [dispose]
  /// more than once is safe: the second call finds the signal already released
  /// and the caches already empty.
  void dispose() {
    _frameCache.clear();
    _frameCacheEntries = 0;
    _pending.clear();
    _inFlightRevisionSignal?.dispose();
    _inFlightRevisionSignal = null;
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
    final signal = _inFlightRevisionSignal ??= ZfaSignal<int>(this, 0);
    if (changed) signal.value = signal.value + 1;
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
          final Result<Object?, AppFailure> result;
          try {
            result = await controller.dispatch(
              intent,
              _rootContext.child(
                metadata: <String, Object>{
                  'sourceContractId': sourceContractId,
                },
              ),
            );
          } on Object catch (error) {
            // A controller that throws (instead of answering an [Err]) must
            // not leak an unhandled async exception: it is contained as a
            // typed failure, exactly like a returned one.
            return UiActionFailed(intent, AppFailure.from(error));
          }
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
    final Result<void, AppFailure> result;
    try {
      result = switch (mode) {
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
    } on Object catch (error) {
      // A router that throws (instead of answering an [Err]) must not leak
      // an unhandled async exception: it is contained as a typed failure.
      return UiActionNavigationFailed(
        mode: mode,
        name: name,
        failure: AppFailure.from(error),
      );
    }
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
