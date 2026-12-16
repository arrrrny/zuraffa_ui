/// ZUI-003: the responsive window-size buckets the UiNode AST resolves against.
///
/// Thresholds are the issue contract: compact < 600dp, medium 600-840dp,
/// expanded > 840dp. They are independent of the component layer's
/// `ShadBreakpoints` scale (tn/sm/md/lg/xl/xxl), which sizes widgets; this enum
/// sizes a document's style overrides.
enum ZfaBreakpoint {
  compact,
  medium,
  expanded;

  /// Exclusive upper bound of [compact], in logical pixels.
  static const double compactMaxWidth = 600;

  /// Inclusive upper bound of [medium], in logical pixels.
  static const double mediumMaxWidth = 840;

  /// The bucket [width] falls in.
  static ZfaBreakpoint fromWidth(double width) {
    if (width < compactMaxWidth) return compact;
    if (width <= mediumMaxWidth) return medium;
    return expanded;
  }
}
