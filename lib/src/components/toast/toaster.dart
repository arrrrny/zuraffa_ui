part of '../toast.dart';

/// A widget that manages and displays toasts within the widget tree.
///
/// The [ShadToaster] widget acts as a provider for toast notifications,
/// displaying them as overlays on top of its child widget. It uses an
/// [InheritedWidget] to allow descendants to access its state and show toasts
/// via [ShadToaster.of].
class ShadToaster extends StatefulWidget {
  /// Creates a toaster widget that wraps the provided child.
  const ShadToaster({
    super.key,
    required this.child,
  });

  /// The widget below the toaster in the tree, over which toasts are displayed.
  /// Typically the main app content.
  final Widget child;

  @override
  State<ShadToaster> createState() => ShadToasterState();

  /// Retrieves the [ShadToasterState] from the nearest [ShadToaster] ancestor.
  ///
  /// Throws a [FlutterError] if no [ShadToaster] is found in the widget tree.
  static ShadToasterState of(BuildContext context) {
    final provider = maybeOf(context);
    if (provider == null) {
      throw FlutterError(
        '''Could not find ShadToaster InheritedWidget in the ancestor widget tree.''',
      );
    }
    return provider;
  }

  /// Attempts to retrieve the [ShadToasterState] from the nearest [ShadToaster]
  /// ancestor.
  ///
  /// Returns null if no [ShadToaster] is found, allowing optional access.
  static ShadToasterState? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ShadToasterScope>();
    return scope?.shadMessengerState;
  }
}

