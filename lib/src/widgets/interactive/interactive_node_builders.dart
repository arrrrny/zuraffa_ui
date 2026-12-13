// The v8 interactive renderers (ZUI-011).
//
// Every renderer reads a typed [InteractiveUiNode] field through its
// generated getter: there is no property map and no reflection at render time.
// A value is addressed by its `ui:<jsonPointer>` binding and edited through
// the host's [ZfaUiStateBinder] (a [ZorphyLens] plus the root signal's patch),
// and an action is a raw wire intent template submitted through the host's
// [UiActionDispatcher] — never a closure carried by the node.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/ui_expression_evaluator.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/components/select.dart';
import 'package:zuraffa_ui/src/components/slider.dart';
import 'package:zuraffa_ui/src/components/switch.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

/// Registers the five interactive renderers, replacing the plain
/// [InteractiveUiNode] branch default.
///
/// The registry is keyed by static type, so one registration on the branch
/// class covers every interactive node; [buildInteractiveNode] dispatches on
/// [InteractiveUiNode.interactiveType].
void registerInteractiveNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<InteractiveUiNode>(buildInteractiveNode);
}

/// Renders [node] with the renderer named by its `interactiveType`.
///
/// An absent or unknown type keeps the foundation placeholder, so a minimal
/// document needs no interactive metadata at all.
Widget buildInteractiveNode(UiRenderContext context, InteractiveUiNode node) {
  return _EnabledWhen(
    context: context,
    node: node,
    builder: (buildContext, enabled) => switch (node.interactiveType) {
      'button' => ZfaButtonNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'input' => ZfaInputNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'toggle' => ZfaToggleNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'select' => ZfaSelectNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'slider' => ZfaSliderNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      _ => ZfaPlaceholderNode(node: node, enabled: enabled),
    },
  );
}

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
      if (mounted) setState(() {});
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
    setState(() => _pending = true);
    try {
      await actions.dispatch(
        raw,
        context: _actionContext(item),
        sourceContractId: widget.node.contractId,
        navigation: widget.context.navigation,
      );
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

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
    final child = busy
        ? const SizedBox.square(
            dimension: 16,
            child: ShadProgress(minHeight: 16),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (violations.isNotEmpty) const Text('⚠ '),
              Text(label),
            ],
          );
    final button = switch (widget.node.variant) {
      'secondary' => ShadButton.secondary(
        onPressed: onPressed,
        enabled: onPressed != null,
        child: child,
      ),
      'destructive' => ShadButton.destructive(
        onPressed: onPressed,
        enabled: onPressed != null,
        child: child,
      ),
      _ => ShadButton(
        onPressed: onPressed,
        enabled: onPressed != null,
        child: child,
      ),
    };
    return Semantics(
      button: true,
      label: label,
      hint: violations.isEmpty ? null : violations.join('; '),
      enabled: onPressed != null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: button,
      ),
    );
  }
}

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
  ZfaEffect? _effect;
  ZfaTwoWayTextEditingController<Object?, Object?>? _twoWay;
  int _externalRevision = 0;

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
      if (next == _lastValue) return;
      _lastValue = next;
      final twoWay = _twoWay;
      if (twoWay != null) {
        // The two-way controller reconciles the field itself: it preserves
        // the caret and an in-flight IME composition, and defers a patch that
        // conflicts with text the user is still editing.
        twoWay.applyExternal(revision: ++_externalRevision);
      } else if (_controller.text == _lastAcceptedText) {
        _controller.text = binding.format(next);
        _lastAcceptedText = _controller.text;
        _error = null;
      }
      if (mounted) setState(() {});
    });
  }

  void _detach() {
    _effect?.dispose();
    _effect = null;
  }

  void _onChanged(String text) {
    final binding = widget.binding;
    if (binding == null) return;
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

  void _submit(Map<String, Object?> item) {
    final actions = widget.actions;
    final raw = widget.node.onSubmittedIntent;
    if (actions == null || raw == null || _error != null) return;
    final context = UiActionContext(
      ui: widget.uiState?.snapshot() ?? const <String, Object?>{},
      param: widget.params,
      item: item,
    );
    final violations = actions.violationsFor(raw, context);
    if (violations.isNotEmpty) {
      final first = violations.first;
      setState(
        () => _error =
            '${first.path}: expected ${first.expected}, got ${first.actual}',
      );
      return;
    }
    actions.dispatch(
      raw,
      context: context,
      sourceContractId: widget.node.contractId,
      navigation: widget.navigation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final label = widget.node.label;
    final helper = _error ?? widget.node.helperText;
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
                onSubmitted: (_) => _submit(ZfaItemScope.itemOf(context)),
              ),
            ),
            if (helper != null)
              Text(
                helper,
                style: theme.textTheme.small.copyWith(
                  color: _error == null
                      ? theme.colorScheme.mutedForeground
                      : theme.colorScheme.destructive,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A toggle renderer over the engine's [ShadSwitch].
///
/// The switch reads and writes [InteractiveUiNode.bind] as a `bool`; without a
/// registered binding it renders off and read-only.
class ZfaToggleNode extends StatelessWidget {
  /// Creates a toggle renderer for [node].
  const ZfaToggleNode({
    super.key,
    required this.node,
    required this.context,
    this.enabled = true,
  });

  /// The node being rendered.
  final InteractiveUiNode node;

  /// The render context carrying the UI-state binder.
  final UiRenderContext context;

  /// Whether the switch may be toggled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final binding = this.context.uiState?.binding(node.bind ?? '');
    final label = node.label;
    return _BindObserver(
      binding: binding,
      builder: (buildContext, bound) {
        final value = bound?.value;
        final current = value is bool && value;
        return Semantics(
          label: label,
          toggled: current,
          enabled: enabled,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: ShadSwitch(
              value: current,
              enabled: enabled && bound != null,
              label: label == null ? null : Text(label),
              duration: MediaQuery.disableAnimationsOf(buildContext)
                  ? Duration.zero
                  : null,
              onChanged: bound == null
                  ? null
                  : (next) => bound.writeText('$next'),
            ),
          ),
        );
      },
    );
  }
}

/// A select renderer over the engine's [ShadSelect].
///
/// [InteractiveUiNode.options] are both the labels and the values; the chosen
/// option is written as text through [InteractiveUiNode.bind].
class ZfaSelectNode extends StatelessWidget {
  /// Creates a select renderer for [node].
  const ZfaSelectNode({
    super.key,
    required this.node,
    required this.context,
    this.enabled = true,
  });

  /// The node being rendered.
  final InteractiveUiNode node;

  /// The render context carrying the UI-state binder.
  final UiRenderContext context;

  /// Whether an option may be chosen.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final binding = this.context.uiState?.binding(node.bind ?? '');
    return _BindObserver(
      binding: binding,
      builder: (buildContext, bound) => _ZfaSelectField(
        node: node,
        binding: bound,
        enabled: enabled,
      ),
    );
  }
}

