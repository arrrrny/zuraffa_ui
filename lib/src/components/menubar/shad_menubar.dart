part of '../menubar.dart';

/// A menubar that contains a list of items, typically a list of
/// [ShadMenubarItem].
class ShadMenubar extends StatefulWidget {
  /// Creates the menubar with the given [items].
  const ShadMenubar({
    super.key,
    required this.items,
    this.radius,
    this.controller,
    this.padding,
    this.backgroundColor,
    this.border,
    this.selectOnHover,
  });

  /// {@template ShadMenubar.items}
  /// The items of the menubar
  /// {@endtemplate}
  final Iterable<Widget> items;

  /// {@template ShadMenubar.radius}
  /// The radius of the menubar, default to `theme.radius`
  /// {@endtemplate}
  final BorderRadiusGeometry? radius;

  /// {@macro ShadMenubarController}
  final ShadMenubarController? controller;

  /// {@template ShadMenubar.padding}
  /// The padding of the menubar, default to `EdgeInsets.all(4)`
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadMenubar.backgroundColor}
  /// The background color of the menubar, default to `null`
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template ShadMenubar.border}
  /// The border of the menubar, default to
  /// `ShadBorder.all(color: theme.colorScheme.border, width: 1)`
  /// {@endtemplate}
  final ShadBorder? border;

  /// {@template ShadMenubar.selectOnHover}
  /// Whether to select the item when hovered, defaults to `true`
  /// {@endtemplate}
  final bool? selectOnHover;

  @override
  State<ShadMenubar> createState() => _ShadMenubarState();
}
