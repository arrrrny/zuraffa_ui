part of '../tabs.dart';

/// {@template ShadTabs}
/// A widget that displays a horizontal series of tabs with associated content.
///
/// Supports scrollable and non-scrollable layouts, custom styling, and state
/// management.
/// {@endtemplate}
class ShadTabs<T> extends StatefulWidget implements PreferredSizeWidget {
  /// {@macro ShadTabs}
  const ShadTabs({
    super.key,
    this.value,
    required this.tabs,
    this.controller,
    this.tabBarAlignment,
    this.tabsGap,
    this.gap,
    this.scrollable,
    this.dragStartBehavior,
    this.physics,
    this.padding,
    this.decoration,
    this.tabBarConstraints,
    this.contentConstraints,
    this.restorationId,
    this.onChanged,
    this.maintainState,
  }) : assert(
         (value != null) ^ (controller != null),
         'Either value or controller must be provided',
       );

  /// {@template ShadTabs.value}
  /// The currently selected tab.
  /// {@endtemplate}
  final T? value;

  /// {@template ShadTabs.tabs}
  /// The tabs to display.
  /// {@endtemplate}
  final List<ShadTab<T>> tabs;

  /// {@template ShadTabs.controller}
  /// The controller of the tabs.
  /// {@endtemplate}
  final ShadTabsController<T>? controller;

  /// {@template ShadTabs.tabsGap}
  /// The horizontal gap between the tabs in the tabBar.
  /// {@endtemplate}
  final double? tabsGap;

  /// {@template ShadTabs.tabBarAlignment}
  /// The alignment of the tabBar.
  /// {@endtemplate}
  final AlignmentGeometry? tabBarAlignment;

  /// {@template ShadTabs.gap}
  /// The gap between the tabBar and the content.
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadTabs.scrollable}
  /// Whether the tabs should be scrollable, defaults to false.
  /// {@endtemplate}
  final bool? scrollable;

  /// {@template ShadTabs.dragStartBehavior}
  /// The drag start behavior of the tabs, defaults to [DragStartBehavior.start]
  /// {@endtemplate}
  final DragStartBehavior? dragStartBehavior;

  /// {@template ShadTabs.physics}
  /// The physics of the tabs, defaults to null.
  /// {@endtemplate}
  final ScrollPhysics? physics;

  /// {@template ShadTabs.padding}
  /// The padding of the tabs, defaults to `EdgeInsets.zero`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadTabs.decoration}
  /// The decoration of the tabs.
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadTabs.tabBarConstraints}
  /// The constraints of the tab bar, defaults to `null`.
  /// {@endtemplate}
  final BoxConstraints? tabBarConstraints;

  /// {@template ShadTabs.contentConstraints}
  /// The constraints of the content, defaults to `null`.
  /// {@endtemplate}
  final BoxConstraints? contentConstraints;

  /// {@template ShadTabs.restorationId}
  /// The restoration id, defaults to `null`.
  /// {@endtemplate}
  final String? restorationId;

  /// {@template ShadTabs.onChanged}
  /// The callback that is called when the value of the tabs changes.
  /// {@endtemplate}
  final ValueChanged<T>? onChanged;

  /// {@template ShadTabs.maintainState}
  /// Whether to maintain the state of the tabs when switching between them.
  /// Defaults to true.
  /// {@endtemplate}
  final bool? maintainState;

  @override
  State<ShadTabs<T>> createState() => ShadTabsState<T>();

  @override
  Size get preferredSize {
    var maxHeight = 0.0;
    for (final tab in tabs) {
      final itemHeight = tab.preferredSize.height;
      maxHeight = math.max(itemHeight, maxHeight);
    }
    return Size.fromHeight(maxHeight);
  }
}

class ShadTabsState<T> extends State<ShadTabs<T>> with RestorationMixin {
  late List<GlobalKey> _tabKeys;

  late List<T> orderedValues;

  RestorableShadTabsController<T>? _controller;

  ShadTabsController<T> get controller =>
      widget.controller ?? _controller!.value;

  late final scrollController = ScrollController();

  bool get scrollable => widget.scrollable ?? false;

  @override
  void initState() {
    super.initState();
    _tabKeys = widget.tabs.map((_) => GlobalKey()).toList();
    if (widget.controller == null) {
      _createLocalController(widget.value as T);
    }
    orderedValues = widget.tabs.map((e) => e.value).toList();
  }

  @override
  void didUpdateWidget(covariant ShadTabs<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller == null && oldWidget.controller != null) {
      _createLocalController(oldWidget.controller!.selected);
    } else if (widget.controller != null && oldWidget.controller == null) {
      unregisterFromRestoration(_controller!);
      _controller!.dispose();
      _controller = null;
    }

