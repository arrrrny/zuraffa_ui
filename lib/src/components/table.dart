import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';

part 'table/cells.dart';
part 'table/state.dart';

/// Builder function for creating [ShadTableCell] widgets.
typedef ShadTableCellBuilder =
    ShadTableCell Function(
      BuildContext context,
      TableVicinity vicinity,
    );

/// {@template ShadTable}
/// A customizable table widget for displaying tabular data.
///
/// Supports on-demand cell building, fixed lists of cells, headers, footers,
/// and various interactions.
/// {@endtemplate}
class ShadTable extends StatefulWidget {
  /// Creates a [ShadTable] of widgets that are created on demand.
  ///
  /// This constructor is appropriate for table views with a large
  /// number of cells because the [builder] is called only for those
  /// cells that are actually visible.
  const ShadTable({
    super.key,
    required ShadTableCellBuilder this.builder,
    required this.columnCount,
    required this.rowCount,
    ShadTableCell Function(BuildContext context, int column)? header,
    ShadTableCell Function(BuildContext context, int column)? footer,
    this.columnBuilder,
    this.rowBuilder,
    this.rowSpanExtent,
    this.columnSpanExtent,
    this.rowSpanBackgroundDecoration,
    this.rowSpanForegroundDecoration,
    this.columnSpanBackgroundDecoration,
    this.columnSpanForegroundDecoration,
    this.onHoveredRowIndex,
    this.horizontalScrollController,
    this.verticalScrollController,
    this.pinnedRowCount,
    this.pinnedColumnCount,
    this.primary,
    this.diagonalDragBehavior,
    this.dragStartBehavior,
    this.keyboardDismissBehavior,
    this.verticalScrollPhysics,
    this.horizontalScrollPhysics,
    this.onRowTap,
    this.onColumnTap,
    this.supportedDevices,
    this.onRowTapDown,
    this.onRowTapUp,
    this.onRowTapCancel,
    this.onRowSecondaryTap,
    this.onRowSecondaryTapDown,
    this.onRowSecondaryTapUp,
    this.onRowSecondaryTapCancel,
    this.onColumnTapDown,
    this.onColumnTapUp,
    this.onColumnTapCancel,
    this.onColumnSecondaryTap,
    this.onColumnSecondaryTapDown,
    this.onColumnSecondaryTapUp,
    this.onColumnSecondaryTapCancel,
  }) : children = null,
       headerBuilder = header,
       footerBuilder = footer,
       header = null,
       footer = null;

  /// Creates a [ShadTable] from an explicit two dimensional array of
  /// [children].
  ///
  /// This constructor is appropriate for list views with a small number of
  /// children because constructing the [List] requires doing work for every
  /// child that could possibly be displayed in the list view instead of just
  /// those children that are actually visible.
  ShadTable.list({
    super.key,
    required Iterable<Iterable<ShadTableCell>> this.children,
    this.header,
    this.footer,
    this.columnBuilder,
    this.rowBuilder,
    this.rowSpanExtent,
    this.columnSpanExtent,
    this.rowSpanBackgroundDecoration,
    this.rowSpanForegroundDecoration,
    this.columnSpanBackgroundDecoration,
    this.columnSpanForegroundDecoration,
    this.onHoveredRowIndex,
    this.horizontalScrollController,
    this.verticalScrollController,
    this.pinnedRowCount,
    this.pinnedColumnCount,
    this.primary,
    this.diagonalDragBehavior,
    this.dragStartBehavior,
    this.keyboardDismissBehavior,
    this.verticalScrollPhysics,
    this.horizontalScrollPhysics,
    this.onRowTap,
    this.onColumnTap,
    this.supportedDevices,
    this.onRowTapDown,
    this.onRowTapUp,
    this.onRowTapCancel,
    this.onRowSecondaryTap,
    this.onRowSecondaryTapDown,
    this.onRowSecondaryTapUp,
    this.onRowSecondaryTapCancel,
    this.onColumnTapDown,
    this.onColumnTapUp,
    this.onColumnTapCancel,
    this.onColumnSecondaryTap,
    this.onColumnSecondaryTapDown,
    this.onColumnSecondaryTapUp,
    this.onColumnSecondaryTapCancel,
  }) : builder = null,
       assert(children.isNotEmpty, 'children cannot be empty'),
       headerBuilder = null,
       footerBuilder = null,
       columnCount = children.elementAt(0).length,
       rowCount = children.length;

