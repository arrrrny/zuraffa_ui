part of '../menubar.dart';

class _ShadMenubarState extends State<ShadMenubar> {
  int? focusedIndex;
  ShadMenubarController? _controller;
  ShadMenubarController get controller => widget.controller ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = ShadMenubarController();
    }
  }

  @override
  void didUpdateWidget(covariant ShadMenubar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        // The internal controller is no longer in use: it is ours to dispose.
        _controller?.dispose();
        _controller = null;
      }
      if (widget.controller == null) {
        _controller = ShadMenubarController();
      }
      focusedIndex = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveRadius =
        widget.radius ?? theme.menubarTheme.radius ?? theme.radius;
    final effectivePadding =
        widget.padding ?? theme.menubarTheme.padding ?? const EdgeInsets.all(4);
    final effectiveBackgroundColor =
        widget.backgroundColor ?? theme.menubarTheme.backgroundColor;
    final effectiveBorder = ShadBorder.all(
      color: theme.colorScheme.border,
      width: 1,
    ).merge(theme.menubarTheme.border).merge(widget.border);

    return ShadProvider(
      data: this,
      notifyUpdate: (oldState) {
        return oldState.data != this;
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          border: effectiveBorder.toBorder(),
          borderRadius: effectiveRadius,
        ),
        child: Padding(
          padding: effectivePadding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: widget.items
                .mapIndexed(
                  (i, item) => ShadIndexProvider(index: i, child: item),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
