part of 'interactive_node_builders.dart';

/// An input renderer over the engine's [ShadInput].
///
/// The field is two-way bound to [InteractiveUiNode.bind]: typing writes
/// through the registered lens, an external patch updates the text without
/// moving the caret, and a rejected coercion shows its validation message.
/// Submitting dispatches [InteractiveUiNode.onSubmittedIntent] when the
/// current text is valid.
class ZfaInputNode extends StatelessWidget {
  /// Creates an input renderer for [node].
  const ZfaInputNode({
    super.key,
    required this.node,
    required this.context,
    this.enabled = true,
  });

  /// The node being rendered.
  final InteractiveUiNode node;

  /// The render context carrying the UI-state binder and dispatcher.
  final UiRenderContext context;

  /// Whether the field may be edited.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final render = this.context;
    final binding = render.uiState?.binding(node.bind ?? '');
    return _ZfaInputField(
      node: node,
      binding: binding,
      uiState: render.uiState,
      actions: render.actions,
      navigation: render.navigation,
      params: render.localParams,
      enabled: enabled,
    );
  }
}

class _ZfaInputField extends StatefulWidget {
  const _ZfaInputField({
    required this.node,
    required this.binding,
    required this.uiState,
    required this.actions,
    required this.navigation,
    required this.params,
    required this.enabled,
  });

  final InteractiveUiNode node;
  final ZfaUiStateBinding? binding;
  final ZfaUiStateBinder? uiState;
  final UiActionDispatcher? actions;
  final ZfaNavigationPort? navigation;
  final Map<String, Object?> params;
  final bool enabled;

  @override
  State<_ZfaInputField> createState() => _ZfaInputFieldState();
}

class _ZfaInputFieldState extends State<_ZfaInputField> {
  late TextEditingController _controller;
  late String _lastAcceptedText;
  Object? _lastValue;
  String? _error;
  FieldViolation? _violation;
  ZfaEffect? _effect;
  ZfaTwoWayTextEditingController<Object?, Object?>? _twoWay;
  int _externalRevision = 0;
  bool _pending = false;
  String? _failureMessage;

  @override
  void initState() {
    super.initState();
    _initController();
    _attach();
  }

  void _initController() {
    final binding = widget.binding;
    _twoWay = binding?.createTextController();
    _controller = _twoWay ?? TextEditingController(text: binding?.text ?? '');
    _lastAcceptedText = _controller.text;
    _lastValue = binding?.value;
  }

