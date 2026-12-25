part of 'package:zuraffa_ui/src/components/item.dart';

/// The variant of the [ShadItem].
enum ShadItemVariant { primary, outline, muted }

/// The size of the [ShadItem].
enum ShadItemSize { regular, sm }

/// The variant of the [ShadItemMedia].
enum ShadItemMediaVariant { primary, icon, image }

/// Returns the theme of the closest [ShadItem], or the primary item theme
/// when used outside of an item.
ShadItemTheme _itemTheme(BuildContext context) {
  return context.maybeWatch<ShadItemTheme>() ??
      ShadTheme.of(context).primaryItemTheme;
}

/// {@template ShadItem}
/// A versatile row to display content with media, a title, a description
/// and actions, styled according to the Shadcn UI design system.
///
/// The item expands to the width of its parent, so it must be placed in a
/// widget that provides a bounded width.
/// {@endtemplate}
class ShadItem extends StatefulWidget {
  /// {@macro ShadItem}
  const ShadItem({
    super.key,
    this.header,
    this.media,
    this.title,
    this.description,
    this.child,
    this.actions,
    this.footer,
    this.size,
    this.padding,
    this.gap,
    this.decoration,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.titleStyle,
    this.descriptionStyle,
    this.descriptionMaxLines,
    this.contentSpacing,
    this.cursor,
    this.textDirection,
    this.onPressed,
    this.enabled = true,
    this.link = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.statesController,
  }) : variant = ShadItemVariant.primary;

  /// {@macro ShadItem}
  const ShadItem.outline({
    super.key,
    this.header,
    this.media,
    this.title,
    this.description,
    this.child,
    this.actions,
    this.footer,
    this.size,
    this.padding,
    this.gap,
    this.decoration,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.titleStyle,
    this.descriptionStyle,
    this.descriptionMaxLines,
    this.contentSpacing,
    this.cursor,
    this.textDirection,
    this.onPressed,
    this.enabled = true,
    this.link = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.statesController,
  }) : variant = ShadItemVariant.outline;

  /// {@macro ShadItem}
  const ShadItem.muted({
    super.key,
    this.header,
    this.media,
    this.title,
    this.description,
    this.child,
    this.actions,
    this.footer,
    this.size,
    this.padding,
    this.gap,
    this.decoration,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.titleStyle,
    this.descriptionStyle,
    this.descriptionMaxLines,
    this.contentSpacing,
    this.cursor,
    this.textDirection,
    this.onPressed,
    this.enabled = true,
    this.link = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.statesController,
  }) : variant = ShadItemVariant.muted;

  /// {@macro ShadItem}
  const ShadItem.raw({
    super.key,
    required this.variant,
    this.header,
    this.media,
    this.title,
    this.description,
    this.child,
    this.actions,
    this.footer,
    this.size,
    this.padding,
    this.gap,
    this.decoration,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.titleStyle,
    this.descriptionStyle,
    this.descriptionMaxLines,
    this.contentSpacing,
    this.cursor,
    this.textDirection,
    this.onPressed,
    this.enabled = true,
    this.link = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.statesController,
  });

  /// {@template ShadItem.variant}
  /// The variant of the item, defaults to [ShadItemVariant.primary].
  /// {@endtemplate}
  final ShadItemVariant variant;

  /// {@template ShadItem.header}
  /// The widget displayed above the item content, spanning the full width
  /// of the item, usually a [ShadItemHeader].
  /// {@endtemplate}
  final Widget? header;

  /// {@template ShadItem.media}
  /// The widget displayed at the start of the item, usually a
  /// [ShadItemMedia].
  ///
  /// When a [description] is provided, the media is aligned to the top of
  /// the content, otherwise it is vertically centered.
  /// {@endtemplate}
  final Widget? media;

  /// {@template ShadItem.title}
  /// The title of the item, rendered inside a [ShadItemTitle].
  /// {@endtemplate}
  final Widget? title;

