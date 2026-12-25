part of '../input.dart';

Widget _buildShadInputBody(BuildContext context, ShadInputState state) {
  final theme = ShadTheme.of(context);
  final effectiveTextStyle = theme.textTheme.muted
      .copyWith(
        color: theme.colorScheme.foreground,
      )
      .merge(theme.inputTheme.style)
      .merge(state.widget.style);

  final effectiveDecoration =
      (theme.inputTheme.decoration ?? const ShadDecoration()).merge(
        state.widget.decoration,
      );

  final effectiveCursorColor =
      state.widget.cursorColor ??
      theme.inputTheme.cursorColor ??
      theme.colorScheme.primary;

  final effectiveCursorWidth =
      state.widget.cursorWidth ?? theme.inputTheme.cursorWidth ?? 2.0;

  final effectiveCursorHeight =
      state.widget.cursorHeight ?? theme.inputTheme.cursorHeight;

  final effectiveCursorRadius =
      state.widget.cursorRadius ?? theme.inputTheme.cursorRadius;

  final effectiveCursorOpacityAnimates =
      state.widget.cursorOpacityAnimates ??
      theme.inputTheme.cursorOpacityAnimates ??
      false;

  final effectivePadding =
      state.widget.padding ??
      theme.inputTheme.padding ??
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

  final effectiveInputPadding =
      state.widget.inputPadding ??
      theme.inputTheme.inputPadding ??
      EdgeInsets.zero;

  final placeholderStyle = theme.textTheme.muted
      .merge(theme.inputTheme.placeholderStyle)
      .merge(state.widget.placeholderStyle)
      .fallback(color: theme.colorScheme.mutedForeground);

  final defaultAlignment = Directionality.of(context) == TextDirection.rtl
      ? Alignment.topRight
      : Alignment.topLeft;

  final placeholderAlignment =
      state.widget.placeholderAlignment ??
      theme.inputTheme.placeholderAlignment ??
      defaultAlignment;

  final effectiveAlignemnt =
      state.widget.alignment ?? theme.inputTheme.alignment ?? defaultAlignment;

  final effectiveMainAxisAlignment =
      state.widget.mainAxisAlignment ??
      theme.inputTheme.mainAxisAlignment ??
      MainAxisAlignment.start;

  final effectiveCrossAxisAlignment =
      state.widget.crossAxisAlignment ??
      theme.inputTheme.crossAxisAlignment ??
      CrossAxisAlignment.center;
  final effectiveMouseCursor =
      state.widget.mouseCursor ?? WidgetStateMouseCursor.textable;

  final effectiveGap = state.widget.gap ?? theme.inputTheme.gap ?? 8.0;

  final effectiveMaxLengthEnforcement =
      state.widget.maxLengthEnforcement ??
      LengthLimitingTextInputFormatter.getDefaultMaxLengthEnforcement(
        defaultTargetPlatform,
      );

  final effectiveInputFormatters = <TextInputFormatter>[
    ...?state.widget.inputFormatters,
    if (state.widget.maxLength != null)
      LengthLimitingTextInputFormatter(
        state.widget.maxLength,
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
      state.widget.constraints ??
      theme.inputTheme.constraints ??
      BoxConstraints(minHeight: maxFontSizeScaled);

  final effectiveGroupId = state.widget.groupId ?? state._groupId;

  final effectiveScrollbarPadding =
      state.widget.scrollbarPadding ?? theme.inputTheme.scrollbarPadding;

  final effectiveVerticalGap =
      state.widget.verticalGap ?? theme.inputTheme.verticalGap ?? 0.0;

  final effectiveUseBrowserContextMenu =
      state.widget.useBrowserContextMenu ??
      theme.inputTheme.useBrowserContextMenu ??
      kIsWeb;

  return ConstrainedBox(
    constraints: effectiveConstraints,
    child: ShadDisabled(
      disabled: !state.widget.enabled,
      child: state._selectionGestureDetectorBuilder.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: ShadKeyboardToolbar(
          focusNode: state.effectiveFocusNode,
          toolbarBuilder: state.widget.keyboardToolbarBuilder,
          child: ValueListenableBuilder(
            valueListenable: state.hasFocus,
            builder: (context, focused, _) {
              return ValueListenableBuilder(
                valueListenable: state.effectiveController,
                builder: (context, textEditingValue, child) {
                  final Widget editableText;
                  final rawEditableTextContent = SizedBox(
                    width: state.widget.editableTextSize?.width,
                    height: state.widget.editableTextSize?.height,
                    child: EditableText(
                      showSelectionHandles: state._showSelectionHandles,
                      key: state.editableTextKey,
                      controller: state.effectiveController,
                      obscuringCharacter: state.widget.obscuringCharacter,
                      readOnly: state.widget.readOnly,
                      focusNode: state.effectiveFocusNode,
                      // ! Selection handler section here
                      onSelectionChanged: state._handleSelectionChanged,
                      selectionColor: focused
                          ? state.widget.selectionColor ??
                                theme.colorScheme.selection
                          : null,
                      selectionHeightStyle: state.widget.selectionHeightStyle,
                      selectionWidthStyle: state.widget.selectionWidthStyle,
                      contextMenuBuilder: effectiveUseBrowserContextMenu
                          ? null
                          : (state.widget.contextMenuBuilder ??
                                ShadInputState.defaultContextMenuBuilder),
                      selectionControls: state.widget.selectionControls,
                      // ! End of selection handler
                      // ! section
                      mouseCursor: effectiveMouseCursor,
                      enableInteractiveSelection:
                          state.widget.enableInteractiveSelection,
                      style: effectiveTextStyle,
                      strutStyle: state.widget.strutStyle,
                      cursorColor: effectiveCursorColor,
                      cursorWidth: effectiveCursorWidth,
                      cursorHeight: effectiveCursorHeight,
                      cursorRadius: effectiveCursorRadius,
                      cursorOpacityAnimates: effectiveCursorOpacityAnimates,
                      backgroundCursorColor: const Color(
                        0xFF9E9E9E,
                      ),
                      keyboardType: state.widget.keyboardType,
                      keyboardAppearance:
                          state.widget.keyboardAppearance ?? theme.brightness,
                      textInputAction: state.widget.textInputAction,
                      textCapitalization: state.widget.textCapitalization,
                      autofocus: state.widget.autofocus,
                      obscureText: state.widget.obscureText,
                      autocorrect: state.widget.autocorrect,
                      magnifierConfiguration:
                          state.widget.magnifierConfiguration,
                      smartDashesType: state.widget.smartDashesType,
                      smartQuotesType: state.widget.smartQuotesType,
                      enableSuggestions: state.widget.enableSuggestions,
                      maxLines: state.widget.maxLines,
                      minLines: state.widget.minLines,
                      expands: state.widget.expands,
                      onChanged: (v) {
                        state._editableText?.hideToolbar();
                        state.widget.onChanged?.call(v);
                      },
                      onEditingComplete: state.widget.onEditingComplete,
                      onSubmitted: state.widget.onSubmitted,
                      onAppPrivateCommand: state.widget.onAppPrivateCommand,
                      inputFormatters: effectiveInputFormatters,
                      scrollPadding: state.widget.scrollPadding,
                      dragStartBehavior: state.widget.dragStartBehavior,
                      scrollPhysics: state.widget.scrollPhysics,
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
                      autofillHints: state.widget.autofillHints,
                      clipBehavior: state.widget.clipBehavior,
                      restorationId: 'editable',
                      // scribbleEnabled is the deprecated predecessor of
                      // stylusHandwritingEnabled; an opt-out through either
                      // flag still disables handwriting.
                      stylusHandwritingEnabled:
                          state.widget.stylusHandwritingEnabled &&
                          state.widget.scribbleEnabled,
                      enableIMEPersonalizedLearning:
                          state.widget.enableIMEPersonalizedLearning,
                      contentInsertionConfiguration:
                          state.widget.contentInsertionConfiguration,
                      undoController: state.widget.undoController,
                      spellCheckConfiguration:
                          state.widget.spellCheckConfiguration,
                      textAlign: state.widget.textAlign,
                      onTapOutside: state.widget.onPressedOutside,
                      rendererIgnoresPointer: true,
                      showCursor: state.widget.showCursor,
                      groupId: effectiveGroupId,
                    ),
                  );
                  final rawEditableText = Semantics(
                    enabled: state.widget.enabled,
                    child: rawEditableTextContent,
                  );

                  if (state.widget.onLineCountChange != null) {
                    editableText = LayoutBuilder(
                      builder: (context, constraints) {
                        /// Fire onLineCountChange after the frame is rendered
                        /// This ensures that the line count is accurate,
                        /// even for
                        /// resizes that happen outside of text changes.
                        WidgetsBinding.instance.addPostFrameCallback((
                          _,
                        ) {
                          if (state.mounted) {
                            state.fireOnLineCountChange(
                              state.effectiveController.text,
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
                        if (state.widget.top != null) state.widget.top!,
                        RawScrollbar(
                          thumbVisibility:
                              state.isMultiline && state.isScrollable,
                          controller: state.effectiveScrollController,
                          padding: effectiveScrollbarPadding?.resolve(
                            Directionality.of(context),
                          ),
                          child: SingleChildScrollView(
                            controller: state.effectiveScrollController,
                            padding: effectivePadding,
                            physics: state.widget.scrollPhysics,
                            child: Row(
                              mainAxisAlignment: effectiveMainAxisAlignment,
                              crossAxisAlignment: effectiveCrossAxisAlignment,
                              children: [
                                if (state.widget.leading != null)
                                  state.widget.leading!,
                                Flexible(
                                  child: AbsorbPointer(
                                    // AbsorbPointer is needed when the input
                                    // is readOnly so the onTap callback is
                                    // fired on each part of the input
                                    absorbing: state.widget.readOnly,
                                    child: Padding(
                                      padding: effectiveInputPadding,
                                      child: Stack(
                                        children: [
                                          // placeholder
                                          if (textEditingValue.text.isEmpty &&
                                              state.widget.placeholder != null)
                                            Positioned.fill(
                                              child: Align(
                                                alignment: placeholderAlignment,
                                                child: DefaultTextStyle(
                                                  style: placeholderStyle,
                                                  child:
                                                      state.widget.placeholder!,
                                                ),
                                              ),
                                            ),
                                          RepaintBoundary(
                                            child: UnmanagedRestorationScope(
                                              bucket: state.bucket,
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
                                if (state.widget.trailing != null)
                                  state.widget.trailing!,
                              ].separatedBy(SizedBox(width: effectiveGap)),
                            ),
                          ),
                        ),
                        if (state.widget.bottom != null) state.widget.bottom!,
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