class _ZfaSelectField extends StatefulWidget {
  const _ZfaSelectField({
    required this.node,
    required this.binding,
    required this.enabled,
  });

  final InteractiveUiNode node;
  final ZfaUiStateBinding? binding;
  final bool enabled;

  @override
  State<_ZfaSelectField> createState() => _ZfaSelectFieldState();
}

class _ZfaSelectFieldState extends State<_ZfaSelectField> {
  late final ShadSelectController<String> _controller;
  late Object? _lastValue;

  @override
  void initState() {
    super.initState();
    _lastValue = widget.binding?.value;
    _controller = ShadSelectController<String>(
      initialValue: _selection(_lastValue),
    );
  }

  @override
  void didUpdateWidget(covariant _ZfaSelectField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.binding?.value;
    if (next != _lastValue) {
      _lastValue = next;
      _controller.value = _selection(next);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Set<String> _selection(Object? value) =>
      value is String ? <String>{value} : <String>{};

  @override
  Widget build(BuildContext context) {
    final label = widget.node.label;
    final options = widget.node.options ?? const <String>[];
    final binding = widget.binding;
    return Semantics(
      label: label,
      enabled: widget.enabled,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: ShadSelect<String>(
          controller: _controller,
          enabled: widget.enabled && binding != null,
          placeholder: Text(
            widget.node.placeholder ?? label ?? 'Select an option',
          ),
          selectedOptionBuilder: (selectContext, value) => Text(value),
          options: <Widget>[
            for (final option in options)
              ShadOption<String>(
                value: option,
                child: Text(option),
              ),
          ],
          onChanged: binding == null
              ? null
              : (value) {
                  if (value != null) binding.writeText(value);
                },
        ),
      ),
    );
  }
}

/// A slider renderer over the engine's [ShadSlider].
///
/// The thumb follows [InteractiveUiNode.bind] both ways: a drag writes the
/// value through the lens, and an external patch moves the thumb. A positive
/// [InteractiveUiNode.step] becomes the slider's division count.
class ZfaSliderNode extends StatelessWidget {
  /// Creates a slider renderer for [node].
  const ZfaSliderNode({
    super.key,
    required this.node,
    required this.context,
    this.enabled = true,
  });

