part of '../button.dart';


/// Variants available for the [ShadButton] widget.
enum ShadButtonVariant {
  primary,
  destructive,
  outline,
  secondary,
  ghost,
  link,
}

/// Size options available for the [ShadButton] widget.
enum ShadButtonSize {
  regular,
  sm,
  lg,
}

/// A highly customizable button widget with variant and size options.
///
/// The [ShadButton] widget provides a flexible button with multiple styling
/// variants (primary, destructive, outline, secondary, ghost, link) and sizes
/// (regular, small, large).
/// It supports rich interaction states (hover, press, focus) and can include leading/trailing
/// widgets alongside text. Use named constructors for specific variants or
/// [ShadButton.raw] for full control.
