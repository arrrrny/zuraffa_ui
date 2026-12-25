part of 'package:zuraffa_ui/src/components/item.dart';

/// {@template ShadItemHeader}
/// The header of a [ShadItem], displayed above the item content.
///
/// The children are spread across the full width of the item.
/// {@endtemplate}
class ShadItemHeader extends StatelessWidget {
  /// {@macro ShadItemHeader}
  const ShadItemHeader({
    super.key,
    required this.children,
    this.spacing,
  });

  /// {@template ShadItemHeader.children}
  /// The widgets to display in the header.
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template ShadItemHeader.spacing}
  /// The spacing between the children, defaults to 8.
  /// {@endtemplate}
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: spacing ?? _itemTheme(context).headerSpacing ?? 8,
      children: children,
    );
  }
}

/// {@template ShadItemFooter}
/// The footer of a [ShadItem], displayed below the item content.
///
/// The children are spread across the full width of the item.
/// {@endtemplate}
class ShadItemFooter extends StatelessWidget {
  /// {@macro ShadItemFooter}
  const ShadItemFooter({
    super.key,
    required this.children,
    this.spacing,
  });

  /// {@template ShadItemFooter.children}
  /// The widgets to display in the footer.
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template ShadItemFooter.spacing}
  /// The spacing between the children, defaults to 8.
  /// {@endtemplate}
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: spacing ?? _itemTheme(context).footerSpacing ?? 8,
      children: children,
    );
  }
}

/// {@template ShadItemGroup}
/// Groups multiple [ShadItem]s in a vertical list, optionally separated by
/// [ShadItemSeparator]s.
/// {@endtemplate}
class ShadItemGroup extends StatelessWidget {
  /// {@macro ShadItemGroup}
  const ShadItemGroup({
    super.key,
    required this.children,
    this.spacing,
  });

  /// {@template ShadItemGroup.children}
  /// The items of the group.
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template ShadItemGroup.spacing}
  /// The spacing between the items, defaults to 0.
  /// {@endtemplate}
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing ?? _itemTheme(context).groupSpacing ?? 0,
      children: children,
    );
  }
}

/// {@template ShadItemSeparator}
/// A horizontal separator between the items of a [ShadItemGroup].
/// {@endtemplate}
class ShadItemSeparator extends StatelessWidget {
  /// {@macro ShadItemSeparator}
  const ShadItemSeparator({
    super.key,
    this.margin,
    this.thickness,
    this.color,
  });

  /// {@template ShadItemSeparator.margin}
  /// The margin of the separator, defaults to [EdgeInsets.zero].
  /// {@endtemplate}
  final EdgeInsetsGeometry? margin;

  /// {@macro ShadSeparator.thickness}
  final double? thickness;

  /// {@macro ShadSeparator.color}
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ShadSeparator.horizontal(
      margin: margin ?? EdgeInsets.zero,
      thickness: thickness,
      color: color,
    );
  }
}