  /// The node being rendered.
  final InteractiveUiNode node;

  /// The render context carrying the UI-state binder.
  final UiRenderContext context;

  /// Whether the slider may be dragged.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final binding = this.context.uiState?.binding(node.bind ?? '');
    return _BindObserver(
      binding: binding,
      builder: (buildContext, bound) => _ZfaSliderField(
        node: node,
        binding: bound,
        enabled: enabled,
      ),
    );
  }
}

class _ZfaSliderField extends StatefulWidget {
  const _ZfaSliderField({
    required this.node,
    required this.binding,
    required this.enabled,
  });

  final InteractiveUiNode node;
  final ZfaUiStateBinding? binding;
  final bool enabled;

  @override
  State<_ZfaSliderField> createState() => _ZfaSliderFieldState();
}

class _ZfaSliderFieldState extends State<_ZfaSliderField> {
  late ShadSliderController _controller;
  late Object? _lastValue;

  @override
  void initState() {
    super.initState();
    _lastValue = widget.binding?.value;
    _controller = ShadSliderController(
      initialValue: _clamp(_asDouble(_lastValue) ?? 0),
    );
  }

  @override
  void didUpdateWidget(covariant _ZfaSliderField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.binding?.value;
    if (next != _lastValue) {
      _lastValue = next;
      _controller.value = _clamp(_asDouble(next) ?? 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _clamp(double value) {
    final min = widget.node.min ?? 0;
    final max = widget.node.max ?? 1;
    return max <= min ? min : value.clamp(min, max);
  }

  /// The slider's division count for the wire [InteractiveUiNode.step].
  ///
  /// The wire `step` is a value increment, while `ShadSlider` divides the
  /// range into equal parts: the count is rounded, so a range that does not
  /// divide evenly (e.g. `[0, 1]` with step `0.3` → 3 divisions) renders an
  /// effective step that approximates the wire one.
  int? _divisions() {
    final min = widget.node.min ?? 0;
    final max = widget.node.max ?? 1;
    final step = widget.node.step;
    if (step == null || step <= 0 || max <= min) return null;
    final count = ((max - min) / step).round();
    return count > 0 ? count : null;
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.node.label;
    final binding = widget.binding;
    return MergeSemantics(
      child: Semantics(
        label: label,
        value: binding?.text ?? '',
        enabled: widget.enabled,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: ShadSlider(
            controller: _controller,
            enabled: widget.enabled && binding != null,
            min: widget.node.min,
            max: widget.node.max,
            divisions: _divisions(),
            label: label,
            onChanged: binding == null
                ? null
                : (value) => binding.writeText('$value'),
          ),
        ),
      ),
    );
  }
}

/// The foundation placeholder for an interactive node with no renderer type.
class ZfaPlaceholderNode extends StatelessWidget {
  /// Creates a placeholder for [node].
  const ZfaPlaceholderNode({
    super.key,
    required this.node,
    this.enabled = true,
  });

  /// The node being rendered.
  final InteractiveUiNode node;

  /// Whether the node reports itself enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      enabled: enabled,
      child: Text('[interactive: ${node.contractId}]'),
    );
  }
}

