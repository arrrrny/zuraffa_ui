part of 'interactive_node_builders.dart';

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
