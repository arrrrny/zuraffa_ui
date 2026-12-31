part of '../textarea.dart';

class _ShadTextareaState extends State<ShadTextarea> {
  late double _textareaHeight;
  FocusNode? _focusNode;

  FocusNode get focusNode => widget.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();
    _textareaHeight = widget.minHeight;
    if (widget.focusNode == null) {
      _focusNode = FocusNode();
    }
  }

  @override
  void didUpdateWidget(covariant ShadTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      // Keep the invariant `_focusNode != null <=> widget.focusNode == null`.
      if (widget.focusNode == null) {
        // External -> null: take over an internal node; the old external node
        // is parent-owned and must not be disposed here.
        _focusNode = FocusNode();
      } else {
        // null -> external (or external -> external): drop the state-owned
        // internal node; the widget's own node is used from now on.
        _focusNode?.dispose();
        _focusNode = null;
      }
    }
    final clamped = _textareaHeight.clamp(widget.minHeight, widget.maxHeight);
    if (clamped != _textareaHeight) {
      setState(() => _textareaHeight = clamped);
      widget.onHeightChanged?.call(clamped);
    }
  }

  @override
  void dispose() {
    _focusNode?.dispose();
    super.dispose();
  }

  /// Handles the drag gesture to resize the textarea.
  ///
  /// Updates [_textareaHeight] based on the vertical drag delta
  /// and clamps the result
  void _handleResize(DragUpdateDetails details) {
    focusNode.requestFocus();
    final newHeight = (_textareaHeight + details.delta.dy).clamp(
      widget.minHeight,
      widget.maxHeight,
    );
    if (newHeight != _textareaHeight) {
      setState(() => _textareaHeight = newHeight);
      widget.onHeightChanged?.call(newHeight);
    }
  }

  /// Calculates the number of visible text lines that can fit in
  /// the current [_textareaHeight], based on the given [TextStyle].
  ///
  /// Falls back to the theme's [Theme.of(context).textTheme.bodyMedium] style
  /// or a default
  /// size of 14px and line height of 20/14 if not provided.
  ///
  /// Returns a clamped value between 1 and 100.
  int _calculateLineCount(TextStyle style) {
    final fontSize = style.fontSize ?? 14;
    final heightFactor = style.height ?? 20 / 14;
    final lineHeight = fontSize * heightFactor;
    return (_textareaHeight / lineHeight).floor().clamp(1, 100);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final effectiveTextStyle = theme.textTheme.muted
        .copyWith(
          color: theme.colorScheme.foreground,
        )
        .merge(theme.textareaTheme.style)
        .merge(widget.style);

    final lineCount = _calculateLineCount(effectiveTextStyle);

    final effectiveDecoration =
        (theme.textareaTheme.decoration ?? const ShadDecoration()).merge(
          widget.decoration,
        );

    final effectivePadding =
        widget.padding ??
        theme.inputTheme.padding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    final effectiveInputPadding =
        widget.inputPadding ?? theme.inputTheme.inputPadding ?? EdgeInsets.zero;

    final effectivePlaceholderStyle = theme.textTheme.muted
        .merge(theme.inputTheme.placeholderStyle)
        .merge(widget.placeholderStyle);

    final effectivePlaceholderAlignment =
        widget.placeholderAlignment ??
        theme.inputTheme.placeholderAlignment ??
        AlignmentDirectional.topStart;

    final effectiveAlignment =
        widget.alignment ??
        theme.inputTheme.alignment ??
        AlignmentDirectional.topStart;

    final effectiveMainAxisAlignment =
        widget.mainAxisAlignment ??
        theme.inputTheme.mainAxisAlignment ??
        MainAxisAlignment.start;

    final effectiveCrossAxisAlignment =
        widget.crossAxisAlignment ??
        theme.inputTheme.crossAxisAlignment ??
        CrossAxisAlignment.center;
    final effectiveMouseCursor =
        widget.mouseCursor ?? WidgetStateMouseCursor.textable;

    final effectiveGap = widget.gap ?? theme.inputTheme.gap ?? 8.0;

    final textScaler = MediaQuery.textScalerOf(context);

    final maxFontSize = math.max(
      (effectivePlaceholderStyle.fontSize ?? 0) *
          (effectivePlaceholderStyle.height ?? 0),
      (effectiveTextStyle.fontSize ?? 0) * (effectiveTextStyle.height ?? 0),
    );
    final maxFontSizeScaled = textScaler.scale(maxFontSize);

    final effectiveConstraints =
        widget.constraints ??
        BoxConstraints(
          minHeight: maxFontSizeScaled,
        );

    final effectiveScrollbarPadding =
        widget.scrollbarPadding ??
        theme.textareaTheme.scrollbarPadding ??
        const EdgeInsets.only(bottom: 10);

    return Stack(
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: ShadInput(
            editableTextSize: Size(double.infinity, _textareaHeight),
            initialValue: widget.initialValue,
            controller: widget.controller,
            focusNode: focusNode,
            placeholder: widget.placeholder,
            placeholderAlignment: effectivePlaceholderAlignment,
            alignment: effectiveAlignment,
            maxLength: widget.maxLength,
            maxLines: lineCount,
            minLines: lineCount,
            keyboardType: TextInputType.multiline,
            readOnly: widget.readOnly,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
            onEditingComplete: widget.onEditingComplete,
            onSubmitted: widget.onSubmitted,
            onAppPrivateCommand: widget.onAppPrivateCommand,
            style: effectiveTextStyle,
            strutStyle: widget.strutStyle,
            textAlign: widget.textAlign,
            textDirection: widget.textDirection,
            showCursor: widget.showCursor,
            cursorWidth: widget.cursorWidth,
            cursorHeight: widget.cursorHeight,
            cursorRadius: widget.cursorRadius,
            cursorOpacityAnimates: widget.cursorOpacityAnimates,
            cursorColor: widget.cursorColor,
            selectionHeightStyle: widget.selectionHeightStyle,
            selectionWidthStyle: widget.selectionWidthStyle,
            keyboardAppearance: widget.keyboardAppearance,
            scrollPadding: widget.scrollPadding,
            dragStartBehavior: widget.dragStartBehavior,
            enableInteractiveSelection: widget.enableInteractiveSelection,
            selectionControls: widget.selectionControls,
            onPressed: widget.onPressed,
            onPressedAlwaysCalled: widget.onPressedAlwaysCalled,
            onPressedOutside: widget.onPressedOutside,
            mouseCursor: effectiveMouseCursor,
            scrollController: widget.scrollController,
            scrollPhysics: widget.scrollPhysics,
            contentInsertionConfiguration: widget.contentInsertionConfiguration,
            clipBehavior: widget.clipBehavior,
            restorationId: widget.restorationId,
            scribbleEnabled: widget.scribbleEnabled,
            stylusHandwritingEnabled: widget.stylusHandwritingEnabled,
            enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
            contextMenuBuilder: widget.contextMenuBuilder,
            spellCheckConfiguration: widget.spellCheckConfiguration,
            magnifierConfiguration: widget.magnifierConfiguration,
            selectionColor: widget.selectionColor,
            padding: effectivePadding,
            decoration: effectiveDecoration,
            mainAxisAlignment: effectiveMainAxisAlignment,
            crossAxisAlignment: effectiveCrossAxisAlignment,
            placeholderStyle: effectivePlaceholderStyle,
            inputPadding: effectiveInputPadding,
            gap: effectiveGap,
            constraints: effectiveConstraints,
            groupId: widget.groupId,
            undoController: widget.undoController,
            scrollbarPadding: effectiveScrollbarPadding,
            keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
            top: widget.top,
            bottom: widget.bottom,
            leading: widget.leading,
            trailing: widget.trailing,
            onLineCountChange: widget.onLineCountChange,
            verticalGap: widget.verticalGap,
            useBrowserContextMenu: widget.useBrowserContextMenu,
            onPasteFiles: widget.onPasteFiles,
            onPasteFilesError: widget.onPasteFilesError,
          ),
        ),
        if (widget.resizable)
          Positioned(
            bottom: 2,
            right: 2,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeUpDown,
              child: GestureDetector(
                onPanUpdate: _handleResize,
                behavior: HitTestBehavior.translucent,
                child: widget.resizeHandleBuilder != null
                    ? Builder(builder: widget.resizeHandleBuilder!)
                    : const ShadDefaultResizeGrip(),
              ),
            ),
          ),
      ],
    );
  }
}