// ── shared plumbing ──────────────────────────────────────────────────────────

/// Resolves [InteractiveUiNode.enabledWhen] reactively and folds it into the
/// node's static `enabled`.
///
/// The expression is compiled once per source; `ui:` references read the
/// host's UI-state binder, `store:`/`domain:` references bind through the
/// render resolver. The effect subscribes to the compiled computed, so a state
/// patch re-evaluates the expression and rebuilds only this node.
class _EnabledWhen extends StatefulWidget {
  const _EnabledWhen({
    required this.context,
    required this.node,
    required this.builder,
  });

  final UiRenderContext context;
  final InteractiveUiNode node;
  final Widget Function(BuildContext context, bool enabled) builder;

  @override
  State<_EnabledWhen> createState() => _EnabledWhenState();
}

class _EnabledWhenState extends State<_EnabledWhen> {
  final Map<String, ZfaBoundSignal> _references = <String, ZfaBoundSignal>{};
  ZfaEffect? _effect;
  bool _expressionValue = true;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(covariant _EnabledWhen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.enabledWhen != widget.node.enabledWhen ||
        oldWidget.context.uiState != widget.context.uiState ||
        oldWidget.context.resolver != widget.context.resolver) {
      _detach();
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _attach() {
    final source = widget.node.enabledWhen;
    if (source == null) {
      _expressionValue = true;
      return;
    }
    final expression = UiExpressionEvaluator(
      owner: this,
      resolve: _resolve,
    ).compile(source);
    _expressionValue = expression.value.value;
    _effect = ZfaEffect(this, () {
      final next = expression.value.value;
      if (next == _expressionValue) return;
      _expressionValue = next;
      if (mounted) setState(() {});
    });
  }

  void _detach() {
    _effect?.dispose();
    _effect = null;
    for (final reference in _references.values) {
      reference.dispose();
    }
    _references.clear();
  }

  Object? _resolve(String reference) {
    if (reference.startsWith('ui:')) {
      return widget.context.uiState?.read(reference);
    }
    final resolver = widget.context.resolver;
    if (resolver == null) return null;
    return _references
        .putIfAbsent(reference, () => resolver.bind(reference))
        .value;
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, widget.node.enabled && _expressionValue);
  }
}

/// Rebuilds its subtree when a registered two-way binding's value changes.
///
/// The effect is owned by this element, so it is released when the element is
/// disposed; a sibling field's patch recomputes the read but only a change of
/// the bound slice rebuilds.
class _BindObserver extends StatefulWidget {
  const _BindObserver({required this.binding, required this.builder});

  final ZfaUiStateBinding? binding;
  final Widget Function(BuildContext context, ZfaUiStateBinding? binding)
  builder;

  @override
  State<_BindObserver> createState() => _BindObserverState();
}

class _BindObserverState extends State<_BindObserver> {
  ZfaEffect? _effect;
  bool _ready = false;
  Object? _lastValue;

  @override
  void initState() {
    super.initState();
    _attach();
    _ready = true;
  }

  @override
  void didUpdateWidget(covariant _BindObserver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.binding != widget.binding) {
      _detach();
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _attach() {
    final binding = widget.binding;
    if (binding == null) return;
    _lastValue = binding.value;
    _effect = ZfaEffect(this, () {
      final next = binding.value;
      // Reading the value subscribes to the UI-state root, so a sibling
      // field's write re-runs this effect; only a change of the bound slice
      // rebuilds the subtree.
      if (next == _lastValue) return;
      _lastValue = next;
      if (_ready && mounted) setState(() {});
    });
  }

  void _detach() {
    _effect?.dispose();
    _effect = null;
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, widget.binding);
}

TextInputType _keyboardType(String? valueType) => switch (valueType) {
  'double' || 'int' => const TextInputType.numberWithOptions(
    signed: true,
    decimal: true,
  ),
  'dateTime' => TextInputType.datetime,
  _ => TextInputType.text,
};

double? _asDouble(Object? value) => switch (value) {
  final num number => number.toDouble(),
  final String text => double.tryParse(text),
  _ => null,
};
