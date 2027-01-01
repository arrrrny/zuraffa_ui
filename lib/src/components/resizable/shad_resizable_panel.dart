part of '../resizable.dart';

class ShadResizablePanel extends StatelessWidget {
  /// {@macro ShadResizablePanel}
  const ShadResizablePanel({
    super.key,
    required this.id,
    required this.child,
    required this.defaultSize,
    this.minSize = 0.0,
    this.maxSize = 1.0,
    this.pixelSize,
    this.collapsible = false,
  }) : assert(
         pixelSize == null || pixelSize >= 0,
         'pixelSize must be greater than or equal to 0',
       ),
       assert(
         minSize >= 0,
         'minSize must be greater than or equal to 0',
       ),
       assert(
         maxSize >= 0,
         'maxSize must be greater than or equal to 0',
       ),
       assert(
         minSize <= maxSize,
         'minSize must be less than or equal to maxSize',
       ),
       assert(
         defaultSize >= minSize && defaultSize <= maxSize,
         'defaultSize must be greater than or equal to minSize and less than'
         ' or equal to maxSize',
       );

  /// {@template ShadResizablePanel.id}
  /// The unique identifier for the panel.
  /// This ID must be unique among all panels in the group to ensure proper
  /// management and resizing behavior.
  /// {@endtemplate}
  final Object id;

  /// {@template ShadResizablePanel.child}
  /// The child widget displayed within the panel.
  /// This can be any widget that represents the content of the panel.
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadResizablePanel.defaultSize}
  /// The default size of the panel when it is first displayed.
  /// This value must be between [minSize] and [maxSize].
  /// {@endtemplate}
  final double defaultSize;

  /// {@template ShadResizablePanel.minSize}
  /// The minimum size the panel can be resized to.
  /// This value must be greater than or equal to 0.
  /// {@endtemplate}
  final double minSize;

  /// {@template ShadResizablePanel.maxSize}
  /// The maximum size the panel can be resized to.
  /// This value must be greater than or equal to 0.
  /// {@endtemplate}
  final double maxSize;

  /// A fixed pixel extent, when the panel is pixel-locked.
  ///
  /// The panel keeps exactly this many logical pixels whatever the group's
  /// size, and a divider touching it does not resize it.
  final double? pixelSize;

  /// Whether a double-tap of the divider can collapse this panel to zero
  /// (and expand it back to its default size).
  final bool collapsible;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }
}
