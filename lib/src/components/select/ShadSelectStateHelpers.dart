part of '../select.dart';

mixin _ShadSelectStateHelpers<T> on State<ShadSelect<T>> {
  FocusNode? internalFocusNode;

  FocusNode? _internalSearchFocusNode;

  ShadSelectController<T>? _controller;

  ShadSelectController<T> get controller => widget.controller ?? _controller!;

  VoidCallback? _popoverControllerListener;

  ShadPopoverController? _popoverController;

  ShadPopoverController get popoverController =>
      widget.popoverController ??
      (_popoverController ??= ShadPopoverController());

  VoidCallback? _scrollControllerListener;

  ScrollController? _scrollController;

  final showScrollToBottom = ValueNotifier(false);

  final showScrollToTop = ValueNotifier(false);

  bool shouldAnimateToTop = false;

  bool shouldAnimateToBottom = false;

  FocusNode get focusNode => widget.focusNode ?? internalFocusNode!;
  FocusNode get searchFocusNode =>
      widget.searchFocusNode ?? (_internalSearchFocusNode ??= FocusNode());

  ScrollController get scrollController =>
      widget.scrollController ?? _scrollController!;

  bool get ensureSelectedVisible =>
      widget.ensureSelectedVisible ??
      (widget.variant == ShadSelectVariant.primary ||
          widget.variant == ShadSelectVariant.search);

  void _attachScrollControllerListener() {
    if (_scrollControllerListener != null) return;

    // react to the scroll position
    void scrollControllerListener() {
      if (!context.mounted) return;

      if (!scrollController.hasClients) return;
      showScrollToBottom.value =
          scrollController.offset < scrollController.position.maxScrollExtent;
      showScrollToTop.value = scrollController.offset > 0;
    }

    _scrollControllerListener = scrollControllerListener;
    scrollController.addListener(scrollControllerListener);
  }

  void _detachScrollControllerListener(ScrollController? controller) {
    final scrollControllerListener = _scrollControllerListener;
    if (scrollControllerListener == null) return;
    controller?.removeListener(scrollControllerListener);
    _scrollControllerListener = null;
  }

  void _attachPopoverControllerListener() {
    if (_popoverControllerListener != null) return;

    void popoverListener() {
      if (!context.mounted) return;
      if (popoverController.isOpen) return;

      if (searchFocusNode.hasFocus) {
        searchFocusNode.unfocus();
      }
      final effectiveClearSearchOnClose =
          widget.clearSearchOnClose ??
          ShadTheme.of(
            context,
            listen: false,
          ).selectTheme.clearSearchOnClose ??
          true;

      if (effectiveClearSearchOnClose) {
        widget.onSearchChanged?.call('');
      }
    }

    _popoverControllerListener = popoverListener;
    popoverController.addListener(popoverListener);
  }

  void _detachPopoverControllerListener(ShadPopoverController? controller) {
    final popoverControllerListener = _popoverControllerListener;
    if (popoverControllerListener == null) return;
    controller?.removeListener(popoverControllerListener);
    _popoverControllerListener = null;
  }

  bool isSearchVariant() {
    return widget.variant == ShadSelectVariant.search ||
        widget.variant == ShadSelectVariant.multipleWithSearch;
  }

  void desktopTogglePopover() {
    popoverController.toggle();
    if (popoverController.isOpen && isSearchVariant()) {
      searchFocusNode.requestFocus();
    }
  }

  Future<void> animateToTop() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    while (shouldAnimateToTop) {
      // The overlay (and its scroll view) can be torn down while this loop is
      // suspended on the delay or an animateTo step; reading offset/position
      // with no attached position then throws — 'Bad state: No element' in a
      // release build (#686), a '_positions.isNotEmpty' assert in debug. Bail
      // out like the scroll listener does.
      if (!scrollController.hasClients) return;
      shouldAnimateToTop = scrollController.offset > 0;
      await scrollController.animateTo(
        max(scrollController.offset - 30, 0),
        duration: const Duration(milliseconds: 20),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> animateToBottom() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    while (shouldAnimateToBottom) {
      // See animateToTop: the scroll view may have detached while suspended.
      if (!scrollController.hasClients) return;
      shouldAnimateToBottom =
          scrollController.offset < scrollController.position.maxScrollExtent;
      await scrollController.animateTo(
        min(
          scrollController.offset + 30,
          scrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 20),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void select(T value) {
    final isMultiSelection =
        widget.variant == ShadSelectVariant.multiple ||
        widget.variant == ShadSelectVariant.multipleWithSearch;

    final prevList = controller.value.toList(growable: false);
    if (widget.closeOnSelect) popoverController.hide();
    setState(() {
      final newSet = isMultiSelection ? Set<T>.from(controller.value) : <T>{};
      if (widget.allowDeselection && prevList.contains(value)) {
        newSet.remove(value);
      } else {
        newSet.add(value);
      }
      controller.value = newSet;
    });

    final newList = controller.value.toList(growable: false);
    final changed = !ListEquality<T>().equals(prevList, newList);

    if (widget.closeOnSelect) {
      focusNode.requestFocus();
    }

    if (changed) {
      if (isMultiSelection) {
        widget.onMultipleChanged?.call(controller.value.toSet());
      } else {
        widget.onChanged?.call(controller.value.firstOrNull);
      }
    }
  }
}
