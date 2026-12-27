part of '../select.dart';

class ShadOption<T> extends StatefulWidget {
  const ShadOption({
    super.key,
    required this.value,
    required this.child,
    this.hoveredBackgroundColor,
    this.padding,
    this.selectedIcon,
    this.radius,
    this.direction,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.textStyle,
    this.selectedTextStyle,
  });

  /// The value of the [ShadOption], it must be unique above the options.
  final T value;

  /// The child widget.
  final Widget child;

  /// The background color of the [ShadOption] when hovered, defaults to
  /// `ShadThemeData.accent`.
  final Color? hoveredBackgroundColor;

  /// The padding of the [ShadOption], defaults to
  /// `EdgeInsets.symmetric(horizontal: 8, vertical: 6)`
  final EdgeInsetsGeometry? padding;

  /// The icon of the [ShadOption] when selected.
  final Widget? selectedIcon;

  /// The radius of the [ShadOption], defaults to `ShadThemeData.radius`.
  final BorderRadius? radius;

  /// The background color of the [ShadOption], defaults to
  /// `ShadThemeData.optionTheme.backgroundColor`.
  final Color? backgroundColor;

  /// The background color of the [ShadOption] when selected, defaults to
  /// `ShadThemeData.optionTheme.selectedBackgroundColor`.
  final Color? selectedBackgroundColor;

  /// The text style of the [ShadOption], defaults to
  /// `ShadThemeData.optionTheme.textStyle`.
  final TextStyle? textStyle;

  /// The text style of the [ShadOption] when selected, defaults to
  /// `ShadThemeData.optionTheme.selectedTextStyle`.
  final TextStyle? selectedTextStyle;

  /// {@template ShadOption.direction}
  /// The direction of the ambient.
  /// {@endtemplate}
  final TextDirection? direction;

  @override
  State<ShadOption<T>> createState() => _ShadOptionState<T>();
}

class _ShadOptionState<T> extends State<ShadOption<T>> {
  final hovered = ValueNotifier(false);
  final focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    focusNode.addListener(onFocusChange);

    final inherited =
        context.read<ShadSelectState<Object?>>() as ShadSelectState<T>;
    final selected = inherited.controller.value.contains(widget.value);
    if (selected && inherited.ensureSelectedVisible) {
      focusNode.requestFocus();
      // scroll to the selected option
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.maybeOf(
          context,
        )?.position.ensureVisible(context.findRenderObject()!);
      });
    }
  }

  @override
  void dispose() {
    focusNode
      ..removeListener(onFocusChange)
      ..dispose();
    hovered.dispose();
    super.dispose();
  }

  void onFocusChange() {
    hovered.value = focusNode.hasFocus;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final inheritedSelect =
        context.watch<ShadSelectState<Object?>>() as ShadSelectState<T>;
    final selected = inheritedSelect.controller.value.contains(widget.value);

    final effectiveHoveredBackgroundColor =
        theme.optionTheme.hoveredBackgroundColor ?? theme.colorScheme.accent;

    final effectivePadding =
        widget.padding ??
        theme.optionTheme.padding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 6);

    final effectiveTextStyle =
        widget.textStyle ??
        theme.optionTheme.textStyle ??
        theme.textTheme.muted.fallback(
          color: theme.colorScheme.popoverForeground,
        );

    final effectiveSelectedTextStyle =
        widget.selectedTextStyle ??
        theme.optionTheme.selectedTextStyle ??
        theme.textTheme.muted.fallback(
          color: theme.colorScheme.popoverForeground,
        );

    final effectiveSelectedBackgroundColor =
        widget.selectedBackgroundColor ??
        theme.optionTheme.selectedBackgroundColor;

    final effectiveBackgroundColor =
        widget.backgroundColor ?? theme.optionTheme.backgroundColor;

    final effectiveRadius =
        widget.radius ?? theme.optionTheme.radius ?? theme.radius;

    final effectiveSelectedIcon = Visibility.maintain(
      visible: selected,
      child:
          widget.selectedIcon ??
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Icon(
              LucideIcons.check,
              size: 16,
              color:
                  theme.optionTheme.selectedIconColor ??
                  theme.colorScheme.popoverForeground,
            ),
          ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): () {
          inheritedSelect.select(widget.value);
        },
      },
      child: Focus(
        focusNode: focusNode,
        child: ShadGestureDetector(
          behavior: HitTestBehavior.opaque,
          cursor: SystemMouseCursors.click,
          onHoverChange: (value) {
            hovered.value = value;
          },
          onTap: () => inheritedSelect.select(widget.value),
          child: ValueListenableBuilder(
            valueListenable: hovered,
            builder: (context, hovered, child) {
              final resolvedBackgroundColor = hovered
                  ? effectiveHoveredBackgroundColor
                  : selected
                  ? effectiveSelectedBackgroundColor
                  : effectiveBackgroundColor;

              return Container(
                padding: effectivePadding,
                decoration: BoxDecoration(
                  color: resolvedBackgroundColor,
                  borderRadius: effectiveRadius,
                ),
                child: child,
              );
            },
            child: Row(
              textDirection: widget.direction,
              children: [
                Expanded(
                  child: DefaultTextStyle(
                    style: selected
                        ? effectiveSelectedTextStyle
                        : effectiveTextStyle,
                    child: widget.child,
                  ),
                ),
                effectiveSelectedIcon,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
