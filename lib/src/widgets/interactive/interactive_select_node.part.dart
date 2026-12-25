part of 'interactive_node_builders.dart';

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
