part of '../sheet.dart';

/// {@template ShadSheetGestureDetector}
/// A [GestureDetector] specifically for [ShadSheet] to handle drag gestures for
/// dismissal.
/// {@endtemplate}
class ShadSheetGestureDetector extends StatelessWidget {
  /// {@macro ShadSheetGestureDetector}
  const ShadSheetGestureDetector({
    super.key,
    required this.child,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.side,
  });

  /// {@template ShadSheetGestureDetector.child}
  /// The child widget to wrap with gesture detection.
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadSheetGestureDetector.onDragStart}
  /// Callback for drag start events.
  /// {@endtemplate}
  final GestureDragStartCallback onDragStart;

  /// {@template ShadSheetGestureDetector.onDragUpdate}
  /// Callback for drag update events.
  /// {@endtemplate}
  final GestureDragUpdateCallback onDragUpdate;

  /// {@template ShadSheetGestureDetector.onDragEnd}
  /// Callback for drag end events.
  /// {@endtemplate}
  final GestureDragEndCallback onDragEnd;

  /// {@template ShadSheetGestureDetector.side}
  /// The side from which the sheet is sliding.
  /// {@endtemplate}
  final ShadSheetSide side;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory<GestureRecognizer>>{
        if (side.isVertical)
          VerticalDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                VerticalDragGestureRecognizer
              >(
                () => VerticalDragGestureRecognizer(debugOwner: this),
                (VerticalDragGestureRecognizer instance) {
                  instance
                    ..onStart = onDragStart
                    ..onUpdate = onDragUpdate
                    ..onEnd = onDragEnd
                    ..onlyAcceptDragOnThreshold = true;
                },
              ),
        if (side == ShadSheetSide.left || side == ShadSheetSide.right)
          HorizontalDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                HorizontalDragGestureRecognizer
              >(
                () => HorizontalDragGestureRecognizer(debugOwner: this),
                (HorizontalDragGestureRecognizer instance) {
                  instance
                    ..onStart = onDragStart
                    ..onUpdate = onDragUpdate
                    ..onEnd = onDragEnd
                    ..onlyAcceptDragOnThreshold = true;
                },
              ),
      },
      child: child,
    );
  }
}

/// The gesture target that resizes an expandable [ShadSheet] when dragged.
///
/// [ShadSheet] composes this widget internally when `expandable: true`, wiring
/// the drag callbacks to its resize logic. It can also be used directly to
/// build a custom resizable composition.
///
/// The detector uses [HitTestBehavior.opaque] so the entire padded touch
/// area absorbs drags, not only the visible child.
class ShadSheetResizeHandle extends StatelessWidget {
  /// Creates a resize handle for an expandable [ShadSheet].
  const ShadSheetResizeHandle({
    super.key,
    required this.side,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.child,
  });

  /// The side of the screen the parent sheet is anchored to. Determines
  /// whether the handle listens for vertical or horizontal drags.
  final ShadSheetSide side;

  /// Fired at the start of a drag on the handle.
  final GestureDragStartCallback onDragStart;

  /// Fired for each drag update.
  final GestureDragUpdateCallback onDragUpdate;

  /// Fired when the drag ends (and before any snap animation).
  final GestureDragEndCallback onDragEnd;

  /// The visible content of the handle (typically a pill or custom widget).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isVertical = side.isVertical;
    return GestureDetector(
      // Opaque so the full padded touch target absorbs drags, not only
      // the visible pill.
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: isVertical ? onDragStart : null,
      onVerticalDragUpdate: isVertical ? onDragUpdate : null,
      onVerticalDragEnd: isVertical ? onDragEnd : null,
      onHorizontalDragStart: isVertical ? null : onDragStart,
      onHorizontalDragUpdate: isVertical ? null : onDragUpdate,
      onHorizontalDragEnd: isVertical ? null : onDragEnd,
      child: child,
    );
  }
}

/// Callback for when the size of a widget changes.
typedef SizeChangeCallback<Size> = void Function(Size size);

/// A [SingleChildRenderObjectWidget] that listens for size changes in its child
/// and applies layout transformations for [ShadSheet] animations.
class ShadSheetLayoutWithSizeListener extends SingleChildRenderObjectWidget {
  const ShadSheetLayoutWithSizeListener({
    super.key,
    required this.onChildSizeChanged,
    required this.animationValue,
    required this.isScrollControlled,
    required this.scrollControlDisabledMaxRatio,
    required this.side,
    super.child,
  });

  /// {@template ShadSheetLayoutWithSizeListener.onChildSizeChanged}
  /// Callback when the child widget's size changes.
  /// {@endtemplate}
  final SizeChangeCallback<Size> onChildSizeChanged;

  /// {@template ShadSheetLayoutWithSizeListener.animationValue}
  /// The current animation value (0.0 to 1.0) for the sheet's animation.
  /// {@endtemplate}
  final double animationValue;

  /// {@template ShadSheetLayoutWithSizeListener.isScrollControlled}
  /// Whether the sheet is scroll controlled.
  /// {@endtemplate}
  final bool isScrollControlled;

  /// {@template ShadSheetLayoutWithSizeListener.scrollControlDisabledMaxRatio}
  /// Maximum height ratio when not scroll controlled.
  /// {@endtemplate}
  final double scrollControlDisabledMaxRatio;

  /// {@template ShadSheetLayoutWithSizeListener.side}
  /// The side from which the sheet slides in.
  /// {@endtemplate}
  final ShadSheetSide side;

