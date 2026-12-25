part of '../toggle_group.dart';

/// {@template ShadToggleGroupItem}
/// An item of a [ShadToggleGroup].
///
/// The variant and size of the item are given by the group.
/// {@endtemplate}
class ShadToggleGroupItem<T> extends StatelessWidget {
  /// {@macro ShadToggleGroupItem}
  const ShadToggleGroupItem({
    super.key,
    required this.value,
    this.enabled = true,
    this.child,
    this.leading,
    this.trailing,
    this.padding,
    this.width,
    this.decoration,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
  });

  /// {@template ShadToggleGroupItem.value}
  /// The value of the item, used to identify it in the group.
  /// {@endtemplate}
  final T value;

  /// {@template ShadToggleGroupItem.enabled}
  /// Whether the item is enabled, defaults to true.
  ///
  /// The item is also disabled when the group is disabled.
  /// {@endtemplate}
  final bool enabled;

  /// {@macro ShadToggle.child}
  final Widget? child;

  /// {@macro ShadToggle.leading}
  final Widget? leading;

  /// {@macro ShadToggle.trailing}
  final Widget? trailing;

  /// {@template ShadToggleGroupItem.padding}
  /// The padding of the item, defaults to 12 horizontally.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@macro ShadToggle.width}
  final double? width;

  /// {@macro ShadToggle.decoration}
  final ShadDecoration? decoration;

  /// {@template ShadToggleGroupItem.focusNode}
  /// The focus node of the item, created by the group if null.
  ///
  /// The group sets its `skipTraversal` so that only one item is a Tab stop,
  /// and restores it when the item leaves the group.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@macro ShadButton.autofocus}
  final bool autofocus;

  /// {@macro ShadButton.onFocusChange}
  final ValueChanged<bool>? onFocusChange;

