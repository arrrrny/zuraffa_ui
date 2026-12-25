part of '../select.dart';

class ShadSelect<T> extends _ShadSelectBase<T> {
  /// Creates a [ShadSelect] with the primary variant.
  const ShadSelect({
    super.key,
    required this.selectedOptionBuilder,
    this.options,
    this.optionsBuilder,
    super.popoverController,
    this.enabled = true,
    super.placeholder,
    super.placeholderStyle,
    this.initialValue,
    this.onChanged,
    super.focusNode,
    this.closeOnTapOutside = true,
    super.minWidth,
    super.maxWidth,
    super.maxHeight,
    super.decoration,
    super.trailing,
    super.padding,
    super.optionsPadding,
    super.showScrollToBottomChevron,
    super.showScrollToTopChevron,
    super.scrollController,
    super.anchor,
    super.effects,
    super.shadows,
    super.filter,
    super.header,
    super.footer,
    this.closeOnSelect = true,
    this.allowDeselection = false,
    super.groupId,
    super.itemCount,
    super.shrinkWrap,
    super.controller,
    super.popoverReverseDuration,
    super.ensureSelectedVisible,
    super.onPressed,
  }) : variant = ShadSelectVariant.primary,
       initialValues = const {},
       onSearchChanged = null,
       searchDivider = null,
       searchPlaceholder = null,
       searchInputLeading = null,
       onMultipleChanged = null,
       searchPadding = null,
       selectedOptionsBuilder = null,
       search = null,
       clearSearchOnClose = false,
       searchFocusNode = null,
       onSearchSubmitted = null,
       assert(
         options != null || optionsBuilder != null,
         'Either options or optionsBuilder must be provided',
       );

  /// Creates a [ShadSelect] with the search variant.
  const ShadSelect.withSearch({
    super.key,
    this.options,
    this.optionsBuilder,
    required this.selectedOptionBuilder,
    this.onSearchChanged,
    this.onChanged,
    super.popoverController,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.clearSearchOnClose,
    this.enabled = true,
    super.placeholder,
    super.placeholderStyle,
    this.initialValue,
    super.focusNode,
    this.closeOnTapOutside = true,
    super.minWidth,
    super.maxWidth,
    super.maxHeight,
    super.decoration,
    super.trailing,
    super.padding,
    super.optionsPadding,
    super.showScrollToBottomChevron,
    super.showScrollToTopChevron,
    super.scrollController,
    super.anchor,
    super.effects,
    super.shadows,
    super.filter,
    super.header,
    super.footer,
    this.closeOnSelect = true,
    this.allowDeselection = false,
    super.groupId,
    super.itemCount,
    super.shrinkWrap,
    super.controller,
    super.popoverReverseDuration,
    super.ensureSelectedVisible,
    this.searchFocusNode,
    this.onSearchSubmitted,
    super.onPressed,
  }) : variant = ShadSelectVariant.search,
       selectedOptionsBuilder = null,
       onMultipleChanged = null,
       initialValues = const {},
       assert(
         options != null || optionsBuilder != null,
         'Either options or optionsBuilder must be provided',
       ),
       assert(
         search != null || onSearchChanged != null,
         'Either search or onSearchChanged must be provided',
       );

  /// Creates a [ShadSelect] with the multiple select variant.
  const ShadSelect.multiple({
    super.key,
    this.options,
    this.optionsBuilder,
    required this.selectedOptionsBuilder,
    super.popoverController,
    this.enabled = true,
    super.placeholder,
    super.placeholderStyle,
    this.initialValues = const {},
    ValueChanged<Set<T>>? onChanged,
    super.focusNode,
    this.closeOnTapOutside = true,
    super.minWidth,
    super.maxWidth,
    super.maxHeight,
    super.decoration,
    super.trailing,
    super.padding,
    super.optionsPadding,
    super.showScrollToBottomChevron,
    super.showScrollToTopChevron,
    super.scrollController,
    super.anchor,
    super.effects,
    super.shadows,
    super.filter,
    super.header,
    super.footer,
    this.allowDeselection = true,
    this.closeOnSelect = true,
    super.groupId,
    super.itemCount,
    super.shrinkWrap,
    super.controller,
    super.popoverReverseDuration,
    super.ensureSelectedVisible,
    super.onPressed,
  }) : variant = ShadSelectVariant.multiple,
       onSearchChanged = null,
       initialValue = null,
       selectedOptionBuilder = null,
       searchDivider = null,
       searchPlaceholder = null,
       searchInputLeading = null,
       searchPadding = null,
       search = null,
       clearSearchOnClose = false,
       onChanged = null,
       onMultipleChanged = onChanged,
       searchFocusNode = null,
       onSearchSubmitted = null,
       assert(
         options != null || optionsBuilder != null,
         'Either options or optionsBuilder must be provided',
       );