  @override
  RenderSheetLayoutWithSizeListener createRenderObject(
    BuildContext context,
  ) {
    return RenderSheetLayoutWithSizeListener(
      onChildSizeChanged: onChildSizeChanged,
      animationValue: animationValue,
      isScrollControlled: isScrollControlled,
      scrollControlDisabledMaxRatio: scrollControlDisabledMaxRatio,
      side: side,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSheetLayoutWithSizeListener renderObject,
  ) {
    renderObject.onChildSizeChanged = onChildSizeChanged;
    renderObject.animationValue = animationValue;
    renderObject.isScrollControlled = isScrollControlled;
    renderObject.scrollControlDisabledMaxRatio = scrollControlDisabledMaxRatio;
  }
}

/// {@template RenderSheetLayoutWithSizeListener}
/// The render object for [ShadSheetLayoutWithSizeListener], responsible for
/// layout and size change notifications.
/// {@endtemplate}
class RenderSheetLayoutWithSizeListener extends RenderShiftedBox {
  /// {@macro RenderSheetLayoutWithSizeListener}
  RenderSheetLayoutWithSizeListener({
    RenderBox? child,
    required this.side,
    required SizeChangeCallback<Size> onChildSizeChanged,
    required double animationValue,
    required bool isScrollControlled,
    required double scrollControlDisabledMaxRatio,
  }) : _onChildSizeChanged = onChildSizeChanged,
       _animationValue = animationValue,
       _isScrollControlled = isScrollControlled,
       _scrollControlDisabledMaxRatio = scrollControlDisabledMaxRatio,
       super(child);

  /// {@template RenderSheetLayoutWithSizeListener.side}
  /// The side from which the sheet slides in.
  /// {@endtemplate}
  final ShadSheetSide side;

  /// The last size of the child widget to track size changes.
  Size _lastSize = Size.zero;

  /// Callback when the child widget's size changes.
  SizeChangeCallback<Size> get onChildSizeChanged => _onChildSizeChanged;
  SizeChangeCallback<Size> _onChildSizeChanged;
  set onChildSizeChanged(SizeChangeCallback<Size> newCallback) {
    if (_onChildSizeChanged == newCallback) {
      return;
    }

    _onChildSizeChanged = newCallback;
    markNeedsLayout();
  }

  /// The current animation value (0.0 to 1.0) for the sheet's animation.
  double get animationValue => _animationValue;
  double _animationValue;
  set animationValue(double newValue) {
    if (_animationValue == newValue) {
      return;
    }

    _animationValue = newValue;
    markNeedsLayout();
  }

  /// Whether the sheet is scroll controlled.
  bool get isScrollControlled => _isScrollControlled;
  bool _isScrollControlled;
  set isScrollControlled(bool newValue) {
    if (_isScrollControlled == newValue) {
      return;
    }

    _isScrollControlled = newValue;
    markNeedsLayout();
  }

  /// Maximum height ratio when not scroll controlled.
  double get scrollControlDisabledMaxRatio => _scrollControlDisabledMaxRatio;
  double _scrollControlDisabledMaxRatio;
  set scrollControlDisabledMaxRatio(double newValue) {
    if (_scrollControlDisabledMaxRatio == newValue) {
      return;
    }

    _scrollControlDisabledMaxRatio = newValue;
    markNeedsLayout();
  }

  Size _getSize(BoxConstraints constraints) {
    return constraints.constrain(constraints.biggest);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final width = _getSize(BoxConstraints.tightForFinite(height: height)).width;
    if (width.isFinite) {
      return width;
    }
    return 0;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final width = _getSize(BoxConstraints.tightForFinite(height: height)).width;
    if (width.isFinite) {
      return width;
    }
    return 0;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final height = _getSize(BoxConstraints.tightForFinite(width: width)).height;
    if (height.isFinite) {
      return height;
    }
    return 0;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final height = _getSize(BoxConstraints.tightForFinite(width: width)).height;
    if (height.isFinite) {
      return height;
    }
    return 0;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return _getSize(constraints);
  }

  BoxConstraints _getConstraintsForChild(BoxConstraints constraints) {
    return switch (side) {
      ShadSheetSide.top || ShadSheetSide.bottom => BoxConstraints(
        minWidth: constraints.maxWidth,
        maxWidth: constraints.maxWidth,
        maxHeight: isScrollControlled
            ? constraints.maxHeight
            : constraints.maxHeight * scrollControlDisabledMaxRatio,
      ),
      ShadSheetSide.left || ShadSheetSide.right => BoxConstraints(
        minHeight: constraints.maxHeight,
        maxHeight: constraints.maxHeight,
        maxWidth: isScrollControlled
            ? constraints.maxWidth
            : constraints.maxWidth * scrollControlDisabledMaxRatio,
      ),
    };
  }

  Offset _getPositionForChild(Size size, Size childSize) {
    return switch (side) {
      ShadSheetSide.bottom => Offset(
        0,
        size.height - childSize.height * animationValue,
      ),
      ShadSheetSide.top => Offset(0, childSize.height * (animationValue - 1)),
      ShadSheetSide.left => Offset(childSize.width * (animationValue - 1), 0),
      ShadSheetSide.right => Offset(
        size.width - childSize.width * animationValue,
        0,
      ),
    };
  }

  @override
  void performLayout() {
    size = _getSize(constraints);
    if (child != null) {
      final childConstraints = _getConstraintsForChild(constraints);
      assert(childConstraints.debugAssertIsValid(isAppliedConstraint: true));
      child!.layout(
        childConstraints,
        parentUsesSize: !childConstraints.isTight,
      );
      final childParentData = child!.parentData! as BoxParentData;
      childParentData.offset = _getPositionForChild(
        size,
        childConstraints.isTight ? childConstraints.smallest : child!.size,
      );
      final childSize = childConstraints.isTight
          ? childConstraints.smallest
          : child!.size;

      if (_lastSize != childSize) {
        _lastSize = childSize;
        _onChildSizeChanged.call(_lastSize);
      }
    }
  }
}
