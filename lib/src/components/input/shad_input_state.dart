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
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveTextStyle = theme.textTheme.muted
        .copyWith(
          color: theme.colorScheme.foreground,
        )
        .merge(theme.inputTheme.style)
        .merge(widget.style);

    final effectiveDecoration =
        (theme.inputTheme.decoration ?? const ShadDecoration()).merge(
          widget.decoration,
        );

    final effectiveCursorColor =
        widget.cursorColor ??
        theme.inputTheme.cursorColor ??
        theme.colorScheme.primary;

    final effectiveCursorWidth =
        widget.cursorWidth ?? theme.inputTheme.cursorWidth ?? 2.0;

    final effectiveCursorHeight =
        widget.cursorHeight ?? theme.inputTheme.cursorHeight;

    final effectiveCursorRadius =
        widget.cursorRadius ?? theme.inputTheme.cursorRadius;

    final effectiveCursorOpacityAnimates =
        widget.cursorOpacityAnimates ??
        theme.inputTheme.cursorOpacityAnimates ??
        false;

    final effectivePadding =
        widget.padding ??
        theme.inputTheme.padding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    final effectiveInputPadding =
        widget.inputPadding ?? theme.inputTheme.inputPadding ?? EdgeInsets.zero;

    final placeholderStyle = theme.textTheme.muted
        .merge(theme.inputTheme.placeholderStyle)
        .merge(widget.placeholderStyle)
        .fallback(color: theme.colorScheme.mutedForeground);

    final defaultAlignment = Directionality.of(context) == TextDirection.rtl
        ? Alignment.topRight
        : Alignment.topLeft;

    final placeholderAlignment =
        widget.placeholderAlignment ??
        theme.inputTheme.placeholderAlignment ??
        defaultAlignment;

    final effectiveAlignemnt =
        widget.alignment ?? theme.inputTheme.alignment ?? defaultAlignment;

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

    final effectiveMaxLengthEnforcement =
        widget.maxLengthEnforcement ??
        LengthLimitingTextInputFormatter.getDefaultMaxLengthEnforcement(
          defaultTargetPlatform,
        );

    final effectiveInputFormatters = <TextInputFormatter>[
      ...?widget.inputFormatters,
      if (widget.maxLength != null)
        LengthLimitingTextInputFormatter(
          widget.maxLength,
          maxLengthEnforcement: effectiveMaxLengthEnforcement,
        ),
    ];

    final textScaler = MediaQuery.textScalerOf(context);

    final maxFontSize = max(
      (placeholderStyle.fontSize ?? 0) * (placeholderStyle.height ?? 0),
      (effectiveTextStyle.fontSize ?? 0) * (effectiveTextStyle.height ?? 0),
    );
    final maxFontSizeScaled = textScaler.scale(maxFontSize);

    final effectiveConstraints =
        widget.constraints ??
        theme.inputTheme.constraints ??
        BoxConstraints(minHeight: maxFontSizeScaled);

    final effectiveGroupId = widget.groupId ?? _groupId;

    final effectiveScrollbarPadding =
        widget.scrollbarPadding ?? theme.inputTheme.scrollbarPadding;

    final effectiveVerticalGap =
        widget.verticalGap ?? theme.inputTheme.verticalGap ?? 0.0;

    final effectiveUseBrowserContextMenu =
        widget.useBrowserContextMenu ??
        theme.inputTheme.useBrowserContextMenu ??
        kIsWeb;

    return ConstrainedBox(
      constraints: effectiveConstraints,
      child: ShadDisabled(
        disabled: !widget.enabled,
        child: _selectionGestureDetectorBuilder.buildGestureDetector(
          behavior: HitTestBehavior.translucent,
          child: ShadKeyboardToolbar(
            focusNode: effectiveFocusNode,
            toolbarBuilder: widget.keyboardToolbarBuilder,
            child: ValueListenableBuilder(
              valueListenable: hasFocus,
              builder: (context, focused, _) {
                return ValueListenableBuilder(
                  valueListenable: effectiveController,
                  builder: (context, textEditingValue, child) {
                    final Widget editableText;
                    final rawEditableTextContent = SizedBox(
                      width: widget.editableTextSize?.width,
                      height: widget.editableTextSize?.height,
                      child: EditableText(
                        showSelectionHandles: _showSelectionHandles,
                        key: editableTextKey,
                        controller: effectiveController,
                        obscuringCharacter: widget.obscuringCharacter,
                        readOnly: widget.readOnly,
                        focusNode: effectiveFocusNode,
                        // ! Selection handler section here
                        onSelectionChanged: _handleSelectionChanged,
                        selectionColor: focused
                            ? widget.selectionColor ??
                                  theme.colorScheme.selection
                            : null,
                        selectionHeightStyle: widget.selectionHeightStyle,
                        selectionWidthStyle: widget.selectionWidthStyle,
                        contextMenuBuilder: effectiveUseBrowserContextMenu
                            ? null
                            : (widget.contextMenuBuilder ??
                                  defaultContextMenuBuilder),
                        selectionControls: widget.selectionControls,
                        // ! End of selection handler
                        // ! section
                        mouseCursor: effectiveMouseCursor,
                        enableInteractiveSelection:
                            widget.enableInteractiveSelection,
                        style: effectiveTextStyle,
                        strutStyle: widget.strutStyle,
                        cursorColor: effectiveCursorColor,
                        cursorWidth: effectiveCursorWidth,
                        cursorHeight: effectiveCursorHeight,
                        cursorRadius: effectiveCursorRadius,
                        cursorOpacityAnimates: effectiveCursorOpacityAnimates,
                        backgroundCursorColor: const Color(
                          0xFF9E9E9E,
                        ),
                        keyboardType: widget.keyboardType,
                        keyboardAppearance:
                            widget.keyboardAppearance ?? theme.brightness,
                        textInputAction: widget.textInputAction,
                        textCapitalization: widget.textCapitalization,
                        autofocus: widget.autofocus,
                        obscureText: widget.obscureText,
                        autocorrect: widget.autocorrect,
                        magnifierConfiguration: widget.magnifierConfiguration,
                        smartDashesType: widget.smartDashesType,
                        smartQuotesType: widget.smartQuotesType,
                        enableSuggestions: widget.enableSuggestions,
                        maxLines: widget.maxLines,
                        minLines: widget.minLines,
                        expands: widget.expands,
                        onChanged: (v) {
                          _editableText?.hideToolbar();
                          widget.onChanged?.call(v);
                        },
                        onEditingComplete: widget.onEditingComplete,
                        onSubmitted: widget.onSubmitted,
                        onAppPrivateCommand: widget.onAppPrivateCommand,
                        inputFormatters: effectiveInputFormatters,
                        scrollPadding: widget.scrollPadding,
                        dragStartBehavior: widget.dragStartBehavior,
                        scrollPhysics: widget.scrollPhysics,
                        // Disable the internal scrollbars
                        // because there is already a
                        // Scrollbar above.
                        scrollBehavior:
                            ScrollConfiguration.of(
                              context,
                            ).copyWith(
                              scrollbars: false,
                              overscroll: false,
                            ),
                        autofillHints: widget.autofillHints,
                        clipBehavior: widget.clipBehavior,
                        restorationId: 'editable',
                        // scribbleEnabled is the deprecated predecessor of
                        // stylusHandwritingEnabled; an opt-out through either
                        // flag still disables handwriting.
                        stylusHandwritingEnabled:
                            widget.stylusHandwritingEnabled &&
                            widget.scribbleEnabled,
                        enableIMEPersonalizedLearning:
                            widget.enableIMEPersonalizedLearning,
                        contentInsertionConfiguration:
                            widget.contentInsertionConfiguration,
                        undoController: widget.undoController,
                        spellCheckConfiguration: widget.spellCheckConfiguration,
                        textAlign: widget.textAlign,
                        onTapOutside: widget.onPressedOutside,
                        rendererIgnoresPointer: true,
                        showCursor: widget.showCursor,
                        groupId: effectiveGroupId,
                      ),
                    );
                    final rawEditableText = Semantics(
                      enabled: widget.enabled,
                      child: rawEditableTextContent,
                    );

                    if (widget.onLineCountChange != null) {
                      editableText = LayoutBuilder(
                        builder: (context, constraints) {
                          /// Fire onLineCountChange after the frame is rendered
                          /// This ensures that the line count is accurate,
                          /// even for
                          /// resizes that happen outside of text changes.
                          WidgetsBinding.instance.addPostFrameCallback((
                            _,
                          ) {
                            if (mounted) {
                              fireOnLineCountChange(
                                effectiveController.text,
                                textScaler: textScaler,
                                constraints: constraints,
                                effectiveTextStyle: effectiveTextStyle,
                                effectiveCursorWidth: effectiveCursorWidth,
                              );
                            }
                          });
                          return rawEditableText;
                        },
                      );
                    } else {
                      editableText = rawEditableText;
                    }
                    return ShadDecorator(
                      decoration: effectiveDecoration,
                      focused: focused,
                      child: BoxyColumn(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.top != null) widget.top!,
                          RawScrollbar(
                            thumbVisibility: isMultiline && isScrollable,
                            controller: effectiveScrollController,
                            padding: effectiveScrollbarPadding?.resolve(
                              Directionality.of(context),
                            ),
                            child: SingleChildScrollView(
                              controller: effectiveScrollController,
                              padding: effectivePadding,
                              physics: widget.scrollPhysics,
                              child: Row(
                                mainAxisAlignment: effectiveMainAxisAlignment,
                                crossAxisAlignment: effectiveCrossAxisAlignment,
                                children: [
                                  if (widget.leading != null) widget.leading!,
                                  Flexible(
                                    child: AbsorbPointer(
                                      // AbsorbPointer is needed when the input
                                      // is readOnly so the onTap callback is
                                      // fired on each part of the input
                                      absorbing: widget.readOnly,
                                      child: Padding(
                                        padding: effectiveInputPadding,
                                        child: Stack(
                                          children: [
                                            // placeholder
                                            if (textEditingValue.text.isEmpty &&
                                                widget.placeholder != null)
                                              Positioned.fill(
                                                child: Align(
                                                  alignment:
                                                      placeholderAlignment,
                                                  child: DefaultTextStyle(
                                                    style: placeholderStyle,
                                                    child: widget.placeholder!,
                                                  ),
                                                ),
                                              ),
                                            RepaintBoundary(
                                              child: UnmanagedRestorationScope(
                                                bucket: bucket,
                                                child: Align(
                                                  alignment: effectiveAlignemnt,
                                                  child: editableText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (widget.trailing != null) widget.trailing!,
                                ].separatedBy(SizedBox(width: effectiveGap)),
                              ),
                            ),
                          ),
                          if (widget.bottom != null) widget.bottom!,
                        ].separatedBy(SizedBox(height: effectiveVerticalGap)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