  /// {@template ShadTable.headerBuilder}
  /// Builder function for creating header cells.
  /// {@endtemplate}
  final ShadTableCell Function(BuildContext context, int column)? headerBuilder;

  /// {@template ShadTable.footerBuilder}
  /// Builder function for creating footer cells.
  /// {@endtemplate}
  final ShadTableCell Function(BuildContext context, int column)? footerBuilder;

  /// {@template ShadTable.header}
  /// Explicit list of header cells.
  /// {@endtemplate}
  final Iterable<ShadTableCell>? header;

  /// {@template ShadTable.footer}
  /// Explicit list of footer cells.
  /// {@endtemplate}
  final Iterable<ShadTableCell>? footer;

  /// {@template ShadTable.builder}
  /// Builder function for creating table cells on demand.
  /// {@endtemplate}
  final ShadTableCellBuilder? builder;

  /// {@template ShadTable.columnCount}
  /// Number of columns in the table.
  /// {@endtemplate}
  final int columnCount;

  /// {@template ShadTable.rowCount}
  /// Number of rows in the table (excluding header and footer).
  /// {@endtemplate}
  final int rowCount;

  /// {@template ShadTable.children}
  /// Explicit 2D list of [ShadTableCell] widgets.
  /// {@endtemplate}
  final Iterable<Iterable<ShadTableCell>>? children;

  /// {@template ShadTable.columnBuilder}
  /// Builder for defining column properties.
  /// {@endtemplate}
  final TableSpanBuilder? columnBuilder;

  /// {@template ShadTable.rowBuilder}
  /// Builder for defining row properties.
  /// {@endtemplate}
  final TableSpanBuilder? rowBuilder;

  /// {@template ShadTable.rowSpanExtent}
  /// Function to define custom row span extents.
  /// {@endtemplate}
  final TableSpanExtent? Function(int row)? rowSpanExtent;

  /// {@template ShadTable.columnSpanExtent}
  /// Function to define custom column span extents.
  /// {@endtemplate}
  final TableSpanExtent? Function(int column)? columnSpanExtent;

  /// {@template ShadTable.rowSpanBackgroundDecoration}
  /// Function to define background decoration for rows.
  /// {@endtemplate}
  final TableSpanDecoration? Function(int row)? rowSpanBackgroundDecoration;

  /// {@template ShadTable.rowSpanForegroundDecoration}
  /// Function to define foreground decoration for rows.
  /// {@endtemplate}
  final TableSpanDecoration? Function(int row)? rowSpanForegroundDecoration;

  /// {@template ShadTable.columnSpanBackgroundDecoration}
  /// Function to define background decoration for columns.
  /// {@endtemplate}
  final TableSpanDecoration? Function(int column)?
  columnSpanBackgroundDecoration;

  /// {@template ShadTable.columnSpanForegroundDecoration}
  /// Function to define foreground decoration for columns.
  /// {@endtemplate}
  final TableSpanDecoration? Function(int column)?
  columnSpanForegroundDecoration;

  /// {@template ShadTable.onHoveredRowIndex}
  /// Callback for when a row is hovered, providing the row index.
  /// {@endtemplate}
  final ValueChanged<int?>? onHoveredRowIndex;

  /// {@template ShadTable.verticalScrollController}
  /// Controller for vertical scrolling.
  /// {@endtemplate}
  final ScrollController? verticalScrollController;

