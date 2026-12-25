part of '../input.dart';

mixin _ShadInputStateHelpers on State<ShadInput>, RestorationMixin<ShadInput> {
  FocusNode? _focusNode;

  FocusNode get effectiveFocusNode =>
      widget.focusNode ??
      (_focusNode ??= FocusNode(canRequestFocus: !widget.readOnly));

  final hasFocus = ValueNotifier(false);

  RestorableTextEditingController? _controller;

  TextEditingController get effectiveController =>
      widget.controller ?? _controller!.value;

  bool _showSelectionHandles = false;

  final _groupId = UniqueKey();

  ScrollController? _scrollController;

  ScrollController get effectiveScrollController =>
      widget.scrollController ?? _scrollController!;

  bool get isScrollable {
    if (!effectiveScrollController.hasClients) {
      return false;
    }
    return effectiveScrollController.position.maxScrollExtent > 0;
  }

  void _registerController() {
    assert(_controller != null);
    registerForRestoration(_controller!, 'controller');
  }

  void _createLocalController([TextEditingValue? value]) {
    assert(_controller == null);
    _controller = value == null
        ? RestorableTextEditingController()
        : RestorableTextEditingController.fromValue(value);
    if (!restorePending) {
      _registerController();
    }
  }

  void onFocusChange() {
    hasFocus.value = effectiveFocusNode.hasFocus;
  }

  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  late _InputSelectionGestureDetectorBuilder _selectionGestureDetectorBuilder;

  bool get forcePressEnabled {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => true,
      _ => false,
    };
  }

  bool get selectionEnabled => widget.enableInteractiveSelection;

  @override
  String? get restorationId => widget.restorationId;

  EditableTextState? get _editableText => editableTextKey.currentState;

  bool get isMultiline => widget.maxLines != 1;

  void _handleSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final willShowSelectionHandles = _shouldShowSelectionHandles(cause);
    if (willShowSelectionHandles != _showSelectionHandles) {
      setState(() {
        _showSelectionHandles = willShowSelectionHandles;
      });
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
      case TargetPlatform.android:
        if (cause == SelectionChangedCause.longPress) {
          _editableText?.bringIntoView(selection.extent);
        }
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.fuchsia:
      case TargetPlatform.android:
        break;
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        if (cause == SelectionChangedCause.drag) {
          _editableText?.hideToolbar();
        }
    }
  }

  void _onPasteFiles(List<ShadClipboardItem> files) {
    if (!effectiveFocusNode.hasFocus) return;
    widget.onPasteFiles?.call(files);
  }

  void _onPasteFilesError(Object error) {
    if (!effectiveFocusNode.hasFocus) return;
    widget.onPasteFilesError?.call(error);
  }

  bool _shouldShowSelectionHandles(SelectionChangedCause? cause) {
    // When the text field is activated by something that doesn't trigger the
    // selection overlay, we shouldn't show the handles either.
    if (!_selectionGestureDetectorBuilder.shouldShowSelectionToolbar) {
      return false;
    }

    if (cause == SelectionChangedCause.keyboard) {
      return false;
    }

    if (widget.readOnly && effectiveController.selection.isCollapsed) {
      return false;
    }

    if (!widget.enabled) {
      return false;
    }

    if (cause == SelectionChangedCause.longPress ||
        cause == SelectionChangedCause.stylusHandwriting) {
      return true;
    }

    if (effectiveController.text.isNotEmpty) {
      return true;
    }

    return false;
  }

  int? _previousLineCount;

  void fireOnLineCountChange(
    String text, {
    required BoxConstraints constraints,
    required TextStyle effectiveTextStyle,
    required TextScaler textScaler,
    required double effectiveCursorWidth,
  }) {
    // Do nothing if the callback is null
    if (widget.onLineCountChange == null) {
      return;
    }
    final span = TextSpan(
      text: text,
      style: effectiveTextStyle,
    );
    final tp = TextPainter(
      text: span,
      textDirection: Directionality.of(
        context,
      ),
      textScaler: textScaler,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      textWidthBasis: widget.expands
          ? TextWidthBasis.parent
          : TextWidthBasis.longestLine,
    );
    // The default caret gap is 1 pixel, so we need to account for that
    const caretGap = 1;
    // default of TextField constructor
    tp.layout(
      maxWidth: constraints.maxWidth - caretGap - effectiveCursorWidth,
    );
    final numLines = tp.computeLineMetrics().length;
    // Only fire callback if line count changed
    if (numLines != _previousLineCount) {
      _previousLineCount = numLines;
      widget.onLineCountChange!(
        numLines,
      );
    }
  }
}
