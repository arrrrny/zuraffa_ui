part of '../table.dart';

class _ShadTableState extends State<ShadTable> {
  final hoveredRowIndex = ValueNotifier<int?>(null);

  /// This is a workaround to avoid rebuilding the same row when the pointer
  /// doesn't move, because when you call setState, the onExit callback is
  /// called, even if the pointer is still hovering, and the onEnter callback is
  /// called again, causing an infinite loop.
  Offset? previousPointerOffset;

  int get effectiveRowCount =>
      widget.rowCount +
      (widget.header != null || widget.headerBuilder != null ? 1 : 0) +
      (widget.footer != null || widget.footerBuilder != null ? 1 : 0);

  @override
  void initState() {
    super.initState();
    hoveredRowIndex.addListener(() {
      widget.onHoveredRowIndex?.call(hoveredRowIndex.value);
    });
  }

  @override
  void dispose() {
    hoveredRowIndex.dispose();
    super.dispose();
  }

  TableSpan _buildColumnSpan(int index) {
    final gestureSettings = MediaQuery.maybeGestureSettingsOf(context);
    final requestedColumnSpanExtent = widget.columnSpanExtent?.call(index);
    final effectiveColumnSpanExtent =
        requestedColumnSpanExtent ?? const FixedTableSpanExtent(100);

    return TableSpan(
      extent: effectiveColumnSpanExtent,
      backgroundDecoration: widget.columnSpanBackgroundDecoration?.call(index),
      foregroundDecoration: widget.columnSpanForegroundDecoration?.call(index),
      recognizerFactories: {
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              () => TapGestureRecognizer(
                debugOwner: this,
                supportedDevices: widget.supportedDevices,
              ),
              (TapGestureRecognizer instance) {
                if (widget.onColumnTap != null) {
                  instance.onTap = () => widget.onColumnTap!(index);
                }
                if (widget.onColumnTapDown != null) {
                  instance.onTapDown = (d) => widget.onColumnTapDown!(index);
                }
                if (widget.onColumnTapUp != null) {
                  instance.onTapUp = (d) => widget.onColumnTapUp!(index);
                }
                if (widget.onColumnTapCancel != null) {
                  instance.onTapCancel = () => widget.onColumnTapCancel!(index);
                }
                if (widget.onColumnSecondaryTap != null) {
                  instance.onSecondaryTap = () =>
                      widget.onColumnSecondaryTap!(index);
                }
                if (widget.onColumnSecondaryTapDown != null) {
                  instance.onSecondaryTapDown = (d) =>
                      widget.onColumnSecondaryTapDown!(index);
                }
                if (widget.onColumnSecondaryTapUp != null) {
                  instance.onSecondaryTapUp = (d) =>
                      widget.onColumnSecondaryTapUp!(index);
                }
                if (widget.onColumnSecondaryTapCancel != null) {
                  instance.onSecondaryTapCancel = () =>
                      widget.onColumnSecondaryTapCancel!(index);
                }

                instance
                  ..gestureSettings = gestureSettings
                  ..supportedDevices = widget.supportedDevices;
              },
            ),
      },
      cursor: widget.onColumnTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
    );
  }

  TableSpan _buildRowSpan(int index, int effectiveRowCount) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    final gestureSettings = MediaQuery.maybeGestureSettingsOf(context);
    final isLast = index == effectiveRowCount - 1;
    final isFooter =
        isLast && (widget.footer != null || widget.footerBuilder != null);

    final requestedRowSpanExtent = widget.rowSpanExtent?.call(index);
    final effectiveRowSpanExtent =
        requestedRowSpanExtent ?? const FixedTableSpanExtent(48);

    return TableSpan(
      backgroundDecoration:
          widget.rowSpanBackgroundDecoration?.call(index) ??
          TableSpanDecoration(
            color: hoveredRowIndex.value == index
                ? colorScheme.muted.withValues(alpha: isFooter ? 1 : .5)
                : isFooter
                ? colorScheme.muted.withValues(alpha: .5)
                : null,
            border: TableSpanBorder(
              trailing: isLast
                  ? BorderSide.none
                  : BorderSide(color: colorScheme.border),
            ),
          ),
      foregroundDecoration: widget.rowSpanForegroundDecoration?.call(index),
      extent: effectiveRowSpanExtent,
      onEnter: (p) {
        previousPointerOffset = p.position;
        hoveredRowIndex.value = index;
      },
      onExit: (p) {
        if (!mounted) return;
        if (previousPointerOffset == p.position) return;
        hoveredRowIndex.value = null;
      },
      recognizerFactories: {
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              () => TapGestureRecognizer(
                debugOwner: this,
                supportedDevices: widget.supportedDevices,
              ),
              (TapGestureRecognizer instance) {
                if (widget.onRowTap != null) {
                  instance.onTap = () => widget.onRowTap!(index);
                }
                if (widget.onRowTapDown != null) {
                  instance.onTapDown = (d) => widget.onRowTapDown!(index);
                }
                if (widget.onRowTapUp != null) {
                  instance.onTapUp = (d) => widget.onRowTapUp!(index);
                }
                if (widget.onRowTapCancel != null) {
                  instance.onTapCancel = () => widget.onRowTapCancel!(index);
                }
                if (widget.onRowSecondaryTap != null) {
                  instance.onSecondaryTap = () =>
                      widget.onRowSecondaryTap!(index);
                }
                if (widget.onRowSecondaryTapDown != null) {
                  instance.onSecondaryTapDown = (d) =>
                      widget.onRowSecondaryTapDown!(index);
                }
                if (widget.onRowSecondaryTapUp != null) {
                  instance.onSecondaryTapUp = (d) =>
                      widget.onRowSecondaryTapUp!(index);
                }
                if (widget.onRowSecondaryTapCancel != null) {
                  instance.onSecondaryTapCancel = () =>
                      widget.onRowSecondaryTapCancel!(index);
                }

                instance
                  ..gestureSettings = gestureSettings
                  ..supportedDevices = widget.supportedDevices;
              },
            ),
      },
      cursor: widget.onRowTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final effectiveRowBuilder =
        widget.rowBuilder ??
        theme.tableTheme.rowBuilder ??
        (i) => _buildRowSpan(i, effectiveRowCount);

    final effectiveColumnBuilder =
        widget.columnBuilder ??
        theme.tableTheme.columnBuilder ??
        _buildColumnSpan;

    final effectivePinnedRowCount = widget.pinnedRowCount ?? 0;
    final effectivePinnedColumnCount = widget.pinnedColumnCount ?? 0;
    final effectivePrimary = widget.primary;

    final effectiveDiagonalDragBehavior =
        widget.diagonalDragBehavior ??
        theme.tableTheme.diagonalDragBehavior ??
        DiagonalDragBehavior.none;

    final effectiveDragStartBehavior =
        widget.dragStartBehavior ??
        theme.tableTheme.dragStartBehavior ??
        DragStartBehavior.start;

    final effectiveKeyboardDismissBehavior =
        widget.keyboardDismissBehavior ??
        theme.tableTheme.keyboardDismissBehavior ??
        ScrollViewKeyboardDismissBehavior.manual;

    final textDirection = Directionality.of(context);

    return ValueListenableBuilder(
      valueListenable: hoveredRowIndex,
      builder: (context, value, child) {
        if (widget.children != null) {
          return TableView.list(
            primary: effectivePrimary,
            diagonalDragBehavior: effectiveDiagonalDragBehavior,
            dragStartBehavior: effectiveDragStartBehavior,
            keyboardDismissBehavior: effectiveKeyboardDismissBehavior,
            columnBuilder: effectiveColumnBuilder,
            rowBuilder: effectiveRowBuilder,
            verticalDetails: ScrollableDetails.vertical(
              controller: widget.verticalScrollController,
              physics: widget.verticalScrollPhysics,
            ),
            horizontalDetails: ScrollableDetails.horizontal(
              controller: widget.horizontalScrollController,
              physics: widget.horizontalScrollPhysics,
              reverse: textDirection == TextDirection.rtl,
            ),
            cells: [
              if (widget.header != null) widget.header!.toList(),
              ...widget.children!.map((e) => e.toList()),
              if (widget.footer != null) widget.footer!.toList(),
            ],
            pinnedRowCount: effectivePinnedRowCount,
            pinnedColumnCount: effectivePinnedColumnCount,
          );
        }
        return TableView.builder(
          primary: effectivePrimary,
          diagonalDragBehavior: effectiveDiagonalDragBehavior,
          dragStartBehavior: effectiveDragStartBehavior,
          keyboardDismissBehavior: effectiveKeyboardDismissBehavior,
          verticalDetails: ScrollableDetails.vertical(
            controller: widget.verticalScrollController,
            physics: widget.verticalScrollPhysics,
          ),
          horizontalDetails: ScrollableDetails.horizontal(
            controller: widget.horizontalScrollController,
            physics: widget.horizontalScrollPhysics,
            reverse: textDirection == TextDirection.rtl,
          ),
          cellBuilder: (context, index) {
            if (widget.headerBuilder != null && index.row == 0) {
              return widget.headerBuilder!(context, index.column);
            }
            if (widget.footerBuilder != null &&
                index.row == effectiveRowCount - 1) {
              return widget.footerBuilder!(context, index.column);
            }

            final realVicinity = TableVicinity(
              row: widget.headerBuilder != null ? index.row - 1 : index.row,
              column: index.column,
            );

            return widget.builder!(context, realVicinity);
          },
          columnCount: widget.columnCount,
          columnBuilder: effectiveColumnBuilder,
          rowCount: effectiveRowCount,
          rowBuilder: effectiveRowBuilder,
          pinnedRowCount: effectivePinnedRowCount,
          pinnedColumnCount: effectivePinnedColumnCount,
        );
      },
    );
  }
}
