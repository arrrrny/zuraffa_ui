part of 'package:zuraffa_ui/src/components/item.dart';

/// {@template ShadItemMedia}
/// The media of a [ShadItem], like an icon, an avatar or an image.
/// {@endtemplate}
class ShadItemMedia extends StatelessWidget {
  /// {@macro ShadItemMedia}
  const ShadItemMedia({
    super.key,
    required Widget this.child,
  }) : variant = ShadItemMediaVariant.primary,
       src = null,
       fit = null,
       placeholder = null,
       size = null,
       iconSize = null,
       radius = null,
       backgroundColor = null,
       borderColor = null;

  /// Displays the [child] icon inside a bordered, muted square.
  const ShadItemMedia.icon({
    super.key,
    required Widget this.child,
    this.size,
    this.iconSize,
    this.radius,
    this.backgroundColor,
    this.borderColor,
  }) : variant = ShadItemMediaVariant.icon,
       src = null,
       fit = null,
       placeholder = null;

  /// Displays the [src] image clipped inside a square, covering it by
  /// default.
  const ShadItemMedia.image({
    super.key,
    required this.src,
    this.fit,
    this.placeholder,
    this.size,
    this.radius,
  }) : variant = ShadItemMediaVariant.image,
       child = null,
       iconSize = null,
       backgroundColor = null,
       borderColor = null;

  /// {@macro ShadItemMedia}
  const ShadItemMedia.raw({
    super.key,
    required this.variant,
    this.child,
    this.src,
    this.fit,
    this.placeholder,
    this.size,
    this.iconSize,
    this.radius,
    this.backgroundColor,
    this.borderColor,
  }) : assert(
         variant == ShadItemMediaVariant.image ? src != null : child != null,
         'An image media needs a src, the other variants need a child',
       );

  /// {@template ShadItemMedia.variant}
  /// The variant of the media, defaults to [ShadItemMediaVariant.primary].
  /// {@endtemplate}
  final ShadItemMediaVariant variant;

  /// {@template ShadItemMedia.child}
  /// The content of the media, not used by [ShadItemMediaVariant.image].
  /// {@endtemplate}
  final Widget? child;

  /// {@template ShadItemMedia.src}
  /// The source of a [ShadItemMediaVariant.image] media, like a network url,
  /// an asset path or a file.
  ///
  /// Handled by [UniversalImage] for rendering.
  /// {@endtemplate}
  final Object? src;

  /// {@template ShadItemMedia.fit}
  /// How the image of a [ShadItemMediaVariant.image] media fits the square,
  /// defaults to [BoxFit.cover].
  /// {@endtemplate}
  final BoxFit? fit;

  /// {@template ShadItemMedia.placeholder}
  /// The widget displayed while the image of a [ShadItemMediaVariant.image]
  /// media is loading or when it fails to load.
  /// {@endtemplate}
  final Widget? placeholder;

  /// {@template ShadItemMedia.size}
  /// The size of the media square, defaults to 32 for
  /// [ShadItemMediaVariant.icon] and 40 for [ShadItemMediaVariant.image].
  /// {@endtemplate}
  final double? size;

  /// {@template ShadItemMedia.iconSize}
  /// The size of the icon of a [ShadItemMediaVariant.icon] media, defaults
  /// to 16.
  /// {@endtemplate}
  final double? iconSize;

  /// {@template ShadItemMedia.radius}
  /// The border radius of the media square, defaults to 4.
  /// {@endtemplate}
  final BorderRadius? radius;

  /// {@template ShadItemMedia.backgroundColor}
  /// The background color of a [ShadItemMediaVariant.icon] media.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template ShadItemMedia.borderColor}
  /// The border color of a [ShadItemMediaVariant.icon] media.
  /// {@endtemplate}
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);
    final itemTheme = _itemTheme(context);

    final effectiveRadius =
        radius ??
        itemTheme.mediaRadius ??
        const BorderRadius.all(Radius.circular(4));

    switch (variant) {
      case ShadItemMediaVariant.primary:
        return child!;
      case ShadItemMediaVariant.icon:
        final effectiveSize = size ?? itemTheme.mediaIconContainerSize ?? 32;
        return SizedBox.square(
          dimension: effectiveSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color:
                  backgroundColor ??
                  itemTheme.mediaBackgroundColor ??
                  theme.colorScheme.muted,
              border: Border.all(
                color:
                    borderColor ??
                    itemTheme.mediaBorderColor ??
                    theme.colorScheme.border,
              ),
              borderRadius: effectiveRadius,
            ),
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(
                  size: iconSize ?? itemTheme.mediaIconSize ?? 16,
                ),
                child: child!,
              ),
            ),
          ),
        );
      case ShadItemMediaVariant.image:
        final effectiveSize = size ?? itemTheme.mediaImageSize ?? 40;
        return SizedBox.square(
          dimension: effectiveSize,
          child: ClipRRect(
            borderRadius: effectiveRadius,
            child: UniversalImage(
              src,
              width: effectiveSize,
              height: effectiveSize,
              fit: fit ?? itemTheme.mediaImageFit ?? BoxFit.cover,
              placeholder: placeholder,
            ),
          ),
        );
    }
  }
}