  /// Creates a [ShadSelect] with the multiple select and search variant.
  const ShadSelect.multipleWithSearch({
    super.key,
    this.options,
    this.optionsBuilder,
    this.onSearchChanged,
    required this.selectedOptionsBuilder,
    ValueChanged<Set<T>>? onChanged,
    super.popoverController,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.clearSearchOnClose,
    this.enabled = true,
    super.placeholder,
    super.placeholderStyle,
    this.initialValues = const {},
    super.focusNode,
    this.closeOnTapOutside = true,
    super.minWidth,
    super.maxWidth,
    super.maxHeight,
    super.decoration,
    super.trailing,
    super.padding,
    super.optionsPadding,
    super.showScrollToBottomChevron,
    super.showScrollToTopChevron,
    super.scrollController,
    super.anchor,
    super.effects,
    super.shadows,
    super.filter,
    super.header,
    super.footer,
    this.allowDeselection = true,
    this.closeOnSelect = true,
    super.groupId,
    super.itemCount,
    super.shrinkWrap,
    super.controller,
    super.popoverReverseDuration,
    super.ensureSelectedVisible,
    this.searchFocusNode,
    this.onSearchSubmitted,
    super.onPressed,
  }) : variant = ShadSelectVariant.multipleWithSearch,
       selectedOptionBuilder = null,
       onChanged = null,
       onMultipleChanged = onChanged,
       initialValue = null,
       assert(
         options != null || optionsBuilder != null,
         'Either options or optionsBuilder must be provided',
       ),
       assert(
         search != null || onSearchChanged != null,
         'Either search or onSearchChanged must be provided',
       );

  /// Creates a [ShadSelect] with a raw variant, allowing full customization.
  const ShadSelect.raw({
    super.key,
    required this.variant,
    this.options,
    this.optionsBuilder,
    this.selectedOptionBuilder,
    this.selectedOptionsBuilder,
    super.popoverController,
    this.onSearchChanged,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.clearSearchOnClose,
    this.enabled = true,
    super.placeholder,
    super.placeholderStyle,
    this.initialValue,
    this.initialValues = const {},
    this.onChanged,
    this.onMultipleChanged,
    super.focusNode,
    this.closeOnTapOutside = true,
    super.minWidth,
    super.maxWidth,
    super.maxHeight,
    super.decoration,
    super.trailing,
    super.padding,
    super.optionsPadding,
    super.showScrollToBottomChevron,
    super.showScrollToTopChevron,
    super.scrollController,
    super.anchor,
    super.effects,
    super.shadows,
    super.filter,
    super.header,
    super.footer,
    this.allowDeselection = false,
    this.closeOnSelect = true,
    super.groupId,
    super.itemCount,
    super.shrinkWrap,
    super.controller,
    super.popoverReverseDuration,
    super.ensureSelectedVisible,
    this.searchFocusNode,
    this.onSearchSubmitted,
    super.onPressed,
  }) : assert(
         variant == ShadSelectVariant.primary || onSearchChanged != null,
         'onSearchChanged must be provided when variant is search',
       ),
       assert(
         options != null || optionsBuilder != null,
         'Either options or optionsBuilder must be provided',
       ),
       assert(
         (selectedOptionBuilder != null) ^ (selectedOptionsBuilder != null),
         '''Either selectedOptionBuilder or selectedOptionsBuilder must be provided''',
       );

  /// {@template ShadSelect.controller}
  /// The controller of the [ShadSelect].
  ///
  /// When a controller is given together with [initialValue] or
  /// [initialValues], the controller wins and those values do not overwrite
  /// it. If null, an internal controller is created from them.
  /// {@endtemplate}


  /// {@template ShadSelect.onChanged}
  /// The callback that is called when the value of the [ShadSelect] changes.
  ///
  /// This is used for single selection [ShadSelect] variants.
  /// {@endtemplate}
  final ValueChanged<T?>? onChanged;

  /// {@template ShadSelect.onMultipleChanged}
  /// The callback that is called when the values of the [ShadSelect] changes.
  /// Called only the variant is [ShadSelect.multiple].
  /// {@endtemplate}
  final ValueChanged<Set<T>>? onMultipleChanged;

  /// {@template ShadSelect.allowDeselection}
  /// Whether the [ShadSelect] allows deselection, defaults to
  /// `false`.
  /// {@endtemplate}
  final bool allowDeselection;

