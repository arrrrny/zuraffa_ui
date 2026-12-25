part of '../context_menu.dart';

const kContextMenuGroupId = ValueKey('context-menu');

/// {@template ShadContextMenuRegion}
/// A widget that shows the context menu when the user right clicks the [child]
/// or long presses it (only on android and ios), unless a value to
/// [longPressEnabled] is provided.
///
/// On Android and iOS, tapping the [child] also shows the context menu by
/// default. This can be overridden using [tapEnabled].
/// {@endtemplate}

/// {@template ShadContextMenuRegion}
/// A widget that shows the context menu when the user right clicks the [child]
/// or long presses it (only on android and ios), unless a value to
/// [longPressEnabled] is provided.
///
/// On Android and iOS, tapping the [child] also shows the context menu by
/// default. This can be overridden using [tapEnabled].
/// {@endtemplate}
class ShadContextMenuRegion extends StatefulWidget {
  /// {@macro ShadContextMenuRegion}
  const ShadContextMenuRegion({
    super.key,
    required this.child,
    required this.items,
    this.visible,
    this.constraints,
    this.onHoverArea,
    this.padding,
    this.groupId,
    this.effects,
    this.shadows,
    this.decoration,
    this.filter,
    this.controller,
    this.supportedDevices,
    this.longPressEnabled,
    this.tapEnabled,
    this.hitTestBehavior = HitTestBehavior.opaque,
    this.popoverReverseDuration,
  });

  /// {@macro ShadPopover.reverseDuration}
  final Duration? popoverReverseDuration;

  /// {@template ShadContextMenuRegion.child}
  /// The child that triggers the visibility of the context menu.
  /// {@endtemplate}
  final Widget child;

  /// {@macro ShadContextMenu.items}
  final List<Widget> items;

  /// {@macro ShadContextMenu.visible}
  final bool? visible;

  /// {@macro ShadContextMenu.constraints}
  final BoxConstraints? constraints;

  /// {@macro ShadContextMenu.onHoverArea}
  final ValueChanged<bool>? onHoverArea;

  /// {@macro ShadContextMenu.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro ShadMouseArea.groupId}
  final Object? groupId;

  /// {@macro ShadPopover.effects}
  final List<Effect<Object?>>? effects;

  /// {@macro ShadPopover.shadows}
  final List<BoxShadow>? shadows;

  /// {@macro ShadPopover.decoration}
  final ShadDecoration? decoration;

  /// {@macro ShadPopover.filter}
  final ImageFilter? filter;

  /// {@macro ShadContextMenu.controller}
  final ShadContextMenuController? controller;

  /// {@template ShadContextMenuRegion.hitTestBehavior}
  /// How this gesture detector should behave during hit testing.
  ///
  /// This defaults to [HitTestBehavior.opaque].
  /// {@endtemplate}
  final HitTestBehavior hitTestBehavior;

  /// The kind of devices that are allowed to be recognized.
  ///
  /// If set to null, events from all device types will be recognized. Defaults
  /// to null.
  final Set<PointerDeviceKind>? supportedDevices;

  /// {@template ShadContextMenuRegion.longPressEnabled}
  /// Whether the context menu should be shown when the user long presses the
  /// child, defaults to true only on Android and iOS.
  /// {@endtemplate}
  final bool? longPressEnabled;

  /// {@template ShadContextMenuRegion.tapEnabled}
  /// Whether the context menu should be shown when the user taps/left-clicks
  /// the child.
  ///
  /// Defaults to true on Android and iOS, false on other platforms.
  /// {@endtemplate}
  final bool? tapEnabled;

  @override
  State<ShadContextMenuRegion> createState() => _ShadContextMenuRegionState();
}

class _ShadContextMenuRegionState extends State<ShadContextMenuRegion> {
  ShadContextMenuController? _controller;
  ShadContextMenuController get controller =>
      widget.controller ??
      (_controller ??= ShadContextMenuController(
        isOpen: widget.visible ?? false,
      ));
  Offset? offset;

  final isContextMenuAlreadyDisabled = kIsWeb && !BrowserContextMenu.enabled;