  /// {@macro ShadButton.onHoverChange}
  final ValueChanged<bool>? onHoverChange;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);
    // No cast to the item's type: a group can hold items of a narrower type,
    // e.g. ShadToggleGroupItem<String> in a ShadToggleGroup<Object>.
    final group = context.watch<ShadToggleGroupState<Object?>>();
    final groupTheme = theme.toggleGroupTheme;

    final effectiveVariant =
        group.widget.variant ?? groupTheme.variant ?? ShadToggleVariant.primary;
    final effectiveAxis =
        group.widget.axis ?? groupTheme.axis ?? Axis.horizontal;
    final effectiveSpacing = group.widget.spacing ?? groupTheme.spacing ?? 0;

    var effectiveDecoration = decoration;
    if (effectiveSpacing == 0) {
      final items = group.widget.items;
      effectiveDecoration = _joinedDecoration(
        context,
        theme: theme,
        variant: effectiveVariant,
        axis: effectiveAxis,
        isFirst: items.first.value == value,
        isLast: items.last.value == value,
      ).merge(decoration);
    }

    return ValueListenableBuilder(
      valueListenable: group.controller,
      builder: (context, _, _) {
        return ShadToggle.raw(
          variant: effectiveVariant,
          size: group.widget.size ?? groupTheme.size,
          value: group.isSelected(value),
          onChanged: (_) => group.select(value),
          enabled: group.widget.enabled && enabled,
          padding:
              padding ??
              groupTheme.itemPadding ??
              const EdgeInsets.symmetric(horizontal: 12),
          width: width,
          minWidth: 0,
          mutuallyExclusive: group.widget.type == ShadToggleGroupType.single,
          decoration: effectiveDecoration,
          focusNode: group.focusNodeFor(this),
          autofocus: autofocus,
          onFocusChange: (focused) {
            group.onItemFocusChange(value, focused: focused);
            onFocusChange?.call(focused);
          },
          onHoverChange: onHoverChange,
          leading: leading,
          trailing: trailing,
          child: child,
        );
      },
    );
  }

  /// Rounds only the outer corners of the group and, for the outline variant,
  /// removes the border shared with the previous item.
  ShadDecoration _joinedDecoration(
    BuildContext context, {
    required ShadThemeData theme,
    required ShadToggleVariant variant,
    required Axis axis,
    required bool isFirst,
    required bool isLast,
  }) {
    final textDirection = Directionality.of(context);
    final toggleTheme = switch (variant) {
      ShadToggleVariant.primary => theme.primaryToggleTheme,
      ShadToggleVariant.outline => theme.outlineToggleTheme,
    };

    final isLtr = textDirection == TextDirection.ltr;
    final (keepLeft, keepRight, keepTop, keepBottom) = switch (axis) {
      Axis.horizontal => (
        isLtr ? isFirst : isLast,
        isLtr ? isLast : isFirst,
        true,
        true,
      ),
      Axis.vertical => (true, true, isFirst, isLast),
    };

    BorderRadiusGeometry? join(BorderRadiusGeometry? radius) {
      if (radius == null) return null;
      final r = radius.resolve(textDirection);
      return BorderRadius.only(
        topLeft: keepLeft && keepTop ? r.topLeft : Radius.zero,
        topRight: keepRight && keepTop ? r.topRight : Radius.zero,
        bottomLeft: keepLeft && keepBottom ? r.bottomLeft : Radius.zero,
        bottomRight: keepRight && keepBottom ? r.bottomRight : Radius.zero,
      );
    }

    const noSide = ShadBorderSide(width: 0);
    final dropSharedSide = !isFirst && variant == ShadToggleVariant.outline;
    final dropStart = dropSharedSide && axis == Axis.horizontal;
    final left = dropStart && isLtr ? noSide : null;
    final right = dropStart && !isLtr ? noSide : null;
    final top = dropSharedSide && axis == Axis.vertical ? noSide : null;

    final radius = join(toggleTheme.decoration?.border?.radius ?? theme.radius);
    final border = ShadBorder(
      radius: radius,
      left: left,
      right: right,
      top: top,
    );

    // Only override the focus ring the theme actually uses, otherwise the
    // focused item would lose its border.
    return switch (theme.disableSecondaryBorder) {
      // Draw the ring inside the item, an outward ring would be painted over
      // by the next item.
      false => ShadDecoration(
        border: border,
        secondaryFocusedBorder: ShadBorder(radius: radius, offset: 0),
      ),
      true => ShadDecoration(
        border: border,
        focusedBorder: dropSharedSide
            ? _focusedBorderWithSharedSide(
                theme,
                toggleTheme,
                textDirection,
                radius: join(theme.decoration.focusedBorder?.radius),
                left: left != null,
                right: right != null,
                top: top != null,
              )
            : ShadBorder(radius: join(theme.decoration.focusedBorder?.radius)),
      ),
    };
  }

  /// The focused border replaces the border, so on the shared side it must
  /// take the same space as the unfocused border, otherwise the item changes
  /// size when focused. That side gets a ring as wide as that space allows.
  ShadBorder _focusedBorderWithSharedSide(
    ShadThemeData theme,
    ShadToggleTheme toggleTheme,
    TextDirection textDirection, {
    required BorderRadiusGeometry? radius,
    required bool left,
    required bool right,
    required bool top,
  }) {
    // The same layers ShadDecorator merges.
    final unfocused = const ShadBorder()
        .merge(theme.decoration.border)
        .merge(theme.ghostButtonTheme.decoration?.border)
        .merge(toggleTheme.decoration?.border);
    final focused = const ShadBorder()
        .merge(theme.decoration.focusedBorder)
        .merge(theme.ghostButtonTheme.decoration?.focusedBorder)
        .merge(toggleTheme.decoration?.focusedBorder);
    // The dropped side has no width, so its space is only the padding.
    final space = (unfocused.padding ?? EdgeInsets.zero).resolve(textDirection);
    final padding = (focused.padding ?? EdgeInsets.zero).resolve(textDirection);

    ShadBorderSide? side(bool dropped, ShadBorderSide? focusedSide, double s) =>
        dropped ? ShadBorderSide(width: min(focusedSide?.width ?? 0, s)) : null;
    double? inset(bool dropped, ShadBorderSide? focusedSide, double s) =>
        dropped ? s - min(focusedSide?.width ?? 0, s) : null;

    return ShadBorder(
      radius: radius,
      left: side(left, focused.left, space.left),
      right: side(right, focused.right, space.right),
      top: side(top, focused.top, space.top),
      padding: padding.copyWith(
        left: inset(left, focused.left, space.left),
        right: inset(right, focused.right, space.right),
        top: inset(top, focused.top, space.top),
      ),
    );
  }
}
