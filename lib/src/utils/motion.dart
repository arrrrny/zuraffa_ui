import 'package:flutter/widgets.dart';

/// The duration an overlay animates for, honoring the platform's
/// "reduce motion" accessibility setting ([MediaQueryData.disableAnimations]).
///
/// Every overlay and toast in the engine goes through this helper, so
/// `MediaQuery.disableAnimationsOf` is respected uniformly instead of in one
/// component at a time. Zero keeps the state transitions (open/close) intact
/// while removing the travel itself.
Duration zfaMotionDuration(BuildContext context, Duration duration) {
  final disabled = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return disabled ? Duration.zero : duration;
}
