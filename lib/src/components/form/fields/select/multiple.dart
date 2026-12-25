part of '../select.dart';

class ShadSelectMultipleFormField<T> extends ShadFormBuilderField<Set<T>> {
  ShadSelectMultipleFormField({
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
    required ShadSelectedOptionBuilder<List<T>> selectedOptionsBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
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
    ShadPopoverController? popoverController,

    /// {@macro ShadSelect.header}
    Widget? header,

    /// {@macro ShadSelect.footer}
    Widget? footer,
    bool closeOnSelect = true,

    /// {@macro ShadSelect.allowDeselection}
    bool allowDeselection = true,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,

    /// {@macro ShadPopover.groupId}
    Object? groupId,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectMultipleState<T>;

           return ShadSelect<T>.multiple(
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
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
             allowDeselection: allowDeselection,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             onPressed: onPressed,
             groupId: groupId,
           );
         },
       );

  ShadSelectMultipleFormField.withSearch({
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
    required ShadSelectedOptionBuilder<List<T>> selectedOptionsBuilder,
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
    bool closeOnSelect = true,

    /// {@macro ShadSelect.allowDeselection}
    bool allowDeselection = true,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,

    /// {@macro ShadPopover.groupId}
    Object? groupId,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectMultipleState<T>;

           return ShadSelect<T>.multipleWithSearch(
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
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
             allowDeselection: allowDeselection,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
             groupId: groupId,
           );
         },
       );

  ShadSelectMultipleFormField.raw({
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
    required ShadSelectedOptionBuilder<List<T>> selectedOptionsBuilder,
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
    bool allowDeselection = true,
    bool closeOnSelect = true,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,

    /// {@macro ShadPopover.groupId}
    Object? groupId,
  }) : assert(
         variant == ShadSelectVariant.multiple ||
             variant == ShadSelectVariant.multipleWithSearch,
         '''The variant is not supported. Use multiple or multipleWithSearch or use ShadSelectFormField instead.''',
       ),
       super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectMultipleState<T>;

           return ShadSelect<T>.raw(
             variant: variant,
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             enabled: state.enabled,
             onMultipleChanged: state.didChange,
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
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
             groupId: groupId,
           );
         },
       );

  /// {@macro ShadSelect.controller}
  final ShadSelectController<T>? controller;

  @override
  ShadFormBuilderFieldState<ShadSelectMultipleFormField<T>, Set<T>>
  createState() => ShadFormBuilderSelectMultipleState<T>();
}

class ShadFormBuilderSelectMultipleState<T>
    extends ShadFormBuilderFieldState<ShadSelectMultipleFormField<T>, Set<T>> {
  ShadSelectController<T>? _controller;

  ShadSelectController<T> get controller =>
      widget.controller ??
      (_controller ??= ShadSelectController<T>(initialValue: initialValue));

  @override
  void initState() {
    super.initState();
    controller.addListener(onControllerChange);
  }

  @override
  void didChange(Set<T>? value) {
    super.didChange(value);
    controller.value = value ?? {};
  }

  @override
  void dispose() {
    controller.removeListener(onControllerChange);
    _controller?.dispose();
    super.dispose();
  }

  void onControllerChange() {
    if (controller.value != value) {
      didChange(controller.value.toSet());
    }
  }

  @override
  void reset() {
    super.reset();
    controller.value = initialValue ?? {};
  }
}
