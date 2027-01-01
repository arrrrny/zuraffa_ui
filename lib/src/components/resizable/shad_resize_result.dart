part of '../resizable.dart';

/// The result of resizing a panel
enum ShadResizeResult {
  success,
  failedLeading,
  failedTrailing,
}

/// The size information of a panel
class ShadPanelInfo {
  ShadPanelInfo({
    required this.id,
    required this.defaultSize,
    this.minSize = 0,
    this.maxSize = 0,
    this.pixelSize,
    this.collapsible = false,
  }) : _size = defaultSize,
       assert(
         minSize >= 0 && minSize <= 1.0,
         'minSize must be between 0 and 1',
       ),
       assert(
         maxSize >= 0 && maxSize <= 1.0,
         'maxSize must be between 0 and 1',
       ),
       assert(defaultSize >= 0 && defaultSize <= 1);

  double get size => _size;

  set size(double value) {
    if (value < minSize) throw Exception('Size must be greater than minSize');
    if (value > maxSize) throw Exception('Size must be less than maxSize');
    _size = value;
  }

  /// {@template ShadPanelInfo.defaultSize}
  /// The default size of the panel, which is set during initialization.
  /// Must be between [minSize] and [maxSize].
  /// {@endtemplate}
  final double defaultSize;

  /// {@template ShadPanelInfo.minSize}
  /// The minimum size the panel can be resized to.
  /// Must be between 0 and 1.
  /// {@endtemplate}
  final double minSize;

  /// {@template ShadPanelInfo.maxSize}
  /// The maximum size the panel can be resized to.
  /// Must be between 0 and 1.
  /// {@endtemplate}
  final double maxSize;

  /// {@template ShadPanelInfo.id}
  /// The unique identifier for the panel.
  /// This must be unique among all panels in the group.
  /// {@endtemplate}
  final Object id;

  /// A fixed pixel extent for the panel, when it is pixel-locked.
  ///
  /// A pixel-locked panel keeps exactly this many logical pixels regardless of
  /// the group's size; a divider touching it is inert, so a drag resizes the
  /// free neighbour instead of squeezing the locked panel.
  final double? pixelSize;

  /// Whether the panel can collapse to zero.
  ///
  /// A collapsible panel toggles between zero and its default size on a
  /// double-tap of its divider.
  final bool collapsible;
  double _size;

  @override
  String toString() {
    return '''ShadPanelInfo(size: $size, minSize: $minSize, maxSize: $maxSize, defaultSize: $defaultSize)''';
  }
}

/// {@template ShadResizablePanelGroup}
/// A widget that provides a group of resizable panels, allowing users to
/// adjust the size of each panel dynamically.
///
/// The [ShadResizablePanelGroup] manages multiple [ShadResizablePanel] widgets
/// and provides functionality to resize them by dragging dividers between them.
/// It supports both horizontal and vertical arrangements of panels, and allows
/// customization of the appearance and behavior of the dividers and handles.
///
/// This widget is useful for creating flexible layouts where users can adjust
/// the size of different sections of the UI according to their preferences.
/// {@endtemplate}
class ShadResizablePanelGroup extends StatefulWidget {
  /// {@macro ShadResizablePanelGroup}
  const ShadResizablePanelGroup({
    super.key,
    required this.children,
    this.axis = Axis.horizontal,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.mainAxisSize,
    this.textDirection,
    this.verticalDirection,
    this.controller,
    this.showHandle,
    this.handleIconData,
    this.handleIcon,
    this.dividerSize,
    this.dividerThickness,
    this.onDividerDoubleTap,
    this.resetOnDoubleTap,
    this.dividerColor,
    this.handleDecoration,
    this.handlePadding,
    this.handleSize,
  });

  /// {@template ShadResizablePanelGroup.axis}
  /// The axis along which the panels are arranged.
  /// Can be either [Axis.horizontal] or [Axis.vertical].
  /// {@endtemplate}
  final Axis axis;

  /// {@template ShadResizablePanelGroup.children}
  /// The list of resizable panels to be displayed in the group.
  /// Each panel must be a [ShadResizablePanel].
  /// {@endtemplate}
  final List<ShadResizablePanel> children;

  /// {@template ShadResizablePanelGroup.mainAxisAlignment}
  /// The alignment of the panels along the main axis.
  /// {@endtemplate}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@template ShadResizablePanelGroup.crossAxisAlignment}
  /// The alignment of the panels along the cross axis.
  /// {@endtemplate}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@template ShadResizablePanelGroup.mainAxisSize}
  /// The size of the main axis for the panels.
  /// {@endtemplate}
  final MainAxisSize? mainAxisSize;

  /// {@template ShadResizablePanelGroup.textDirection}
  /// The text direction for the panels' content.
  /// Can be set to [TextDirection.ltr] or [TextDirection.rtl].
  /// {@endtemplate}
  final TextDirection? textDirection;

  /// {@template ShadResizablePanelGroup.verticalDirection}
  /// The vertical direction for the panels' layout.
  /// Can be set to [VerticalDirection.down] or [VerticalDirection.up].
  /// {@endtemplate}
  final VerticalDirection? verticalDirection;

  /// {@template ShadResizablePanelGroup.controller}
  /// The controller that manages the resizable panels.
  /// If not provided, a new controller will be created.
  /// {@endtemplate}
  final ShadResizableController? controller;

  /// {@template ShadResizablePanelGroup.showHandle}
  /// Whether to show the resize handle between panels.
  /// {@endtemplate}
  final bool? showHandle;

  /// {@template ShadResizablePanelGroup.handleIconData}
  /// The icon data for the resize handle.
  /// {@endtemplate}
  final IconData? handleIconData;

  /// {@template ShadResizablePanelGroup.handleIcon}
  /// A custom widget to use as the resize handle.
  /// If provided, this will be displayed instead of the default icon.
  /// {@endtemplate}
  final Widget? handleIcon;

  /// {@template ShadResizablePanelGroup.dividerSize}
  /// The size of the divider between panels.
  /// {@endtemplate}
  final double? dividerSize;

  /// {@template ShadResizablePanelGroup.dividerThickness}
  /// The thickness of the divider between panels.
  /// {@endtemplate}
  final double? dividerThickness;

  /// {@template ShadResizablePanelGroup.onDividerDoubleTap}
  /// Callback function that is triggered when the divider is double-tapped.
  /// {@endtemplate}
  final VoidCallback? onDividerDoubleTap;

  /// {@template ShadResizablePanelGroup.resetOnDoubleTap}
  /// Whether to reset the panel sizes on double-tap of the divider.
  /// {@endtemplate}
  final bool? resetOnDoubleTap;

  /// {@template ShadResizablePanelGroup.dividerColor}
  /// The color of the divider between panels.
  /// {@endtemplate}
  final Color? dividerColor;

  /// {@template ShadResizablePanelGroup.handleDecoration}
  /// Custom decoration for the resize handle.
  /// {@endtemplate}
  final ShadDecoration? handleDecoration;

  /// {@template ShadResizablePanelGroup.handlePadding}
  /// Padding around the resize handle.
  /// {@endtemplate}
  final EdgeInsetsGeometry? handlePadding;

  /// {@template ShadResizablePanelGroup.handleSize}
  /// The size of the resize handle icon.
  /// {@endtemplate}
  final double? handleSize;

  @override
  ShadResizablePanelGroupState createState() => ShadResizablePanelGroupState();
}