  /// {@template ShadTable.horizontalScrollController}
  /// Controller for horizontal scrolling.
  /// {@endtemplate}
  final ScrollController? horizontalScrollController;

  /// {@template ShadTable.pinnedRowCount}
  /// Number of pinned rows at the top.
  /// {@endtemplate}
  final int? pinnedRowCount;

  /// {@template ShadTable.pinnedColumnCount}
  /// Number of pinned columns at the start.
  /// {@endtemplate}
  final int? pinnedColumnCount;

  /// {@template ShadTable.primary}
  /// Whether this is the primary scroll view.
  /// {@endtemplate}
  final bool? primary;

  /// {@template ShadTable.diagonalDragBehavior}
  /// Drag behavior when dragging diagonally.
  /// {@endtemplate}
  final DiagonalDragBehavior? diagonalDragBehavior;

  /// {@template ShadTable.dragStartBehavior}
  /// Determines when a drag formally starts.
  /// {@endtemplate}
  final DragStartBehavior? dragStartBehavior;

  /// {@template ShadTable.keyboardDismissBehavior}
  /// Configures how the keyboard is dismissed when a drag starts.
  /// {@endtemplate}
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;

  /// {@template ShadTable.verticalScrollPhysics}
  /// Physics for vertical scrolling.
  /// {@endtemplate}
  final ScrollPhysics? verticalScrollPhysics;

  /// {@template ShadTable.horizontalScrollPhysics}
  /// Physics for horizontal scrolling.
  /// {@endtemplate}
  final ScrollPhysics? horizontalScrollPhysics;

  /// {@template ShadTable.onRowTap}
  /// Callback for tap gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowTap;

  /// {@template ShadTable.onRowTapDown}
  /// Callback for tap down gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowTapDown;

  /// {@template ShadTable.onRowTapUp}
  /// Callback for tap up gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowTapUp;

  /// {@template ShadTable.onRowTapCancel}
  /// Callback for tap cancel gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowTapCancel;

  /// {@template ShadTable.onRowSecondaryTap}
  /// Callback for secondary tap gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowSecondaryTap;

  /// {@template ShadTable.onRowSecondaryTapDown}
  /// Callback for secondary tap down gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowSecondaryTapDown;

  /// {@template ShadTable.onRowSecondaryTapUp}
  /// Callback for secondary tap up gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowSecondaryTapUp;

  /// {@template ShadTable.onRowSecondaryTapCancel}
  /// Callback for secondary tap cancel gestures on a row.
  /// {@endtemplate}
  final void Function(int row)? onRowSecondaryTapCancel;

  /// {@template ShadTable.onColumnTap}
  /// Callback for tap gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnTap;

  /// {@template ShadTable.onColumnTapDown}
  /// Callback for tap down gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnTapDown;

  /// {@template ShadTable.onColumnTapUp}
  /// Callback for tap up gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnTapUp;

  /// {@template ShadTable.onColumnTapCancel}
  /// Callback for tap cancel gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnTapCancel;

  /// {@template ShadTable.onColumnSecondaryTap}
  /// Callback for secondary tap gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnSecondaryTap;

  /// {@template ShadTable.onColumnSecondaryTapDown}
  /// Callback for secondary tap down gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnSecondaryTapDown;

  /// {@template ShadTable.onColumnSecondaryTapUp}
  /// Callback for secondary tap up gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnSecondaryTapUp;

  /// {@template ShadTable.onColumnSecondaryTapCancel}
  /// Callback for secondary tap cancel gestures on a column.
  /// {@endtemplate}
  final void Function(int column)? onColumnSecondaryTapCancel;

  /// The kind of devices that are allowed to be recognized.
  ///
  /// If set to null, events from all device types will be recognized. Defaults
  /// to null.
  final Set<PointerDeviceKind>? supportedDevices;

  @override
  State<ShadTable> createState() => _ShadTableState();
}
