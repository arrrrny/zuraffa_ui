part of '../select.dart';

/// Builder for the selected option widget in [ShadSelect].
typedef ShadSelectedOptionBuilder<T> =
    Widget Function(
      BuildContext context,
      T value,
    );

/// Defines the different variants of the [ShadSelect] widget.
enum ShadSelectVariant { primary, search, multiple, multipleWithSearch }

/// A customizable select dropdown widget with various variants and options.
///
/// It supports single and multiple selection, search functionality, and
/// extensive customization through various properties.
