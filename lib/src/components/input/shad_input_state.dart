part of '../input.dart';

class ShadInputState extends State<ShadInput>
    with RestorationMixin
    implements TextSelectionGestureDetectorBuilderDelegate {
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

  @override
  void initState() {
    super.initState();
    effectiveFocusNode.addListener(onFocusChange);

    if (widget.controller == null) {
      _createLocalController(TextEditingValue(text: widget.initialValue ?? ''));
    }
    if (widget.scrollController == null) _scrollController = ScrollController();
    if (widget.onPasteFiles != null && kIsWeb) {
      addPasteFilesListener(_onPasteFiles);
    }
    if (widget.onPasteFilesError != null && kIsWeb) {
      addPasteFilesErrorListener(_onPasteFilesError);
    }
  }

  @override
  void didUpdateWidget(ShadInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(onFocusChange);
      if (oldWidget.focusNode == null) {
        // The internal node is no longer in use: it is ours to dispose.
        _focusNode?.dispose();
        _focusNode = null;
      }
      if (widget.focusNode == null) {
        _focusNode = FocusNode(canRequestFocus: !widget.readOnly);
      }
      effectiveFocusNode.addListener(onFocusChange);
      onFocusChange();
    }
    if (widget.controller == null && oldWidget.controller != null) {
      _createLocalController(oldWidget.controller!.value);
    } else if (widget.controller != null && oldWidget.controller == null) {
      unregisterFromRestoration(_controller!);
      _controller!.dispose();
      _controller = null;
    }

    if (widget.scrollController != oldWidget.scrollController) {
      if (oldWidget.scrollController == null) {
        _scrollController?.dispose();
        _scrollController = null;
      }
      if (widget.scrollController == null) {
        _scrollController = ScrollController();
      }
    }

    if (kIsWeb && widget.onPasteFiles != oldWidget.onPasteFiles) {
      if (oldWidget.onPasteFiles != null) {
        removePasteFilesListener(_onPasteFiles);
      }
      if (widget.onPasteFiles != null) {
        addPasteFilesListener(_onPasteFiles);
      }
    }

    if (kIsWeb && widget.onPasteFilesError != oldWidget.onPasteFilesError) {
      if (oldWidget.onPasteFilesError != null) {
        removePasteFilesErrorListener(_onPasteFilesError);
      }
      if (widget.onPasteFilesError != null) {
        addPasteFilesErrorListener(_onPasteFilesError);
      }
    }

    if (widget.readOnly != oldWidget.readOnly) {
      effectiveFocusNode.canRequestFocus = !widget.readOnly;
      if (effectiveFocusNode.hasFocus &&
          effectiveController.selection.isCollapsed) {
        _showSelectionHandles = !widget.readOnly;
      }
    }
  }

  @override
  void dispose() {
    effectiveFocusNode.removeListener(onFocusChange);
    if (kIsWeb && widget.onPasteFiles != null) {
      removePasteFilesListener(_onPasteFiles);
    }
    if (kIsWeb && widget.onPasteFilesError != null) {
      removePasteFilesErrorListener(_onPasteFilesError);
    }
    if (widget.focusNode == null) effectiveFocusNode.dispose();
    _controller?.dispose();
    _scrollController?.dispose();
    hasFocus.dispose();
    super.dispose();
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

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  late final _selectionGestureDetectorBuilder =
      _InputSelectionGestureDetectorBuilder(state: this);

  @override
  bool get forcePressEnabled {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => true,
      _ => false,
    };
  }

  @override
  bool get selectionEnabled => widget.enableInteractiveSelection;

  @override
  String? get restorationId => widget.restorationId;

  EditableTextState? get _editableText => editableTextKey.currentState;

  bool get isMultiline => widget.maxLines != 1;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (_controller != null) _registerController();
  }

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

  static Widget defaultContextMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    final l = ShadLocalizations.of(context);
    final textValue = editableTextState.textEditingValue;
    final selection = textValue.selection;
    final hasSelection = selection.isValid && !selection.isCollapsed;
    final buttonItems = editableTextState.contextMenuButtonItems.where(
      (item) {
        if (item.type == ContextMenuButtonType.cut ||
            item.type == ContextMenuButtonType.copy) {
          return hasSelection;
        }
        if (item.type == ContextMenuButtonType.selectAll) {
          return !(hasSelection &&
              selection.start == 0 &&
              selection.end == textValue.text.length);
        }
        return (_localizedLabel(item.type, l) ?? item.label ?? '').isNotEmpty;
      },
    ).toList();
    if (buttonItems.isEmpty) return const SizedBox.shrink();
    return FocusScope(
      // Prevent the context menu from stealing focus from the
      // EditableText, which would cause Flutter to dismiss the overlay
      // before the menu renders.
      canRequestFocus: false,
      child: ShadContextMenu(
        visible: true,
        anchor: ShadGlobalAnchor(
          editableTextState.contextMenuAnchors.primaryAnchor,
        ),
        items: [
          for (final item in buttonItems)
            ShadContextMenuItem(
              onTapDown: item.onPressed != null
                  ? (_) {
                      item.onPressed!();
                      // After Select All, re-show the toolbar so the
                      // user can tap Copy/Cut on the updated selection.
                      if (item.type == ContextMenuButtonType.selectAll) {
                        editableTextState.showToolbar();
                      }
                    }
                  : null,
              child: Text(
                _localizedLabel(item.type, l) ?? item.label ?? '',
              ),
            ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _buildShadInputBody(context, this);
}