  /// {@template ShadSelect.enabled}
  /// Whether the [ShadSelect] is enabled.
  ///
  /// When disabled, the select cannot be interacted with and visually appears
  /// disabled. Defaults to `true`.
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadSelect.initialValue}
  /// The initially selected value for single select [ShadSelect] variants.
  ///
  /// Defaults to `null`. When [controller] is null, this seeds the internally
  /// created controller, and later changes update that controller. When
  /// [controller] is also given, the controller wins and changes to
  /// [initialValue] are ignored.
  /// {@endtemplate}
  final T? initialValue;

  /// {@template ShadSelect.initialValues}
  /// The initial values of the [ShadSelect], defaults to `[]`.
  ///
  /// When [controller] is null, these seed the internally created controller,
  /// and later changes update that controller. When [controller] is also
  /// given, the controller wins and changes to [initialValues] are ignored.
  /// {@endtemplate}
  final Set<T> initialValues;

  /// {@template ShadSelect.selectedOptionBuilder}
  /// Builder function for rendering the currently selected option in single
  /// select [ShadSelect] variants.
  ///
  /// This function is called with the current [BuildContext] and the selected
  /// value of type `T`.
  /// {@endtemplate}
  final ShadSelectedOptionBuilder<T>? selectedOptionBuilder;

  /// {@template ShadSelect.selectedOptionsBuilder}
  /// Builder function for rendering the currently selected options in multiple
  /// select [ShadSelect] variants.
  ///
  /// This function is called with the current [BuildContext] and a list of
  /// selected values of type `T`.
  /// {@endtemplate}
  final ShadSelectedOptionBuilder<List<T>>? selectedOptionsBuilder;

  /// {@template ShadSelect.options}
  /// An iterable of widgets representing the selectable options.
  ///
  /// Use this for a small, static set of options. For larger or dynamic lists,
  /// consider using [optionsBuilder] for better performance.
  ///
  /// Each widget in this iterable should typically be a [ShadOption] widget.
  /// {@endtemplate}
  final Iterable<Widget>? options;

  /// {@template ShadSelect.optionsBuilder}
  /// A builder function for creating options widgets on demand.
  ///
  /// This is efficient for large or dynamically generated lists of options, as
  /// it only builds options that are currently visible.
  ///
  /// The builder is called with the [BuildContext] and the index of the option
  /// to build. It should return a widget, typically a [ShadOption].
  ///
  /// NOTE: By using this builder, you must handle the width of the options
  /// yourself, because no intrinsic width calculation is performed.
  /// {@endtemplate}
  final Widget? Function(BuildContext, int)? optionsBuilder;


  /// {@template ShadSelect.closeOnTapOutside}
  /// Whether to close the select popover when tapping outside of it.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool closeOnTapOutside;

  /// {@template ShadSelect.variant}
  /// The variant of the [ShadSelect] widget, determining its behavior and
  /// appearance.
  ///
  /// See [ShadSelectVariant] for available variants.
  /// Defaults to [ShadSelectVariant.primary] for the default constructor.
  /// {@endtemplate}
  final ShadSelectVariant variant;

  /// {@template ShadSelect.onSearchChanged}
  /// Callback function invoked when the search query changes in search-enabled
  /// [ShadSelect] variants.
  ///
  /// Provides the current search string as an argument.
  /// {@endtemplate}
  final ValueChanged<String>? onSearchChanged;

  /// {@template ShadSelect.searchDivider}
  /// Widget to display as a divider between the search input and the options
  /// list
  /// in search-enabled [ShadSelect] variants.
  ///
  /// Defaults to a Divider with height 1.
  /// {@endtemplate}
  final Widget? searchDivider;

  /// {@template ShadSelect.searchInputLeading}
  /// Widget to display at the leading edge of the search input field.
  ///
  /// Typically an icon, like a search icon.
  /// {@endtemplate}
  final Widget? searchInputLeading;

  /// {@template ShadSelect.searchPlaceholder}
  /// Placeholder text to display in the search input field when no query is
  /// entered.
  /// {@endtemplate}
  final Widget? searchPlaceholder;

  /// {@template ShadSelect.searchPadding}
  /// Padding around the search input field.
  ///
  /// Defaults to `EdgeInsets.all(12)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? searchPadding;

  /// {@template ShadSelect.search}
  /// A completely customizable search input widget.
  ///
  /// If provided, this widget will be used instead of the default [ShadInput]
  /// for search functionality.
  /// {@endtemplate}
  final Widget? search;

  /// {@template ShadSelect.clearSearchOnClose}
  /// Whether to clear the search input when the popover is closed.
  ///
  /// Defaults to `true`. Can be overridden by `ShadThemeData.selectTheme`.
  /// {@endtemplate}
  final bool? clearSearchOnClose;

  /// {@template ShadSelect.closeOnSelect}
  /// Whether to automatically close the popover when an option is selected.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool closeOnSelect;

  /// {@template ShadSelect.searchFocusNode}
  /// Focus node for the search input field in search-enabled variants.
  /// If null, a default [FocusNode] will be created internally.
  /// {@endtemplate}
  final FocusNode? searchFocusNode;

  /// {@template ShadSelect.onSearchSubmitted}
  /// Callback function invoked when the search query is submitted in
  /// search-enabled
  /// [ShadSelect] variants.
  /// Provides the current search string as an argument.
  /// {@endtemplate}
  final ValueChanged<String>? onSearchSubmitted;


  @override
  ShadSelectState<T> createState() => ShadSelectState();
}
