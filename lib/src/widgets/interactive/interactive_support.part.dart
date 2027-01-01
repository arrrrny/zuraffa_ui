part of 'interactive_node_builders.dart';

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
  UiExpression? _expression;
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
        oldWidget.context.resolver != widget.context.resolver ||
        // No host resolver: the document-scoped fallback is what `local:`
        // binds through, and a new document is a new fallback.
        oldWidget.context.bindingResolver != widget.context.bindingResolver) {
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
    _expression = expression;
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
    _expression?.dispose();
    _expression = null;
    for (final reference in _references.values) {
      reference.dispose();
    }
    _references.clear();
  }

  Object? _resolve(String reference) {
    if (reference.startsWith('ui:')) {
      return widget.context.uiState?.read(reference);
    }
    // The host's resolver owns every scheme; without one a `local:` reference
    // still resolves against the document's own JSON (see
    // [UiRenderContext.bindingResolverFor]).
    final resolver = widget.context.bindingResolverFor(reference);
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

/// The attach lifecycle of [_BindObserverState].
///
/// A [ZfaEffect] runs its callback synchronously when it is created, which is
/// inside `initState` for the first run: a `setState` there would mark the
/// element while it is being built, so only runs after the widget is ready
/// rebuild.
enum _BindLifecycle { attaching, ready }

class _BindObserverState extends State<_BindObserver> {
  ZfaEffect? _effect;
  _BindLifecycle _lifecycle = _BindLifecycle.attaching;
  Object? _lastValue;

  @override
  void initState() {
    super.initState();
    _attach();
    _lifecycle = _BindLifecycle.ready;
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
      if (_lifecycle == _BindLifecycle.ready && mounted) setState(() {});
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
