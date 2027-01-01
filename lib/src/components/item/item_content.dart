part of 'package:zuraffa_ui/src/components/item.dart';

/// {@template ShadItemContent}
/// Stacks the title, the description and any other content of a
/// [ShadItem] vertically.
/// {@endtemplate}
class ShadItemContent extends StatelessWidget {
  /// {@macro ShadItemContent}
  const ShadItemContent({
    super.key,
    required this.children,
    this.spacing,
  });

  /// {@template ShadItemContent.children}
  /// The widgets to stack vertically.
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template ShadItemContent.spacing}
  /// The vertical spacing between the title, the description and the rest of
  /// the content, defaults to 4.
  /// {@endtemplate}
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing ?? _itemTheme(context).contentSpacing ?? 4,
      children: children,
    );
  }
}

/// {@template ShadItemTitle}
/// The title of a [ShadItem].
/// {@endtemplate}
class ShadItemTitle extends StatelessWidget {
  /// {@macro ShadItemTitle}
  const ShadItemTitle({
    super.key,
    required this.child,
    this.style,
  });

  /// {@template ShadItemTitle.child}
  /// The title widget, usually a [Text].
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadItemTitle.style}
  /// The text style of the title, defaults to `ShadTextTheme.small`.
  /// {@endtemplate}
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);

    return DefaultTextStyle.merge(
      style: style ?? _itemTheme(context).titleStyle ?? theme.textTheme.small,
      child: child,
    );
  }
}

/// {@template ShadItemDescription}
/// The description of a [ShadItem].
/// {@endtemplate}
class ShadItemDescription extends StatelessWidget {
  /// {@macro ShadItemDescription}
  const ShadItemDescription({
    super.key,
    required this.child,
    this.style,
    this.maxLines,
  });

  /// {@template ShadItemDescription.child}
  /// The description widget, usually a [Text].
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadItemDescription.style}
  /// The text style of the description, defaults to `ShadTextTheme.muted`.
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template ShadItemDescription.maxLines}
  /// The maximum number of lines of the description, defaults to 2.
  /// {@endtemplate}
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);
    final itemTheme = _itemTheme(context);

    return DefaultTextStyle.merge(
      style: style ?? itemTheme.descriptionStyle ?? theme.textTheme.muted,
      maxLines: maxLines ?? itemTheme.descriptionMaxLines ?? 2,
      overflow: TextOverflow.ellipsis,
      child: child,
    );
  }
}

/// {@template ShadItemActions}
/// The actions of a [ShadItem], like buttons, displayed in a row.
/// {@endtemplate}
class ShadItemActions extends StatelessWidget {
  /// {@macro ShadItemActions}
  const ShadItemActions({
    super.key,
    required this.children,
    this.spacing,
  });

  /// {@template ShadItemActions.children}
  /// The actions to display.
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template ShadItemActions.spacing}
  /// The spacing between the actions, defaults to 8.
  /// {@endtemplate}
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing ?? _itemTheme(context).actionsSpacing ?? 8,
      children: children,
    );
  }
}
