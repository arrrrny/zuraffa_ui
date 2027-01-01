import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

/// The macOS desktop window chrome: a title bar with an optional toolbar.
///
/// [leading] sits after the traffic-light inset, [title]/[subtitle] are
/// centered, [trailing] is right-aligned, and [toolbar] renders as a second row
/// under the title. The bar paints the theme background with a bottom hairline,
/// so it composes above any content without a Scaffold.
class ZfaTitleBar extends StatelessWidget with ZfaContract {
  /// Creates a title bar.
  const ZfaTitleBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading = const <Widget>[],
    this.trailing = const <Widget>[],
    this.toolbar,
    this.height = 52,
    this.trafficLightInset = 78,
    this.contractEnabled = true,
  });

  /// The window title.
  final Widget? title;

  /// A secondary line under the title.
  final Widget? subtitle;

  /// Widgets after the traffic-light inset, before the centered title.
  final List<Widget> leading;

  /// Widgets at the trailing edge.
  final List<Widget> trailing;

  /// An optional toolbar row below the title.
  final Widget? toolbar;

  /// The title row height.
  final double height;

  /// The space reserved for the macOS traffic lights (close/minimize/zoom).
  final double trafficLightInset;

  @override
  String get contractId => 'zfa.titleBar';

  @override
  final bool contractEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: 'Window title bar',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.background,
          border: Border(bottom: BorderSide(color: scheme.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: height,
              child: Row(
                children: [
                  SizedBox(width: trafficLightInset),
                  ...leading,
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (title != null)
                            DefaultTextStyle.merge(
                              style: theme.textTheme.small.copyWith(
                                color: scheme.foreground,
                              ),
                              child: title!,
                            ),
                          if (subtitle != null)
                            DefaultTextStyle.merge(
                              style: theme.textTheme.muted,
                              child: subtitle!,
                            ),
                        ],
                      ),
                    ),
                  ),
                  ...trailing,
                  const SizedBox(width: 8),
                ],
              ),
            ),
            ?toolbar,
          ],
        ),
      ),
    );
  }
}

/// One toolbar action: an icon with a label, hover highlight and a callback.
class ZfaToolbarItem extends StatefulWidget {
  /// Creates a toolbar action.
  const ZfaToolbarItem({
    super.key,
    required this.icon,
    this.label,
    this.onPressed,
    this.enabled = true,
    this.tooltip,
  });

  /// The action glyph.
  final Widget icon;

  /// An optional label next to the glyph.
  final Widget? label;

  /// Called on tap.
  final VoidCallback? onPressed;

  /// Whether the action is enabled.
  final bool enabled;

  /// An optional tooltip text (also the semantics label).
  final String? tooltip;

  @override
  State<ZfaToolbarItem> createState() => _ZfaToolbarItemState();
}

class _ZfaToolbarItemState extends State<ZfaToolbarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final enabled = widget.enabled && widget.onPressed != null;
    final foreground = enabled ? scheme.foreground : scheme.mutedForeground;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.tooltip,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? widget.onPressed : null,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _hovered && enabled
                  ? scheme.muted
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: 16, color: foreground),
                  child: widget.icon,
                ),
                if (widget.label case final label?)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.small.copyWith(color: foreground),
                      child: label,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact toolbar row: [items] laid out horizontally with an optional
/// trailing widget.
class ZfaToolbar extends StatelessWidget {
  /// Creates a toolbar.
  const ZfaToolbar({
    super.key,
    required this.items,
    this.trailing,
    this.height = 36,
  });

  /// The toolbar actions.
  final List<Widget> items;

  /// An optional widget at the trailing edge.
  final Widget? trailing;

  /// The toolbar height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.muted.withValues(alpha: 0.4),
        border: Border(top: BorderSide(color: scheme.border)),
      ),
      child: Row(
        children: [
          ...items,
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}