    if (widget.tabs.length > _tabKeys.length) {
      final delta = widget.tabs.length - _tabKeys.length;
      _tabKeys.addAll(List<GlobalKey>.generate(delta, (int n) => GlobalKey()));
    } else if (widget.tabs.length < _tabKeys.length) {
      _tabKeys.removeRange(widget.tabs.length, _tabKeys.length);
    }
    if (!listEquals(widget.tabs, oldWidget.tabs)) {
      orderedValues = widget.tabs.map((e) => e.value).toList();
    }

    // Update the controller if the value has changed.
    if (widget.value is T &&
        widget.controller == null &&
        controller.selected != widget.value) {
      controller.select(widget.value as T);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _registerController() {
    assert(_controller != null);
    registerForRestoration(_controller!, 'controller');
  }

  void _createLocalController(T value) {
    assert(_controller == null);
    _controller = RestorableShadTabsController<T>.fromValue(value);
    if (!restorePending) {
      _registerController();
    }
  }

  @override
  String? get restorationId => widget.restorationId;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (_controller != null) _registerController();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tabsTheme = theme.tabsTheme;

    final effectiveDragStartBehavior =
        widget.dragStartBehavior ??
        tabsTheme.dragStartBehavior ??
        DragStartBehavior.start;

    final effectivePadding =
        widget.padding ?? tabsTheme.padding ?? EdgeInsets.zero;

    final effectiveDecoration = ShadDecoration(
      color: theme.colorScheme.muted,
      border: ShadBorder.all(radius: theme.radius, width: 0),
    ).merge(tabsTheme.decoration).merge(widget.decoration);

    final effectiveGap = widget.gap ?? tabsTheme.gap ?? 8;

    final effectiveTabBarConstraints =
        widget.tabBarConstraints ?? tabsTheme.tabBarConstraints;

    final effectiveContentConstraints =
        widget.contentConstraints ?? tabsTheme.contentConstraints;

    final effectiveMaintainState = widget.maintainState ?? true;

    return ShadProvider(
      data: this as ShadTabsState<Object?>,
      notifyUpdate: (_) => true,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          // Build the tab bar inside the controller listener so selection
          // changes rebuild the tabs (selected state + decoration) live.
          Widget tabBar = Row(
            spacing: widget.tabsGap ?? tabsTheme.tabsGap ?? 0,
            children: scrollable
                ? widget.tabs
                : [
                    for (final tab in widget.tabs)
                      Expanded(flex: tab.flex, child: tab),
                  ],
          );

          if (effectiveTabBarConstraints != null) {
            tabBar = ConstrainedBox(
              constraints: effectiveTabBarConstraints,
              child: tabBar,
            );
          }

          if (scrollable) {
            tabBar = ScrollConfiguration(
              // The scrolling tabs should not show an overscroll indicator.
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(overscroll: false),
              child: SingleChildScrollView(
                dragStartBehavior: effectiveDragStartBehavior,
                scrollDirection: Axis.horizontal,
                controller: scrollController,
                padding: effectivePadding,
                physics: widget.physics,
                child: tabBar,
              ),
            );
          } else {
            tabBar = Padding(padding: effectivePadding, child: tabBar);
          }

          // Decorate before aligning, otherwise the decoration fills the whole
          // Align instead of respecting tabBarConstraints (#695).
          tabBar = ShadDecorator(
            decoration: effectiveDecoration,
            child: tabBar,
          );

          final effectiveTabBarAlignment =
              widget.tabBarAlignment ?? tabsTheme.tabBarAlignment;
          if (effectiveTabBarAlignment != null) {
            tabBar = Align(alignment: effectiveTabBarAlignment, child: tabBar);
          }

          return Column(
            children: [
              tabBar,
              SizedBox(height: effectiveGap),
              ...List<Widget>.generate(widget.tabs.length, (int index) {
                final tab = widget.tabs[index];
                final selected = tab.value == controller.selected;
                final effectiveTabMaintainState =
                    tab.maintainState ?? effectiveMaintainState;
                if (!selected && !effectiveTabMaintainState) {
                  return const SizedBox.shrink();
                }
                Widget content = Offstage(
                  offstage: !selected,
                  child: FocusTraversalGroup(
                    descendantsAreFocusable: selected,
                    policy: WidgetOrderTraversalPolicy(),
                    child: KeyedSubtree(
                      key: _tabKeys[index],
                      child: tab.content ?? const SizedBox.shrink(),
                    ),
                  ),
                );

                if (effectiveContentConstraints != null) {
                  content = ConstrainedBox(
                    constraints: effectiveContentConstraints,
                    child: content,
                  );
                }

                final effectiveExpandContent =
                    tab.expandContent ?? theme.tabsTheme.expandContent ?? false;
                if (effectiveExpandContent && selected) {
                  content = Expanded(child: content);
                }

                return content;
              }),
            ],
          );
        },
      ),
    );
  }
}

/// {@template ShadTab}
/// Represents a single tab item within a [ShadTabs] widget.
///
/// Includes properties for styling, content, and interaction handling.
/// {@endtemplate}