/// The state class for [ShadToaster], managing toast visibility and animations.
///
/// Controls the display, hiding, and timing of toasts using an animation
/// controller and timer, providing methods to show and hide toasts
/// programmatically.
class ShadToasterState extends State<ShadToaster>
    with TickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  final _visibleToast = ValueNotifier<ShadToast?>(null);
  final _shown = ValueNotifier(false);
  Timer? _timer;
  int _showGeneration = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _shown.dispose();
    _visibleToast.dispose();
    super.dispose();
  }

  void show(ShadToast toast) {
    if (!mounted) return;
    _showGeneration++;
    _timer?.cancel();
    _shown.value = true;
    _visibleToast.value = toast;
    _controller.forward(from: 0);
    final effectiveDuration = toast.duration ?? kDefaultToastDuration;
    _timer = Timer(effectiveDuration, hide);
  }

  Future<void> hide({bool animate = true}) async {
    if (!mounted) return;
    final generation = ++_showGeneration;
    _timer?.cancel();
    _shown.value = false;
    if (animate) {
      // A canceled TickerFuture never completes, so a plain await would leak
      // this call forever when the animation is restarted or the toaster is
      // disposed mid-flight.
      try {
        await _controller.forward(from: 0).orCancel;
      } on TickerCanceled {
        // A newer show()/hide() or dispose owns the state now; a plain
        // controller restart from ShadAnimate does not.
        if (mounted && generation == _showGeneration) {
          _visibleToast.value = null;
        }
        return;
      }
    }
    if (!mounted || generation != _showGeneration) return;
    _visibleToast.value = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ShadToasterScope(
      shadMessengerState: this,
      child: Stack(
        children: [
          widget.child,
          ValueListenableBuilder(
            valueListenable: _shown,
            builder: (context, visible, child) {
              return ValueListenableBuilder(
                valueListenable: _visibleToast,
                builder: (context, toast, child) {
                  final effectiveToastTheme = switch (toast?.variant) {
                    ShadToastVariant.primary || null => theme.primaryToastTheme,
                    ShadToastVariant.destructive => theme.destructiveToastTheme,
                  };
                  final effectiveAlignment =
                      toast?.alignment ??
                      effectiveToastTheme.alignment ??
                      Alignment.bottomRight;
                  final defaultAnimateIn = <Effect<Object?>>[
                    ...switch (effectiveAlignment) {
                      Alignment.bottomRight ||
                      Alignment.bottomLeft ||
                      Alignment.bottomCenter => [
                        const SlideEffect(
                          begin: Offset(0, 1),
                          end: Offset.zero,
                        ),
                      ],
                      Alignment.topRight ||
                      Alignment.topLeft ||
                      Alignment.topCenter => [
                        const SlideEffect(
                          begin: Offset(0, -1),
                          end: Offset.zero,
                        ),
                      ],
                      Alignment.centerRight ||
                      Alignment.topRight ||
                      Alignment.bottomRight => [
                        const SlideEffect(
                          begin: Offset(1, 0),
                          end: Offset.zero,
                        ),
                      ],
                      Alignment.centerLeft ||
                      Alignment.topLeft ||
                      Alignment.bottomLeft => [
                        const SlideEffect(
                          begin: Offset(-1, 0),
                          end: Offset.zero,
                        ),
                      ],
                      Alignment.center || Alignment() => [
                        const FadeEffect(),
                        const ScaleEffect(
                          begin: Offset(.95, .95),
                          end: Offset(1, 1),
                        ),
                      ],
                    },
                  ];

                  final defaultAnimateOut = <Effect<Object?>>[
                    ...switch (effectiveAlignment) {
                      Alignment.bottomRight ||
                      Alignment.topRight ||
                      Alignment.centerRight => const [
                        SlideEffect(
                          begin: Offset.zero,
                          end: Offset(1, 0),
                        ),
                      ],
                      Alignment.topLeft ||
                      Alignment.centerLeft ||
                      Alignment.bottomLeft => const [
                        SlideEffect(
                          begin: Offset.zero,
                          end: Offset(-1, 0),
                        ),
                      ],
                      Alignment.topCenter => [
                        const SlideEffect(
                          begin: Offset.zero,
                          end: Offset(0, -1),
                        ),
                      ],
                      Alignment.bottomCenter => [
                        const SlideEffect(
                          begin: Offset.zero,
                          end: Offset(0, 1),
                        ),
                      ],
                      Alignment.center || Alignment() => [
                        const FadeEffect(begin: 1, end: 0),
                        const ScaleEffect(
                          begin: Offset(1, 1),
                          end: Offset(.95, .95),
                        ),
                      ],
                    },
                  ];

                  final effectiveAnimateIn =
                      toast?.animateIn ??
                      effectiveToastTheme.animateIn ??
                      defaultAnimateIn;
                  final effectiveAnimateOut =
                      toast?.animateOut ??
                      effectiveToastTheme.animateOut ??
                      defaultAnimateOut;

                  final defaultOffset = switch (effectiveAlignment) {
                    Alignment.topCenter ||
                    Alignment.topLeft ||
                    Alignment.topRight => Offset(
                      16,
                      MediaQuery.paddingOf(context).top + 16,
                    ),
                    Alignment.bottomCenter ||
                    Alignment.bottomLeft ||
                    Alignment.bottomRight => Offset(
                      16,
                      MediaQuery.paddingOf(context).bottom + 16,
                    ),
                    _ => const Offset(16, 16),
                  };

                  final effectiveOffset =
                      toast?.offset ??
                      effectiveToastTheme.offset ??
                      defaultOffset;

                  // Reduced motion: no effects means a zero-length animation,
                  // so the toast appears and disappears without travelling.
                  final reduceMotion =
                      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
                  return ShadAnimate(
                    controller: _controller,
                    effects: reduceMotion
                        ? const <Effect<Object?>>[]
                        : visible
                        ? effectiveAnimateIn
                        : effectiveAnimateOut,
                    child: Align(
                      alignment: effectiveAlignment,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: effectiveOffset.dx,
                          vertical: effectiveOffset.dy,
                        ),
                        child: toast,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

/// An inherited widget that provides access to the [ShadToasterState].
///
/// Allows descendants to access the toaster state via [ShadToaster.of] or
/// [ShadToaster.maybeOf] for showing and hiding toasts.
class ShadToasterScope extends InheritedWidget {
  /// Creates a scope widget that holds the [ShadToasterState] and child.
  const ShadToasterScope({
    super.key,
    required super.child,
    required this.shadMessengerState,
  });

  /// The [ShadToasterState] instance managing toast display.
  final ShadToasterState shadMessengerState;

  @override
  bool updateShouldNotify(ShadToasterScope oldWidget) =>
      shadMessengerState != oldWidget.shadMessengerState;
}