/// A small visual grip used to indicate that the [ShadTextarea]
/// is resizable by the user.
///
/// This widget appears in the bottom-right corner and allows
/// the user to drag and resize the textarea vertically.
class ShadDefaultResizeGrip extends StatelessWidget {
  const ShadDefaultResizeGrip({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return SizedBox(
      width: 8,
      height: 8,
      child: CustomPaint(
        painter: ShadResizeGripPainter(color: theme.colorScheme.ring),
      ),
    );
  }
}

/// A customizable painter for drawing diagonal resize grip lines,
/// typically used in the bottom-right corner of a resizable widget.
class ShadResizeGripPainter extends CustomPainter {
  /// Creates a painter that draws multiple diagonal lines to represent a resize
  /// grip.
  ///
  /// - [color]: The color of the lines.
  /// - [strokeWidth]: Thickness of each grip line. Default is 0.8.
  /// - [lineCount]: Number of diagonal lines to draw. Default is 3.
  /// - [spacing]: Spacing between each line. Default is 4.0.
  const ShadResizeGripPainter({
    required this.color,
    this.strokeWidth = 0.8,
    this.lineCount = 3,
    this.spacing = 4.0,
  });

  /// The color of the grip lines.
  final Color color;

  /// The thickness of the lines.
  final double strokeWidth;

  /// The number of diagonal lines in the grip.
  final int lineCount;

  /// The spacing between each grip line.
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;

    for (var i = 0; i < lineCount; i++) {
      final offset = spacing * i;
      canvas.drawLine(
        Offset(size.width - offset, size.height),
        Offset(size.width, size.height - offset),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ShadResizeGripPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.lineCount != lineCount ||
        oldDelegate.spacing != spacing;
  }
}