  @override
  void didUpdateWidget(covariant ShadContextMenuRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != null) {
      controller.setOpen(widget.visible!);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void showAtOffset(Offset offset) {
    if (!mounted) return;
    setState(() => this.offset = offset);
    controller.show();
  }

  void hide() {
    controller.hide();
  }

  void show(Offset offset) {
    showAtOffset(offset);
  }

  void onLongPress() {
    assert(offset != null, 'offset must not be null');
    showAtOffset(offset!);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveLongPressEnabled =
        widget.longPressEnabled ??
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    final effectiveTapEnabled =
        widget.tapEnabled ??
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    final isWindows = defaultTargetPlatform == TargetPlatform.windows;

    return ShadContextMenu(
      anchor: offset == null ? null : ShadGlobalAnchor(offset!),
      controller: controller,
      items: widget.items,
      constraints: widget.constraints,
      onHoverArea: widget.onHoverArea,
      padding: widget.padding,
      groupId: widget.groupId,
      effects: widget.effects,
      shadows: widget.shadows,
      decoration: widget.decoration,
      filter: widget.filter,
      popoverReverseDuration: widget.popoverReverseDuration,
      child: ShadGestureDetector(
        behavior: widget.hitTestBehavior,
        supportedDevices: widget.supportedDevices,
        onTapDown: (d) {
          if (effectiveTapEnabled) {
            if (controller.isOpen) {
              hide();
            } else {
              show(d.globalPosition);
            }
          } else {
            hide();
          }
        },
        onSecondaryTapDown: (d) async {
          if (kIsWeb && !isContextMenuAlreadyDisabled) {
            await BrowserContextMenu.disableContextMenu();
          }
          if (!isWindows) show(d.globalPosition);
        },
        onSecondaryTapUp: (d) async {
          if (isWindows) {
            show(d.globalPosition);
            await Future<void>.delayed(Duration.zero);
          }
          if (kIsWeb && !isContextMenuAlreadyDisabled) {
            await BrowserContextMenu.enableContextMenu();
          }
        },
        onLongPressStart: effectiveLongPressEnabled
            ? (d) {
                offset = d.globalPosition;
              }
            : null,
        onLongPress: effectiveLongPressEnabled ? onLongPress : null,
        child: widget.child,
      ),
    );
  }
}

typedef ShadContextMenuController = ShadPopoverController;

class ShadContextMenu extends StatefulWidget {
  const ShadContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.anchor,
    this.visible,
    this.constraints,
    this.onHoverArea,
    this.padding,
    this.groupId,
    this.effects,
    this.shadows,
    this.decoration,
    this.filter,
    this.controller,
    this.onTapOutside,
    this.onTapInside,
    this.onTapUpInside,
    this.onTapUpOutside,
    this.popoverReverseDuration,
  });

  /// {@macro ShadPopover.reverseDuration}
  final Duration? popoverReverseDuration;

  /// {@template ShadContextMenu.child}
  /// The child of the context menu.
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadContextMenu.items}
  /// The items of the context menu.
  /// {@endtemplate}
  final List<Widget> items;

  /// {@template ShadContextMenu.anchor}
  /// The anchor of the context menu.
  /// {@endtemplate}
  final ShadAnchorBase? anchor;

  /// {@template ShadContextMenu.visible}
  /// Whether the context menu is visible, defaults to null.
  /// {@endtemplate}
  final bool? visible;

  /// {@template ShadContextMenu.constraints}
  /// The constraints of the context menu, defaults to
  /// `BoxConstraints(minWidth: 128)`.
  /// {@endtemplate}
  final BoxConstraints? constraints;

  /// {@template ShadContextMenu.onHoverArea}
  /// The callback called when the hover area changes.
  /// {@endtemplate}
  final ValueChanged<bool>? onHoverArea;

  /// {@template ShadContextMenu.padding}
  /// The padding of the context menu, defaults to
  /// `EdgeInsets.symmetric(vertical: 4)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@macro ShadMouseArea.groupId}
  final Object? groupId;

  /// {@macro ShadPopover.effects}
  final List<Effect<Object?>>? effects;

  /// {@macro ShadPopover.shadows}
  final List<BoxShadow>? shadows;

  /// {@macro ShadPopover.decoration}
  final ShadDecoration? decoration;

  /// {@macro ShadPopover.filter}
  final ImageFilter? filter;

  /// {@template ShadContextMenu.controller}
  /// The controller of the context menu, starts from isOpen set to false.
  /// {@endtemplate}
  final ShadContextMenuController? controller;

  /// {@template ShadContextMenu.onTapOutside}
  /// A callback to be invoked when a tap down is detected outside of this
  /// [TapRegion] and any other region with the same [groupId], if any.
  ///
  /// The [PointerDownEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapUpOutside], which is called when a tap up is detected outside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionCallback? onTapOutside;

  /// {@template ShadContextMenu.onTapInside}
  /// A callback to be invoked when a tap down is detected inside of this
  /// [TapRegion], or any other tap region with the same [groupId], if any.
  ///
  /// The [PointerDownEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapUpInside], which is called when a tap up is detected inside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionCallback? onTapInside;

  /// {@template ShadContextMenu.onTapUpInside}
  /// A callback to be invoked when a tap up is detected inside of this
  /// [TapRegion], or any other tap region with the same [groupId], if any.
  ///
  /// The [PointerUpEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapInside], which is called when a tap down is detected inside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionUpCallback? onTapUpInside;

  /// {@template ShadContextMenu.onTapUpOutside}
  /// A callback to be invoked when a tap up is detected outside of this
  /// [TapRegion] and any other region with the same [groupId], if any.
  ///
  /// The [PointerUpEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapOutside], which is called when a tap down is detected outside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionUpCallback? onTapUpOutside;

  @override
  State<ShadContextMenu> createState() => ShadContextMenuState();
}
