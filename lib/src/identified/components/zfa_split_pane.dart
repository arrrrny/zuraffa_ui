import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/components/resizable.dart';
import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';

/// One pane of a [ZfaSplitPane].
@immutable
class ZfaSplitPanePanel {
  /// Creates a pane.
  const ZfaSplitPanePanel({
    required this.id,
    required this.child,
    required this.defaultSize,
    this.minSize = 0,
    this.maxSize = 1,
    this.pixelSize,
    this.collapsible = false,
  });

  /// Stable identity within the group.
  final Object id;

  /// The pane content.
  final Widget child;

  /// The initial share of the group's main axis, between [minSize] and
  /// [maxSize].
  final double defaultSize;

  /// The minimum share.
  final double minSize;

  /// The maximum share.
  final double maxSize;

  /// A fixed pixel extent: the pane is pixel-locked at this width/height and
  /// a touching divider does not resize it.
  final double? pixelSize;

  /// Whether a double-tap of a touching divider collapses this pane to zero
  /// (and expands it back).
  final bool collapsible;
}

/// Desktop split panes: a resizable group whose panes can be pixel-locked or
/// collapsed to zero.
///
/// A thin certified wrapper over [ShadResizablePanelGroup] that carries the
/// desktop-specific pane options; dragging a divider resizes the adjacent
/// panes, double-tapping a divider of a [ZfaSplitPanePanel.collapsible] pane
/// collapses it.
class ZfaSplitPane extends StatelessWidget with ZfaContract {
  /// Creates a split pane group.
  const ZfaSplitPane({
    super.key,
    required this.panels,
    this.axis = Axis.horizontal,
    this.dividerSize,
    this.showHandle,
    this.contractEnabled = true,
  });

  /// The panes, in main-axis order.
  final List<ZfaSplitPanePanel> panels;

  /// The axis the panes are split along.
  final Axis axis;

  /// The divider thickness.
  final double? dividerSize;

  /// Whether the resize handle is shown on the divider.
  final bool? showHandle;

  @override
  String get contractId => 'zfa.splitPane';

  @override
  final bool contractEnabled;

  @override
  Widget build(BuildContext context) {
    return ShadResizablePanelGroup(
      axis: axis,
      dividerSize: dividerSize,
      showHandle: showHandle,
      children: [
        for (final panel in panels)
          ShadResizablePanel(
            id: panel.id,
            defaultSize: panel.defaultSize,
            minSize: panel.minSize,
            maxSize: panel.maxSize,
            pixelSize: panel.pixelSize,
            collapsible: panel.collapsible,
            child: panel.child,
          ),
      ],
    );
  }
}
