part of 'package:zuraffa_ui/src/components/item.dart';

enum _ShadItemSlot { media, content, actions }

/// Lays out the media, the content and the actions of a [ShadItem] like
/// `flex flex-wrap items-center` on the web.
///
/// The items are placed on a line in order, and an item moves to the next
/// line when it doesn't fit. The content counts with its min-content width
/// and then expands to fill its line, so long titles and descriptions wrap
/// before the actions move down. Each item is vertically centered in its
/// line, except the media which sits at the top of its line when
/// [alignMediaToTop] is true.
class _ShadItemRow
    extends SlottedMultiChildRenderObjectWidget<_ShadItemSlot, RenderBox> {
  const _ShadItemRow({
    required this.gap,
    required this.textDirection,
    required this.alignMediaToTop,
    this.media,
    this.content,
    this.actions,
  });

  final double gap;
  final TextDirection textDirection;
  final bool alignMediaToTop;
  final Widget? media;
  final Widget? content;
  final Widget? actions;

  @override
  Iterable<_ShadItemSlot> get slots => _ShadItemSlot.values;

  @override
  Widget? childForSlot(_ShadItemSlot slot) => switch (slot) {
    _ShadItemSlot.media => media,
    _ShadItemSlot.content => content,
    _ShadItemSlot.actions => actions,
  };

  @override
  _RenderShadItemRow createRenderObject(BuildContext context) {
    return _RenderShadItemRow(
      gap: gap,
      textDirection: textDirection,
      alignMediaToTop: alignMediaToTop,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadItemRow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..textDirection = textDirection
      ..alignMediaToTop = alignMediaToTop;
  }
}

/// The result of [_RenderShadItemRow._computeLayout]: the size of the row and
/// the constraints and position of each child.
class _ShadItemRowLayout {
  _ShadItemRowLayout(this.size);

  final Size size;
  final constraints = <RenderBox, BoxConstraints>{};
  final offsets = <RenderBox, Offset>{};
}

class _RenderShadItemRow extends RenderBox
    with SlottedContainerRenderObjectMixin<_ShadItemSlot, RenderBox> {
  _RenderShadItemRow({
    required double gap,
    required TextDirection textDirection,
    required bool alignMediaToTop,
  }) : _gap = gap,
       _textDirection = textDirection,
       _alignMediaToTop = alignMediaToTop;

  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool get alignMediaToTop => _alignMediaToTop;
  bool _alignMediaToTop;
  set alignMediaToTop(bool value) {
    if (_alignMediaToTop == value) return;
    _alignMediaToTop = value;
    markNeedsLayout();
  }

  RenderBox? get _content => childForSlot(_ShadItemSlot.content);

  /// The children in the order they are placed on the lines.
  List<RenderBox> get _items => [
    for (final slot in _ShadItemSlot.values) ?childForSlot(slot),
  ];

  // The min-content width of the content, the widest min-content width of
  // its title, description and child.
  //
  // [height] is the constraint the content is measured against, so a child
  // whose min intrinsic width depends on its height is measured like it will
  // be laid out; it defaults to unbounded when the caller has no height.
  //
  // Widgets without intrinsic dimensions, like a LayoutBuilder, return 0 in
  // release mode but throw in debug mode, and there is no API to ask whether
  // a render object supports them. Each child is measured on its own and a
  // throw counts as 0, so debug lays out like release. In debug mode only,
  // this leaves the framework's intrinsic timeline events unbalanced.
  double _minContentWidth(RenderBox content, [double? height]) {
    var width = 0.0;
    content.visitChildren((child) {
      try {
        width = math.max(
          width,
          (child as RenderBox).getMinIntrinsicWidth(
            height ?? double.infinity,
          ),
        );
        // FlutterError is an Error; the ignore below is intentional.
        // ignore: avoid_catching_errors
      } on FlutterError {
        // A FlutterError from the callback counts as 0, like in release mode.
      }
    });
    return width;
  }

  /// Splits the items, given their widths, into lines of at most [maxWidth].
  List<List<int>> _lines(List<double> widths, double maxWidth) {
    final lines = <List<int>>[];
    var lineWidth = 0.0;
    for (var i = 0; i < widths.length; i++) {
      if (lines.isEmpty || lineWidth + gap + widths[i] > maxWidth) {
        lines.add([i]);
        lineWidth = widths[i];
      } else {
        lines.last.add(i);
        lineWidth += gap + widths[i];
      }
    }
    return lines;
  }

  // The single source of truth for the layout: performLayout lays the
  // children out with it, while the dry layout, the dry baseline and the
  // intrinsic heights only measure them, so they always agree.
  _ShadItemRowLayout _computeLayout(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) sizeOf,
  ) {
    final items = _items;
    final content = _content;
    final maxWidth = constraints.maxWidth;
    final loose = constraints.loosen();

    final sizes = <RenderBox, Size>{};
    final childConstraints = <RenderBox, BoxConstraints>{};
    final widths = <double>[];
    for (final item in items) {
      if (item == content) {
        widths.add(_minContentWidth(item, constraints.maxHeight));
      } else {
        childConstraints[item] = loose;
        sizes[item] = sizeOf(item, loose);
        widths.add(sizes[item]!.width);
      }
    }

    final lines = _lines(widths, maxWidth);
    final offsets = <RenderBox, Offset>{};
    var top = 0.0;
    for (final line in lines) {
      final lineItems = [for (final i in line) items[i]];
      if (content != null && lineItems.contains(content)) {
        var width = maxWidth - (line.length - 1) * gap;
        for (final item in lineItems) {
          if (item != content) width -= sizes[item]!.width;
        }
        // Without a bounded width (only when measuring intrinsic sizes) the
        // content takes its natural width.
        final contentConstraints = maxWidth.isFinite
            ? BoxConstraints.tightFor(width: math.max(0, width)).enforce(loose)
            : loose;
        childConstraints[content] = contentConstraints;
        sizes[content] = sizeOf(content, contentConstraints);
      }

      final height = lineItems
          .map((item) => sizes[item]!.height)
          .reduce(math.max);
      var x = 0.0;
      for (final item in lineItems) {
        final size = sizes[item]!;
        final y = alignMediaToTop && item == childForSlot(_ShadItemSlot.media)
            ? 0.0
            : (height - size.height) / 2;
        final dx = textDirection == TextDirection.rtl && maxWidth.isFinite
            ? maxWidth - x - size.width
            : x;
        offsets[item] = Offset(dx, top + y);
        x += size.width + gap;
      }
      top += height + gap;
    }

    final width = maxWidth.isFinite
        ? maxWidth
        : items.fold<double>(0, (width, item) => width + sizes[item]!.width) +
              (items.length - 1) * gap;
    final layout = _ShadItemRowLayout(
      constraints.constrain(Size(width, math.max(0, top - gap))),
    );
    layout.constraints.addAll(childConstraints);
    layout.offsets.addAll(offsets);
    return layout;
  }

  static Size _dryLayout(RenderBox child, BoxConstraints constraints) =>
      child.getDryLayout(constraints);

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth,
      'ShadItem needs a bounded width, wrap it in an Expanded or a SizedBox.',
    );
    final layout = _computeLayout(constraints, (child, constraints) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    });
    for (final MapEntry(key: child, value: offset) in layout.offsets.entries) {
      (child.parentData! as BoxParentData).offset = offset;
    }
    size = layout.size;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _computeLayout(constraints, _dryLayout).size;

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final layout = _computeLayout(constraints, _dryLayout);
    double? result;
    for (final MapEntry(key: child, value: offset) in layout.offsets.entries) {
      final distance = child.getDryBaseline(
        layout.constraints[child]!,
        baseline,
      );
      if (distance == null) continue;
      result = math.min(result ?? double.infinity, offset.dy + distance);
    }
    return result;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    double? result;
    for (final child in _items) {
      final distance = child.getDistanceToActualBaseline(baseline);
      if (distance == null) continue;
      final offset = (child.parentData! as BoxParentData).offset;
      result = math.min(result ?? double.infinity, offset.dy + distance);
    }
    return result;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _items.fold(
    0,
    (width, child) => math.max(
      width,
      // The content is measured like in layout.
      child == _content
          ? _minContentWidth(child, height)
          : child.getMinIntrinsicWidth(height),
    ),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final items = _items;
    return items.fold<double>(
          0,
          (width, child) => width + child.getMaxIntrinsicWidth(height),
        ) +
        math.max(0, items.length - 1) * gap;
  }

  // Like RenderWrap, the height depends on how the items wrap, so it is the
  // height of the dry layout for the given width.
  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _items) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _items.reversed) {
      final childOffset = (child.parentData! as BoxParentData).offset;
      final isHit = result.addWithPaintOffset(
        offset: childOffset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (isHit) return true;
    }
    return false;
  }
}
