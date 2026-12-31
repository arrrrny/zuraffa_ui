part of 'interactive_node_builders.dart';

/// A button renderer over the engine's [ShadButton].
///
/// The variant picks the visual family, [InteractiveUiNode.onTapIntent] is
/// dispatched through the host's [UiActionDispatcher], and the button is
/// disabled while that intent's digest is in flight (showing a spinner in its
/// place).
class ZfaButtonNode extends StatefulWidget {
  /// Creates a button renderer for [node].
  const ZfaButtonNode({
    super.key,
    required this.node,
    required this.context,
    this.enabled = true,
  });

  /// The node being rendered.
  final InteractiveUiNode node;

  /// The render context carrying the dispatcher and UI state.
  final UiRenderContext context;

  /// Whether the node may be tapped: its `enabled` field and `enabledWhen`.
  final bool enabled;

  @override
  State<ZfaButtonNode> createState() => _ZfaButtonNodeState();
}

class _ZfaButtonNodeState extends State<ZfaButtonNode> {
  bool _pending = false;
  List<String> _failures = const <String>[];
  ZfaEffect? _controllerEffect;
  Set<String>? _lastInFlight;
  Map<String, Object?>? _cachedSnapshot;
  Map<String, Object?>? _cachedParams;
  Map<String, Object?>? _cachedItem;
  UiActionContext? _cachedContext;

  @override
  void initState() {
    super.initState();
    _attachController();
  }

  @override
  void didUpdateWidget(covariant ZfaButtonNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.context.controller != widget.context.controller ||
        oldWidget.context.actions != widget.context.actions) {
      _detachController();
      _attachController();
    }
  }

  @override
  void dispose() {
    _detachController();
    super.dispose();
  }

  /// Follows the feature controller's reactive state and the dispatcher's
  /// in-flight revision so a digest started elsewhere (not by this button's
  /// own dispatch) still refreshes the spinner:
  /// [UiActionDispatcher.inFlightIntentDigests] is a plain getter with no
  /// change stream of its own, but [UiActionDispatcher.inFlightRevision]
  /// changes on every start and finish.
  void _attachController() {
    final controller = widget.context.controller;
    _lastInFlight = widget.context.actions?.inFlightIntentDigests.toSet();
    _controllerEffect = ZfaEffect(this, () {
      controller.state.value;
      widget.context.actions?.inFlightRevision.value;
      final inFlight = widget.context.actions?.inFlightIntentDigests;
      if (_sameDigests(inFlight, _lastInFlight)) return;
      _lastInFlight = inFlight?.toSet();
      zfaSafeSetState(this, () => setState(() {}));
    });
  }

  void _detachController() {
    _controllerEffect?.dispose();
    _controllerEffect = null;
  }

  static bool _sameDigests(Set<String>? next, Set<String>? previous) {
    if (next == null || previous == null) return next == previous;
    return next.length == previous.length && next.containsAll(previous);
  }

  /// The action context, memoized on the snapshot and parameter identities.
  ///
  /// [ZfaUiStateBinder.snapshot] returns the same instance while the bound
  /// values are unchanged, so the dispatcher's identity-keyed preparation
  /// cache survives a rebuild instead of re-interpolating and re-decoding the
  /// intent template every time.
  UiActionContext _actionContext(Map<String, Object?> item) {
    final snapshot =
        widget.context.uiState?.snapshot() ?? const <String, Object?>{};
    final params = widget.context.localParams;
    final cached = _cachedContext;
    if (cached != null &&
        identical(snapshot, _cachedSnapshot) &&
        identical(params, _cachedParams) &&
        identical(item, _cachedItem)) {
      return cached;
    }
    _cachedSnapshot = snapshot;
    _cachedParams = params;
    _cachedItem = item;
    return _cachedContext = UiActionContext(
      ui: snapshot,
      param: params,
      item: item,
    );
  }

  Future<void> _dispatch(Map<String, Object?> item) async {
    final actions = widget.context.actions;
    final raw = widget.node.onTapIntent;
    if (actions == null || raw == null) return;
    setState(() {
      _pending = true;
      _failures = const <String>[];
    });
    try {
      final outcome = await actions.dispatch(
        raw,
        context: _actionContext(item),
        sourceContractId: widget.node.contractId,
        navigation: widget.context.navigation,
      );
      if (!mounted) return;
      setState(() => _failures = _failureMessages(outcome));
    } on Object catch (error) {
      if (mounted) {
        setState(() => _failures = <String>['action failed: $error']);
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  /// The lines to show for [outcome]: real failures surface; the blocked and
  /// successful variants stay quiet (the button is already disabled while a
  /// duplicate digest is in flight, so there is nothing new to report).
  static List<String> _failureMessages(UiActionOutcome outcome) =>
      switch (outcome) {
        UiActionFailed(:final failure) ||
        UiActionNavigationFailed(:final failure) => <String>[failure.message],
        UiActionRejected(:final violations) =>
          violations
              .map(
                (violation) =>
                    '${violation.path}: expected ${violation.expected}, '
                    'got ${violation.actual}',
              )
              .toList(growable: false),
        UiActionBlockedInFlight() ||
        UiActionNavigationBlockedInFlight() ||
        UiActionDispatched() ||
        UiActionNavigated() => const <String>[],
      };

  @override
  Widget build(BuildContext context) {
    final actions = widget.context.actions;
    final raw = widget.node.onTapIntent;
    final item = ZfaItemScope.itemOf(context);
    final actionContext = _actionContext(item);
    final intent = raw == null ? null : actions?.intentFor(raw, actionContext);
    final inFlight = intent != null && (actions?.isInFlight(intent) ?? false);
    final canDispatch =
        raw != null && actions != null && actions.isEnabled(raw, actionContext);
    final busy = inFlight || _pending;
    final onPressed = widget.enabled && canDispatch && !busy
        ? () => _dispatch(item)
        : null;
    final label = widget.node.label ?? '';
    // A template that cannot resolve is disabled, so say why instead of
    // leaving a silently dead button.
    final violations = <String>[];
    if (raw != null && actions != null && intent == null) {
      for (final violation in actions.violationsFor(raw, actionContext)) {
        violations.add(
          '${violation.path}: expected ${violation.expected}, '
          'got ${violation.actual}',
        );
      }
    }
    final messages = <String>[...violations, ..._failures];
    final theme = ShadTheme.of(context);
    final row = busy
        ? const SizedBox.square(
            dimension: 16,
            child: ShadProgress(minHeight: 16),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (messages.isNotEmpty) const Text('⚠ '),
              // The button hands this Row a bounded width; a long label wraps
              // inside it instead of overflowing (#217).
              Flexible(child: Text(label)),
            ],
          );
    final child = messages.isEmpty
        ? row
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              row,
              for (final message in messages)
                Text(
                  message,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.destructive,
                  ),
                ),
            ],
          );
    final button = switch (widget.node.variant) {
      'secondary' => ShadButton.secondary(
        onPressed: onPressed,
        enabled: onPressed != null,
        height: 0,
        child: child,
      ),
      'destructive' => ShadButton.destructive(
        onPressed: onPressed,
        enabled: onPressed != null,
        height: 0,
        child: child,
      ),
      _ => ShadButton(
        onPressed: onPressed,
        enabled: onPressed != null,
        height: 0,
        child: child,
      ),
    };
    return Semantics(
      button: true,
      label: label,
      hint: messages.isEmpty ? null : messages.join('; '),
      enabled: onPressed != null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: button,
      ),
    );
  }
}
