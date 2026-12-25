part of '../select.dart';

/// A customizable select dropdown widget with various variants and options.
///
/// It supports single and multiple selection, search functionality, and
/// extensive customization through various properties.
class ShadSelect<T> extends StatefulWidget {
  /// Creates a [ShadSelect] with the primary variant.
  const ShadSelect({
    super.key,
    required this.selectedOptionBuilder,
    this.options,
    this.optionsBuilder,
    this.popoverController,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValue,
    this.onChanged,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.effects,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.closeOnSelect = true,
    this.allowDeselection = false,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.onPressed,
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
    this.popoverController,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.clearSearchOnClose,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValue,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.effects,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.closeOnSelect = true,
    this.allowDeselection = false,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.searchFocusNode,
    this.onSearchSubmitted,
    this.onPressed,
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
    this.popoverController,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValues = const {},
    ValueChanged<Set<T>>? onChanged,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.effects,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.allowDeselection = true,
    this.closeOnSelect = true,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.onPressed,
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
    this.popoverController,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.clearSearchOnClose,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValues = const {},
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.effects,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.allowDeselection = true,
    this.closeOnSelect = true,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.searchFocusNode,
    this.onSearchSubmitted,
    this.onPressed,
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
    this.popoverController,
    this.onSearchChanged,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.clearSearchOnClose,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValue,
    this.initialValues = const {},
    this.onChanged,
    this.onMultipleChanged,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.effects,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.allowDeselection = false,
    this.closeOnSelect = true,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.searchFocusNode,
    this.onSearchSubmitted,
    this.onPressed,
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
  final ShadSelectController<T>? controller;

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

  /// {@template ShadSelect.placeholder}
  /// The widget to display as a placeholder when no option is selected.
  ///
  /// Typically a [Text] widget prompting the user to make a selection.
  /// {@endtemplate}
  final Widget? placeholder;

  /// {@template ShadSelect.placeholderStyle}
  /// The text style to apply by default to the placeholder widget.
  /// If the placeholder contains a [Text] widget, this style will be merged
  /// with its existing style.
  /// {@endtemplate}
  final TextStyle? placeholderStyle;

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

  /// {@template ShadSelect.focusNode}
  /// The focus node to control the focus state of the [ShadSelect].
  ///
  /// If null, a default [FocusNode] will be created internally.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template ShadSelect.closeOnTapOutside}
  /// Whether to close the select popover when tapping outside of it.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool closeOnTapOutside;

  /// {@template ShadSelect.minWidth}
  /// The minimum width of the select input and popover.
  ///
  /// Defaults to `max(kDefaultSelectMinWidth, constraints.minWidth)`.
  /// The actual minimum width will be the maximum of this value and the
  /// intrinsic minimum width of the widget.
  /// {@endtemplate}
  final double? minWidth;

  /// {@template ShadSelect.maxWidth}
  /// The maximum width of the select input and popover.
  ///
  /// Defaults to `double.infinity`.
  /// {@endtemplate}
  final double? maxWidth;

  /// {@template ShadSelect.maxHeight}
  /// The maximum height of the select popover.
  ///
  /// Defaults to `kDefaultSelectMaxHeight`.
  /// {@endtemplate}
  final double? maxHeight;

  /// {@template ShadSelect.decoration}
  /// The visual decoration of the select input.
  ///
  /// Uses [ShadDecoration] to define borders, colors, and more.
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadSelect.trailing}
  /// The widget to display at the end of the select input, typically an icon.
  ///
  /// Defaults to a chevron-down icon.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template ShadSelect.padding}
  /// The padding around the content of the select input.
  ///
  /// Defaults to `EdgeInsets.symmetric(horizontal: 12, vertical: 8)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadSelect.optionsPadding}
  /// The padding around the options within the popover.
  ///
  /// Defaults to `EdgeInsets.all(4)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? optionsPadding;

  /// {@template ShadSelect.showScrollToTopChevron}
  /// Whether to display a chevron icon at the top of the popover when
  /// scrollable. Defaults to `true`.
  /// {@endtemplate}
  final bool? showScrollToTopChevron;

  /// {@template ShadSelect.showScrollToBottomChevron}
  /// Whether to display a chevron icon at the bottom of the popover when
  /// scrollable. Defaults to `true`.
  /// {@endtemplate}
  final bool? showScrollToBottomChevron;

  /// {@template ShadSelect.scrollController}
  /// The scroll controller for the options list in the popover.
  ///
  /// If null, a default [ScrollController] will be created internally.
  /// {@endtemplate}
  final ScrollController? scrollController;

  /// {@template ShadSelect.anchor}
  /// The anchor configuration for positioning the popover relative to the
  /// select input.
  ///
  /// Defaults to `ShadAnchorAuto(offset: Offset(0, 4))`
  /// {@endtemplate}
  final ShadAnchorBase? anchor;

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

  /// {@macro ShadPopover.effects}
  final List<Effect<Object?>>? effects;

  /// {@macro ShadPopover.shadows}
  final List<BoxShadow>? shadows;

  /// {@macro ShadPopover.filter}
  final ImageFilter? filter;

  /// {@template ShadSelect.popoverController}
  /// Controller for managing the visibility and behavior of the popover.
  ///
  /// If null, a default [ShadPopoverController] is created internally.
  /// {@endtemplate}
  final ShadPopoverController? popoverController;

  /// {@template ShadSelect.header}
  /// Widget to display at the top of the popover, above the options list.
  ///
  /// Useful for titles or additional information.
  /// {@endtemplate}
  final Widget? header;

  /// {@template ShadSelect.footer}
  /// Widget to display at the bottom of the popover, below the options list.
  ///
  /// Useful for actions or additional information.
  /// {@endtemplate}
  final Widget? footer;

  /// {@template ShadSelect.closeOnSelect}
  /// Whether to automatically close the popover when an option is selected.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool closeOnSelect;

  /// {@template ShadSelect.groupId}
  /// Group ID for the popover, used for managing popover visibility in groups.
  ///
  /// See [ShadPopover.groupId] for more details.
  /// {@endtemplate}
  final Object? groupId;

  /// {@template ShadSelect.itemCount}
  /// The number of items to display when using [optionsBuilder].
  ///
  /// Required when using [optionsBuilder] to determine the scrollable extent.
  /// {@endtemplate}
  final int? itemCount;

  /// {@template ShadSelect.shrinkWrap}
  /// Whether the options list should shrink-wrap its content.
  ///
  /// Defaults to `false`. Set to `true` for smaller lists to reduce popover
  /// size.
  /// {@endtemplate}
  final bool? shrinkWrap;

  /// {@template ShadSelect.popoverReverseDuration}
  /// The duration of the popover's exit animation.
  ///
  /// Defaults to [Duration.zero ].
  /// {@endtemplate}
  final Duration? popoverReverseDuration;

  /// {@template ShadSelect.ensureSelectedVisible}
  /// Whether to automatically scroll the options list to ensure the selected
  /// option is visible when the popover opens.
  /// Defaults to true if the variant is [ShadSelectVariant.primary] or
  /// [ShadSelectVariant.search], false otherwise.
  /// {@endtemplate}
  final bool? ensureSelectedVisible;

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

  /// {@template ShadSelect.onPressed}
  /// Callback function invoked when the select input is pressed.
  ///
  /// If provided, this callback will be called instead of toggling the
  /// popover.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  @override
  ShadSelectState<T> createState() => ShadSelectState();
}
