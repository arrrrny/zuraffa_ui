part of '../select.dart';

class ShadSelectState<T> extends State<ShadSelect<T>> {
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

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = ShadSelectController<T>(
        initialValue: {
          if (widget.initialValue is T) widget.initialValue as T,
          ...widget.initialValues,
        },
      );
    }

    if (widget.scrollController == null) {
      _scrollController = ScrollController();
    }
    if (widget.focusNode == null) internalFocusNode = FocusNode();

    _attachScrollControllerListener();
    if (isSearchVariant()) _attachPopoverControllerListener();
  }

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

  @override
  void didUpdateWidget(covariant ShadSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        // The internal controller is no longer in use: it is ours to dispose.
        _controller?.dispose();
        _controller = null;
      }
      if (widget.controller == null) {
        _controller = ShadSelectController<T>(
          initialValue: {
            if (widget.initialValue is T) widget.initialValue as T,
            ...widget.initialValues,
          },
        );
      }
    }

    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null) {
        internalFocusNode?.dispose();
        internalFocusNode = null;
      }
      if (widget.focusNode == null) internalFocusNode = FocusNode();
    }

    if (widget.scrollController != oldWidget.scrollController) {
      _detachScrollControllerListener(
        oldWidget.scrollController ?? _scrollController,
      );
      if (oldWidget.scrollController == null) {
        _scrollController?.dispose();
        _scrollController = null;
      }
      if (widget.scrollController == null) {
        _scrollController = ScrollController();
      }
      _attachScrollControllerListener();
    }

    if (widget.popoverController != oldWidget.popoverController) {
      _detachPopoverControllerListener(
        oldWidget.popoverController ?? _popoverController,
      );
      if (oldWidget.popoverController == null) {
        _popoverController?.dispose();
        _popoverController = null;
      }
      if (widget.popoverController == null) {
        _popoverController = ShadPopoverController();
      }
      if (isSearchVariant()) _attachPopoverControllerListener();
    }

    // initialValue / initialValues only drive the controller this widget
    // created. An external controller wins when both are given.
    if (widget.controller != null) return;
    if (widget.initialValue != oldWidget.initialValue) {
      if (widget.initialValue is T) {
        controller.value
          ..clear()
          ..add(widget.initialValue as T);
      }
    }
    if (widget.initialValues != oldWidget.initialValues) {
      controller.value
        ..clear()
        ..addAll(widget.initialValues);
    }
  }

  @override
  void dispose() {
    _detachPopoverControllerListener(
      widget.popoverController ?? _popoverController,
    );
    _detachScrollControllerListener(
      widget.scrollController ?? _scrollController,
    );

    _internalSearchFocusNode?.dispose();
    _popoverController?.dispose();
    _controller?.dispose();
    internalFocusNode?.dispose();
    _scrollController?.dispose();
    showScrollToBottom.dispose();
    showScrollToTop.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);

    final effectiveDecoration = theme.decoration
        .merge(theme.selectTheme.decoration)
        .merge(widget.decoration);

    final decorationHorizontalPadding =
        (effectiveDecoration.border?.padding?.horizontal ?? 0.0) +
        (effectiveDecoration.secondaryBorder?.padding?.horizontal ?? 0.0);

    final effectivePadding =
        widget.padding ??
        theme.selectTheme.padding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    final effectiveShowScrollToTopChevron =
        widget.showScrollToTopChevron ??
        theme.selectTheme.showScrollToTopChevron ??
        true;

    final effectiveShowScrollToBottomChevron =
        widget.showScrollToBottomChevron ??
        theme.selectTheme.showScrollToBottomChevron ??
        true;

    final effectivePopoverReverseDuration =
        widget.popoverReverseDuration ??
        theme.selectTheme.popoverReverseDuration ??
        Duration.zero;

    final effectiveAnchor =
        widget.anchor ??
        theme.selectTheme.anchor ??
        const ShadAnchorAuto(
          offset: Offset(0, 4),
          fallback: ShadAnchorAuto(
            offset: Offset(0, -4),
            followerAnchor: Alignment.topCenter,
            targetAnchor: Alignment.topCenter,
          ),
        );

    final effectiveEffects = widget.effects ?? theme.selectTheme.effects;

    final effectiveShadows = widget.shadows ?? theme.selectTheme.shadows;

    final effectiveFilter = widget.filter ?? theme.selectTheme.filter;

    final isMultiSelect = widget.selectedOptionsBuilder != null;

    // make effectiveText listen to controller changes
    final effectiveText = ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final Widget result;
        final TextStyle resultDefaultTextStyle;

        if (controller.value.isNotEmpty) {
          resultDefaultTextStyle =
              theme.optionTheme.selectedTextStyle ??
              theme.textTheme.muted.fallback(
                color: theme.colorScheme.foreground,
              );
          switch (isMultiSelect) {
            case true:
              result = widget.selectedOptionsBuilder!(
                context,
                controller.value.toList(),
              );
            case false:
              result = widget.selectedOptionBuilder!(
                context,
                controller.value.first,
              );
          }
        } else {
          assert(
            widget.placeholder != null,
            'placeholder must not be null when value is null',
          );
          resultDefaultTextStyle =
              widget.placeholderStyle ??
              theme.selectTheme.placeholderStyle ??
              theme.textTheme.muted.fallback(
                color: theme.colorScheme.foreground,
              );
          result = widget.placeholder!;
        }
        return DefaultTextStyle(style: resultDefaultTextStyle, child: result);
      },
    );

    final effectiveTrailing =
        widget.trailing ??
        Icon(
          LucideIcons.chevronDown,
          size: 16,
          color: theme.colorScheme.popoverForeground.withValues(alpha: .5),
        );

    final effectiveMinWidth =
        widget.minWidth ?? theme.selectTheme.minWidth ?? kDefaultSelectMinWidth;
    final effectiveMaxWidth =
        widget.maxWidth ?? theme.selectTheme.maxWidth ?? double.infinity;
    final effectiveMaxHeight =
        widget.maxHeight ??
        theme.selectTheme.maxHeight ??
        kDefaultSelectMaxHeight;
    final effectiveOptionsPadding =
        widget.optionsPadding ??
        theme.selectTheme.optionsPadding ??
        const EdgeInsets.all(4);

    final search = switch (widget.variant) {
      ShadSelectVariant.primary || ShadSelectVariant.multiple => null,
      ShadSelectVariant.search ||
      ShadSelectVariant.multipleWithSearch => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.search ??
              ShadInput(
                focusNode: searchFocusNode,
                leading: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Icon(
                    LucideIcons.search,
                    size: 16,
                    color: theme.colorScheme.popoverForeground,
                  ),
                ),
                padding:
                    widget.searchPadding ??
                    theme.selectTheme.searchPadding ??
                    const EdgeInsets.all(12),
                placeholder: widget.searchPlaceholder,
                decoration: ShadDecoration.none,
                onChanged: widget.onSearchChanged,
                onSubmitted: widget.onSearchSubmitted,
              ),
          widget.searchDivider ??
              const ShadSeparator.horizontal(margin: EdgeInsets.zero),
        ],
      ),
    };

    return ListenableBuilder(
      listenable: searchFocusNode,
      builder: (context, child) {
        return CallbackShortcuts(
          bindings: searchFocusNode.hasFocus
              ? const {}
              : {
                  const SingleActivator(LogicalKeyboardKey.enter):
                      desktopTogglePopover,
                  const SingleActivator(LogicalKeyboardKey.space):
                      desktopTogglePopover,
                  const SingleActivator(LogicalKeyboardKey.escape):
                      popoverController.hide,
                },
          child: child!,
        );
      },
      child: FocusTraversalGroup(
        policy: WidgetOrderTraversalPolicy(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final calculatedMinWidth =
                max(effectiveMinWidth, constraints.minWidth) -
                decorationHorizontalPadding;

            final effectiveConstraints = BoxConstraints(
              minWidth: calculatedMinWidth,
              maxWidth: effectiveMaxWidth,
            );

            late final Widget effectiveChild;

            if (widget.options != null) {
              effectiveChild = SingleChildScrollView(
                padding: effectiveOptionsPadding,
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: widget.options!.toList(),
                ),
              );
            } else {
              effectiveChild = ListView.builder(
                padding: effectiveOptionsPadding,
                controller: scrollController,
                itemCount: widget.itemCount,
                shrinkWrap: widget.shrinkWrap ?? false,
                itemBuilder: (context, index) {
                  return widget.optionsBuilder?.call(context, index);
                },
              );
            }

            final Widget select = ShadDisabled(
              disabled: !widget.enabled,
              child: ShadFocusable(
                canRequestFocus: widget.enabled,
                focusNode: focusNode,
                builder: (context, focused, child) {
                  return ShadDecorator(
                    focused: focused,
                    decoration: effectiveDecoration,
                    child: child,
                  );
                },
                child: ShadGestureDetector(
                  cursor: SystemMouseCursors.click,
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    if (widget.onPressed != null) {
                      widget.onPressed!();
                      return;
                    }
                    FocusScope.of(context).unfocus();
                    if (details.kind == PointerDeviceKind.touch) {
                      popoverController.toggle();
                    } else {
                      desktopTogglePopover();
                    }
                  },
                  child: ConstrainedBox(
                    constraints: effectiveConstraints,
                    child: Padding(
                      padding: effectivePadding,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: effectiveText),
                          effectiveTrailing,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );

            final scrollToTopChild = effectiveShowScrollToTopChevron
                ? ValueListenableBuilder(
                    valueListenable: showScrollToTop,
                    builder: (context, show, child) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: show
                            ? MouseRegion(
                                onEnter: (_) {
                                  shouldAnimateToTop = true;
                                  unawaited(animateToTop());
                                },
                                onExit: (_) => shouldAnimateToTop = false,
                                child: Container(
                                  width: calculatedMinWidth,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Icon(
                                    LucideIcons.chevronUp,
                                    size: 16,
                                    color: theme.colorScheme.popoverForeground,
                                  ),
                                ),
                              )
                            : const SizedBox(),
                      );
                    },
                  )
                : null;

            final scrollToBottomChild = effectiveShowScrollToBottomChevron
                ? ValueListenableBuilder(
                    valueListenable: showScrollToBottom,
                    builder: (context, show, child) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: show
                            ? MouseRegion(
                                onEnter: (_) {
                                  shouldAnimateToBottom = true;
                                  unawaited(animateToBottom());
                                },
                                onExit: (_) => shouldAnimateToBottom = false,
                                child: Container(
                                  width: calculatedMinWidth,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Icon(
                                    LucideIcons.chevronDown,
                                    size: 16,
                                    color: theme.colorScheme.popoverForeground,
                                  ),
                                ),
                              )
                            : const SizedBox(),
                      );
                    },
                  )
                : null;

            return ShadProvider(
              data: this as ShadSelectState<Object?>,
              notifyUpdate: (_) => true,
              child: ShadPopover(
                groupId: widget.groupId,
                padding: EdgeInsets.zero,
                controller: popoverController,
                anchor: effectiveAnchor,
                closeOnTapOutside: widget.closeOnTapOutside,
                effects: effectiveEffects,
                reverseDuration: effectivePopoverReverseDuration,
                shadows: effectiveShadows,
                filter: effectiveFilter,
                popover: (_) {
                  // set the initial value for showScrollToBottom and
                  // showScrollToTop, after the popover is rendered
                  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                    if (scrollController.hasClients) {
                      showScrollToBottom.value =
                          scrollController.offset <
                          scrollController.position.maxScrollExtent;
                      showScrollToTop.value = scrollController.offset > 0;
                    }
                  });

                  Widget effectiveColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (search != null) Flexible(child: search),
                      if (widget.header != null)
                        Flexible(child: widget.header!),
                      ?scrollToTopChild,
                      Flexible(child: effectiveChild),
                      ?scrollToBottomChild,
                      if (widget.footer != null)
                        Flexible(child: widget.footer!),
                    ],
                  );

                  if (widget.optionsBuilder == null) {
                    effectiveColumn = IntrinsicWidth(child: effectiveColumn);
                  }

                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: effectiveMaxHeight,
                      minWidth: calculatedMinWidth,
                      maxWidth: effectiveMaxWidth,
                    ),
                    child: effectiveColumn,
                  );
                },
                child: select,
              ),
            );
          },
        ),
      ),
    );
  }
}
