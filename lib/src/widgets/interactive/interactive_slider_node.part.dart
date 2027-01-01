part of 'interactive_node_builders.dart';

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
