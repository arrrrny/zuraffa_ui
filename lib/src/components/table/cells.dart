part of '../table.dart';

/// Enum representing different variants of [ShadTableCell].
enum ShadTableCellVariant {
  /// Variant for header cells.
  header,

  /// Variant for regular data cells.
  cell,

  /// Variant for footer cells.
  footer,
}

/// {@template ShadTableCell}
/// A cell widget for use within [ShadTable].
///
/// Provides styling and structure for table cells, including header and footer
/// variants.
/// {@endtemplate}
class ShadTableCell extends TableViewCell {
  /// {@macro ShadTableCell}
  const ShadTableCell({
    super.key,
    required super.child,
    this.alignment,
    this.height,
    this.padding,
    this.style,
  }) : variant = ShadTableCellVariant.cell;

  /// Creates a [ShadTableCell] with the header variant.
  ///
  /// {@macro ShadTableCell}
  const ShadTableCell.header({
    super.key,
    required super.child,
    this.alignment,
    this.height,
    this.padding,
    this.style,
  }) : variant = ShadTableCellVariant.header;

  /// Creates a [ShadTableCell] with the footer variant.
  ///
  /// {@macro ShadTableCell}
  const ShadTableCell.footer({
    super.key,
    required super.child,
    this.alignment,
    this.height,
    this.padding,
    this.style,
  }) : variant = ShadTableCellVariant.footer;

  /// Creates a [ShadTableCell] with a raw variant, allowing explicit variant
  /// specification.
  ///
  /// {@macro ShadTableCell}
  const ShadTableCell.raw({
    super.key,
    required this.variant,
    required super.child,
    this.alignment,
    this.height,
    this.padding,
    this.style,
  });

  /// {@template ShadTableCell.variant}
  /// The variant of the table cell, determining its styling.
  /// {@endtemplate}
  final ShadTableCellVariant variant;

  /// {@template ShadTableCell.alignment}
  /// Alignment of the cell's content.
  /// {@endtemplate}
  final AlignmentGeometry? alignment;

  /// {@template ShadTableCell.height}
  /// Height of the table cell.
  /// {@endtemplate}
  final double? height;

  /// {@template ShadTableCell.padding}
  /// Padding within the table cell.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadTableCell.style}
  /// Text style for the cell's content.
  /// {@endtemplate}
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final effectiveAlignment =
        alignment ??
        theme.tableTheme.cellAlignment ??
        AlignmentDirectional.centerStart;

    final effectiveHeight = height ?? theme.tableTheme.cellHeight ?? 48;

    final effectivePadding =
        padding ??
        theme.tableTheme.cellPadding ??
        const EdgeInsets.symmetric(horizontal: 16);

    final textStyle =
        style ??
        switch (variant) {
          ShadTableCellVariant.cell =>
            (theme.tableTheme.cellStyle ?? theme.textTheme.muted).fallback(
              color: theme.colorScheme.foreground,
            ),
          ShadTableCellVariant.header =>
            (theme.tableTheme.cellHeaderStyle ??
                    theme.textTheme.muted.copyWith(fontWeight: FontWeight.w500))
                .fallback(color: theme.colorScheme.foreground),
          ShadTableCellVariant.footer =>
            (theme.tableTheme.cellFooterStyle ??
                    theme.textTheme.muted.copyWith(fontWeight: FontWeight.w500))
                .fallback(color: theme.colorScheme.foreground),
        };

    return TableViewCell(
      child: Container(
        height: effectiveHeight,
        alignment: effectiveAlignment,
        padding: effectivePadding,
        child: DefaultTextStyle(style: textStyle, child: child),
      ),
    );
  }
}