  /// {@template ShadItem.description}
  /// The description of the item, rendered inside a [ShadItemDescription].
  /// {@endtemplate}
  final Widget? description;

  /// {@template ShadItem.child}
  /// Additional content displayed below the [description].
  /// {@endtemplate}
  final Widget? child;

  /// {@template ShadItem.actions}
  /// The widget displayed at the end of the item, usually a
  /// [ShadItemActions].
  /// {@endtemplate}
  final Widget? actions;

  /// {@template ShadItem.footer}
  /// The widget displayed below the item content, spanning the full width
  /// of the item, usually a [ShadItemFooter].
  /// {@endtemplate}
  final Widget? footer;

  /// {@template ShadItem.size}
  /// The size of the item, defaults to [ShadItemSize.regular].
  /// {@endtemplate}
  final ShadItemSize? size;

  /// {@template ShadItem.padding}
  /// The padding of the item, defaults to `EdgeInsets.all(16)` for
  /// [ShadItemSize.regular] and
  /// `EdgeInsets.symmetric(horizontal: 16, vertical: 12)` for
  /// [ShadItemSize.sm].
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadItem.gap}
  /// The gap between the [media], the content and the [actions], and
  /// between the [header], the content and the [footer].
  ///
  /// Defaults to 16 for [ShadItemSize.regular] and 10 for [ShadItemSize.sm].
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadItem.decoration}
  /// The decoration of the item, merged with the theme decoration.
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadItem.backgroundColor}
  /// The background color of the item.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template ShadItem.hoverBackgroundColor}
  /// The background color of the item when hovered, only used when
  /// [onPressed] is not null.
  ///
  /// Defaults to `ShadColorScheme.accent` with 50% opacity.
  /// {@endtemplate}
  final Color? hoverBackgroundColor;

  /// {@macro ShadItemTitle.style}
  final TextStyle? titleStyle;

  /// {@macro ShadItemDescription.style}
  final TextStyle? descriptionStyle;

  /// {@macro ShadItemDescription.maxLines}
  final int? descriptionMaxLines;

  /// {@macro ShadItemContent.spacing}
  final double? contentSpacing;

  /// {@template ShadItem.cursor}
  /// The mouse cursor of the item when [onPressed] is not null, defaults to
  /// [SystemMouseCursors.click].
  /// {@endtemplate}
  final MouseCursor? cursor;

  /// {@template ShadItem.textDirection}
  /// The text direction of the item, defaults to the ambient
  /// [Directionality].
  /// {@endtemplate}
  final TextDirection? textDirection;

  /// {@template ShadItem.onPressed}
  /// Called when the item is tapped or activated with the keyboard.
  ///
  /// When null, the item is not interactive: it can't be focused and has no
  /// hover style.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@template ShadItem.enabled}
  /// Whether the item is enabled, defaults to true.
  ///
  /// Only used when [onPressed] is not null. A static item is never disabled.
  /// A disabled item also prevents its [actions] from getting the focus.
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadItem.link}
  /// Whether the item navigates somewhere, like a link on the web, defaults to
  /// false.
  ///
  /// A link item is announced as a link instead of a button and is activated
  /// with Enter only, not with Space.
  /// {@endtemplate}
  final bool link;

  /// {@macro ShadButton.focusNode}
  final FocusNode? focusNode;

  /// {@macro ShadButton.autofocus}
  final bool autofocus;

  /// {@template ShadItem.onFocusChange}
  /// Called when the item gains or loses the focus.
  ///
  /// Only the item's own focus is reported, not the focus of its [actions].
  /// {@endtemplate}
  final ValueChanged<bool>? onFocusChange;

  /// {@macro ShadButton.onHoverChange}
  final ValueChanged<bool>? onHoverChange;

  /// {@macro ShadButton.statesController}
  final ShadStatesController? statesController;

  @override
  State<ShadItem> createState() => _ShadItemState();
}
