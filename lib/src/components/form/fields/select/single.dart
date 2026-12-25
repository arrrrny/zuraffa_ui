part of '../select.dart';

class ShadSelectFormField<T> extends ShadFormBuilderField<T> {
  ShadSelectFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,

    /// {@macro ShadSelect.selectedOptionBuilder}
    required ShadSelectedOptionBuilder<T> selectedOptionBuilder,

    /// {@macro ShadSelect.options}
    Iterable<Widget>? options,

    /// {@macro ShadSelect.optionsBuilder}
    Widget? Function(BuildContext, int)? optionsBuilder,

    /// {@macro ShadSelect.placeholder}
    Widget? placeholder,

    /// {@macro ShadSelect.closeOnTapOutside}
    bool closeOnTapOutside = true,

    /// {@macro ShadSelect.minWidth}
    double? minWidth,

    /// {@macro ShadSelect.maxWidth}
    double? maxWidth,

    /// {@macro ShadSelect.maxHeight}
    double? maxHeight,

    /// {@macro ShadSelect.decoration}
    ShadDecoration? decoration,

    /// {@macro ShadSelect.trailing}
    Widget? trailing,

    /// {@macro ShadSelect.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro ShadSelect.optionsPadding}
    EdgeInsetsGeometry? optionsPadding,

    /// {@macro ShadSelect.showScrollToTopChevron}
    bool? showScrollToTopChevron,

    /// {@macro ShadSelect.showScrollToBottomChevron}
    bool? showScrollToBottomChevron,

    /// {@macro ShadSelect.scrollController}
    ScrollController? scrollController,

    /// {@macro ShadSelect.anchor}
    ShadAnchorBase? anchor,

    /// {@macro ShadSelect.filter}
    ImageFilter? filter,

    /// {@macro ShadSelect.popoverController}
    ShadPopoverController? popoverController,

    /// {@macro ShadSelect.header}
    Widget? header,

    /// {@macro ShadSelect.footer}
    Widget? footer,

    /// {@macro ShadSelect.allowDeselection}
    bool allowDeselection = false,

    /// {@macro ShadSelect.closeOnSelect}
    bool closeOnSelect = true,

    /// {@macro ShadPopover.groupId}
    Object? groupId,

    /// {@macro ShadSelect.itemCount}
    int? itemCount,

    /// {@macro ShadSelect.shrinkWrap}
    bool? shrinkWrap,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectState<T>;

           return ShadSelect<T>(
             options: options,
             allowDeselection: allowDeselection,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             initialValue: state.initialValue,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             popoverController: popoverController,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             groupId: groupId,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             onPressed: onPressed,
           );
         },
       );

  ShadSelectFormField.withSearch({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.forceErrorText,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    required ShadSelectedOptionBuilder<T> selectedOptionBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    ShadPopoverController? popoverController,

    /// {@macro select.header}
    Widget? header,

    /// {@macro select.footer}
    Widget? footer,
    bool allowDeselection = false,
    bool closeOnSelect = true,

    /// {@macro ShadPopover.groupId}
    Object? groupId,

    /// {@macro ShadSelect.itemCount}
    int? itemCount,

    /// {@macro ShadSelect.shrinkWrap}
    bool? shrinkWrap,

    /// {@macro ShadSelect.controller}
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectState<T>;

           return ShadSelect<T>.withSearch(
             options: options,
             allowDeselection: allowDeselection,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             initialValue: state.initialValue,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             popoverController: popoverController,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             groupId: groupId,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
           );
         },
       );

  ShadSelectFormField.raw({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,
    required ShadSelectVariant variant,
    required ShadSelectedOptionBuilder<T> selectedOptionBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    ShadPopoverController? popoverController,

    /// {@macro select.header}
    Widget? header,

    /// {@macro select.footer}
    Widget? footer,
    bool allowDeselection = false,
    bool closeOnSelect = true,

    /// {@macro ShadPopover.groupId}
    Object? groupId,

    /// {@macro ShadSelect.itemCount}
    int? itemCount,

    /// {@macro ShadSelect.shrinkWrap}
    bool? shrinkWrap,

    /// {@macro ShadSelect.controller}
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,
  }) : assert(
         variant == ShadSelectVariant.primary ||
             variant == ShadSelectVariant.search,
         '''The variant is not supported. Use primary or search or use ShadSelectMultipleFormField instead.''',
       ),
       super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectState<T>;

           return ShadSelect<T>.raw(
             variant: variant,
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             initialValue: state.initialValue,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             popoverController: popoverController,
             header: header,
             footer: footer,
             allowDeselection: allowDeselection,
             closeOnSelect: closeOnSelect,
             groupId: groupId,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
           );
         },
       );

  /// {@macro ShadSelect.controller}
  final ShadSelectController<T>? controller;

  @override
  ShadFormBuilderFieldState<ShadSelectFormField<T>, T> createState() =>
      ShadFormBuilderSelectState<T>();
}