  @override
  void didUpdateWidget(covariant _ZfaInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.binding != widget.binding) {
      _detach();
      // The mounted field still points at the old controller until this
      // frame's build swaps it, so release it only afterwards.
      final previous = _controller;
      _initController();
      _attach();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void dispose() {
    _detach();
    _controller.dispose();
    super.dispose();
  }

  void _attach() {
    final binding = widget.binding;
    if (binding == null) return;
    _effect = ZfaEffect(this, () {
      final next = binding.value;
      final twoWay = _twoWay;
      if (twoWay != null) {
        // The two-way controller reconciles accepted local edits and external
        // patches itself, so it already shows [next] when nothing pending is
        // unreconciled. Applying then would be a redundant no-op that still
        // forces a rebuild (issue #514).
        if (twoWay.lastReconciledValue == next) return;
        _lastValue = next;
        final update = twoWay.applyExternal(revision: ++_externalRevision);
        // A deferred patch surfaces as a conflict affordance and an unrelated
        // patch can clear one; both need a parent rebuild to show or hide it.
        if (update == ZfaExternalUpdate.deferred ||
            update == ZfaExternalUpdate.unrelated) {
          zfaSafeSetState(this, () => setState(() {}));
        }
      } else {
        if (next == _lastValue) return;
        _lastValue = next;
        if (_controller.text == _lastAcceptedText) {
          _controller.text = binding.format(next);
          _lastAcceptedText = _controller.text;
          _error = null;
          _violation = null;
        }
        zfaSafeSetState(this, () => setState(() {}));
      }
    });
  }

  void _detach() {
    _effect?.dispose();
    _effect = null;
  }

  void _onChanged(String text) {
    final binding = widget.binding;
    if (binding == null) {
      // The field is not bound, so nothing below rebuilds: clear the
      // violation through setState or a stale localized message stays on
      // screen while the user edits.
      if (_violation != null) setState(() => _violation = null);
      return;
    }
    _violation = null;
    final twoWay = _twoWay;
    if (twoWay != null) {
      // The controller's own listener already wrote (or rejected) the edit.
      _error = twoWay.validationError;
      setState(() {});
      return;
    }
    switch (binding.writeText(text)) {
      case ZfaUiWriteAccepted():
        _lastAcceptedText = text;
        _lastValue = binding.value;
        _error = null;
      case ZfaUiWriteRejected(:final message):
        _error = message;
    }
    setState(() {});
  }

  Future<void> _submit(Map<String, Object?> item) async {
    final actions = widget.actions;
    final raw = widget.node.onSubmittedIntent;
    if (actions == null || raw == null || _error != null || _pending) return;
    final context = UiActionContext(
      ui: widget.uiState?.snapshot() ?? const <String, Object?>{},
      param: widget.params,
      item: item,
    );
    final violations = actions.violationsFor(raw, context);
    if (violations.isNotEmpty) {
      final first = violations.first;
      // The technical detail belongs in the debug log, never in the UI: the
      // field renders a localized message for the violation instead.
      assert(() {
        debugPrint(
          'ZfaInputNode(${widget.node.contractId}): ${first.path}: '
          'expected ${first.expected}, got ${first.actual}',
        );
        return true;
      }());
      setState(() => _violation = first);
      return;
    }
    setState(() => _pending = true);
    try {
      final outcome = await actions.dispatch(
        raw,
        context: context,
        sourceContractId: widget.node.contractId,
        navigation: widget.navigation,
      );
      if (!mounted) return;
      setState(() {
        _failureMessage = null;
        switch (outcome) {
          case UiActionFailed(:final failure) ||
              UiActionNavigationFailed(:final failure):
            _failureMessage = failure.message;
          case UiActionRejected(:final violations):
            if (violations.isNotEmpty) {
              final first = violations.first;
              assert(() {
                debugPrint(
                  'ZfaInputNode(${widget.node.contractId}): ${first.path}: '
                  'expected ${first.expected}, got ${first.actual}',
                );
                return true;
              }());
              _violation = first;
            }
          case UiActionBlockedInFlight() ||
              UiActionNavigationBlockedInFlight() ||
              UiActionDispatched() ||
              UiActionNavigated():
            break;
        }
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() => _failureMessage = 'submit failed: $error');
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final label = widget.node.label;
    final violation = _violation;
    final String? helper;
    final bool helperIsError;
    if (_error != null) {
      helper = _error;
      helperIsError = true;
    } else if (_failureMessage != null) {
      helper = _failureMessage;
      helperIsError = true;
    } else if (violation != null) {
      helper = ShadLocalizations.of(context).input.invalidValue;
      helperIsError = true;
    } else {
      helper = widget.node.helperText;
      helperIsError = false;
    }
    // A remote patch held back while the field holds uncommitted text is a
    // conflict the user can resolve; with none, the tree is exactly as before.
    final pendingExternal = _twoWay?.hasPendingExternal ?? false;
    return Semantics(
      label: label,
      textField: true,
      enabled: widget.enabled,
      value: _controller.text,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (label != null) Text(label),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: ShadInput(
                controller: _controller,
                enabled: widget.enabled,
                keyboardType: _keyboardType(widget.node.valueType),
                textInputAction: TextInputAction.done,
                placeholder: widget.node.placeholder == null
                    ? null
                    : Text(widget.node.placeholder!),
                onChanged: _onChanged,
                onSubmitted: (_) => unawaited(
                  _submit(ZfaItemScope.itemOf(context)),
                ),
              ),
            ),
            if (pendingExternal)
              Semantics(
                label: 'Remote update waiting for this field',
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Remote update waiting',
                        style: theme.textTheme.small.copyWith(
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                    ),
                    ShadButton(
                      onPressed: () {
                        _twoWay?.acceptExternal();
                        setState(() => _error = null);
                      },
                      enabled: true,
                      height: 0,
                      child: const Text('Use remote value'),
                    ),
                  ],
                ),
              ),
            if (helper != null)
              Text(
                helper,
                style: theme.textTheme.small.copyWith(
                  color: helperIsError
                      ? theme.colorScheme.destructive
                      : theme.colorScheme.mutedForeground,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