class ShadFormBuilderSelectState<T>
    extends ShadFormBuilderFieldState<ShadSelectFormField<T>, T> {
  ShadSelectController<T>? _controller;

  ShadSelectController<T> get controller =>
      widget.controller ??
      (_controller ??= ShadSelectController<T>(
        initialValue: {if (initialValue is T) initialValue as T},
      ));

  @override
  void initState() {
    super.initState();
    controller.addListener(onControllerChange);
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    controller.value = value is T ? <T>{value} : <T>{};
  }

  @override
  void dispose() {
    controller.removeListener(onControllerChange);
    _controller?.dispose();
    super.dispose();
  }

  void onControllerChange() {
    if (controller.value.firstOrNull != value) {
      didChange(controller.value.firstOrNull);
    }
  }

  @override
  void didUpdateWidget(covariant ShadSelectFormField<T> oldWidget) {
    // Capture the external controller's selection before super.didUpdateWidget
    // potentially overwrites the form value with initialValue.
    final swappedToInternal =
        oldWidget.controller != null && widget.controller == null;
    final externalSelection = oldWidget.controller?.value.firstOrNull;
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previousController = oldWidget.controller ?? _controller;
      previousController?.removeListener(onControllerChange);
      if (oldWidget.controller == null && widget.controller != null) {
        _controller?.dispose();
        _controller = null;
      }
      if (swappedToInternal) {
        // Seed the replacement controller from the external controller's
        // selection, not initialValue — the lazy getter would rebuild from
        // initialValue, and super.didUpdateWidget already wrote initialValue
        // into the form value.
        final seed = externalSelection ?? value;
        _controller = ShadSelectController<T>(
          initialValue: {?seed},
        );
        if (externalSelection != null && value != externalSelection) {
          setValue(externalSelection);
        }
      }
      controller.addListener(onControllerChange);
      if (controller.value.firstOrNull != value) {
        setValue(controller.value.firstOrNull);
      }
    }
    // ShadSelect always receives this field's controller, so it will not
    // apply an initial value itself.
    if (!swappedToInternal && widget.id != oldWidget.id) {
      if (widget.controller == null) {
        // Re-registration stored the form value for the new id on this field.
        // Copy it into the controller this field owns.
        if (controller.value.firstOrNull != value) _setControllerValue(value);
      } else {
        // An external controller keeps its selection. Register that selection
        // under the new id instead of writing the new id's value into it.
        final selection = controller.value.firstOrNull;
        if (value != selection) {
          setValue(selection);
        }
      }
    }

    // initialValue only drives a controller this field created. The resolved
    // initialValue falls back to the form value, so inside a ShadForm a null
    // initialValue keeps that value. Otherwise null is a valid selection when
    // T is nullable, and ignored when it is not, matching ShadSelect.
    if (widget.controller != null ||
        widget.initialValue == oldWidget.initialValue) {
      return;
    }
    final next = initialValue;
    if (next is! T) return;

    // onChanged is not called here: a parent setState inside it would run
    // during build. setValue still writes the registered form value.
    _setControllerValue(next);
    if (value != next) {
      setValue(next);
    }
  }

  // New set so ValueNotifier notifies. The listener is detached because it
  // calls didChange, and the form cannot setState during this update.
  void _setControllerValue(T? next) {
    final updated = next is T ? <T>{next} : <T>{};
    controller.removeListener(onControllerChange);
    controller.value = updated;
    controller.addListener(onControllerChange);
  }

  @override
  void reset() {
    super.reset();
    controller.value = initialValue is T ? <T>{initialValue as T} : <T>{};
  }
}
