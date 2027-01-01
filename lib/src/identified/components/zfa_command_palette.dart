import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/components/dialog.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

/// One runnable command in a [ZfaCommandPalette].
@immutable
class ZfaCommand {
  /// Creates a command.
  const ZfaCommand({
    required this.id,
    required this.label,
    this.description,
    this.icon,
    this.keywords = const <String>[],
    this.enabled = true,
    this.onSelected,
  });

  /// Stable identity.
  final Object id;

  /// The visible label.
  final String label;

  /// A secondary line shown under the label.
  final String? description;

  /// An optional leading glyph.
  final Widget? icon;

  /// Extra words the fuzzy filter matches on.
  final List<String> keywords;

  /// Whether the command can run.
  final bool enabled;

  /// Called when the command is chosen.
  final VoidCallback? onSelected;
}

/// A command palette over [child] that opens on `Cmd+K`/`Ctrl+K`, or on
/// [shortcut] when one is given.
///
/// Pressing the accelerator anywhere in the focused subtree opens a modal
/// palette: a filter input, a keyboard-navigable result list (arrow keys,
/// Enter, Escape) and the [commands]. Choosing a command pops the palette and
/// runs its [ZfaCommand.onSelected] (and [onSelected]).
class ZfaCommandPalette extends StatefulWidget with ZfaContract {
  /// Creates a command palette.
  const ZfaCommandPalette({
    super.key,
    required this.commands,
    required this.child,
    this.shortcut,
    this.placeholder = 'Type a command…',
    this.emptyLabel = 'No matching command',
    this.onSelected,
    this.contractEnabled = true,
    this.autofocus = false,
  });

  /// The commands to offer.
  final List<ZfaCommand> commands;

  /// The content the shortcut applies to.
  final Widget child;

  /// The accelerator that opens the palette.
  ///
  /// When null (the default) the palette binds both `Cmd+K` and `Ctrl+K`, so
  /// it opens on every platform; set this to bind a custom accelerator
  /// instead.
  final ShortcutActivator? shortcut;

  /// The filter field's placeholder.
  final String placeholder;

  /// Shown when the filter matches nothing.
  final String emptyLabel;

  /// Called with every chosen command.
  final ValueChanged<ZfaCommand>? onSelected;

  @override
  String get contractId => 'zfa.commandPalette';

  @override
  final bool contractEnabled;

  /// Whether the palette takes initial keyboard focus.
  ///
  /// Defaults to `false` so several desktop widgets can mount inside one
  /// workspace shell without contending for initial focus; the host opts
  /// in explicitly.
  final bool autofocus;

  /// Opens the palette imperatively and returns the chosen command.
  static Future<ZfaCommand?> open(
    BuildContext context, {
    required List<ZfaCommand> commands,
    String placeholder = 'Type a command…',
    String emptyLabel = 'No matching command',
  }) {
    return showShadDialog<ZfaCommand>(
      context: context,
      barrierLabel: 'Close command palette',
      builder: (context) => _ZfaCommandPaletteDialog(
        commands: commands,
        placeholder: placeholder,
        emptyLabel: emptyLabel,
      ),
    );
  }

  @override
  State<ZfaCommandPalette> createState() => _ZfaCommandPaletteState();
}

class _ZfaCommandPaletteState extends State<ZfaCommandPalette> {
  Future<void> _open() async {
    final command = await ZfaCommandPalette.open(
      context,
      commands: widget.commands,
      placeholder: widget.placeholder,
      emptyLabel: widget.emptyLabel,
    );
    if (command == null) return;
    widget.onSelected?.call(command);
    command.onSelected?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bindings = <ShortcutActivator, VoidCallback>{};
    if (widget.shortcut != null) {
      bindings[widget.shortcut!] = _open;
    } else {
      bindings[const SingleActivator(LogicalKeyboardKey.keyK, meta: true)] =
          _open;
      bindings[const SingleActivator(LogicalKeyboardKey.keyK, control: true)] =
          _open;
    }
    return CallbackShortcuts(
      bindings: bindings,
      child: Focus(autofocus: widget.autofocus, child: widget.child),
    );
  }
}

class _ZfaCommandPaletteDialog extends StatefulWidget {
  const _ZfaCommandPaletteDialog({
    required this.commands,
    required this.placeholder,
    required this.emptyLabel,
  });

  final List<ZfaCommand> commands;
  final String placeholder;
  final String emptyLabel;

  @override
  State<_ZfaCommandPaletteDialog> createState() =>
      _ZfaCommandPaletteDialogState();
}

class _ZfaCommandPaletteDialogState extends State<_ZfaCommandPaletteDialog> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<ZfaCommand> get _filtered {
    final query = _query.text.trim().toLowerCase();
    if (query.isEmpty) return widget.commands;
    bool matches(ZfaCommand command) {
      final haystack = <String>[
        command.label,
        if (command.description != null) command.description!,
        ...command.keywords,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }

    return widget.commands.where(matches).toList();
  }

  void _move(int delta) {
    final filtered = _filtered;
    if (filtered.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta).clamp(
        0,
        filtered.length - 1,
      );
    });
  }

  void _run() {
    final filtered = _filtered;
    if (filtered.isEmpty) return;
    final command = filtered[_selectedIndex.clamp(0, filtered.length - 1)];
    if (!command.enabled) return;
    Navigator.of(context).pop(command);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _move(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _run();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _filtered;
    // Clamp for display only: `build` stays pure, and `_move`/`_run` clamp
    // their own reads of the index.
    final selectedIndex = filtered.isEmpty
        ? 0
        : _selectedIndex.clamp(0, filtered.length - 1);
    return Focus(
      onKeyEvent: _onKey,
      child: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShadInput(
              controller: _query,
              focusNode: _focus,
              autofocus: true,
              placeholder: Text(widget.placeholder),
              onChanged: (_) => setState(() => _selectedIndex = 0),
              onSubmitted: (_) => _run(),
            ),
            const SizedBox(height: 8),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 24,
                ),
                child: Text(
                  widget.emptyLabel,
                  style: theme.textTheme.muted,
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) => _CommandRow(
                    command: filtered[index],
                    selected: index == selectedIndex,
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      _run();
                    },
                    onHover: () => setState(() => _selectedIndex = index),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            DefaultTextStyle.merge(
              style: theme.textTheme.muted,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Text('↑↓ navigate', style: theme.textTheme.muted),
                    const SizedBox(width: 16),
                    Text('↵ run', style: theme.textTheme.muted),
                    const SizedBox(width: 16),
                    Text('esc close', style: theme.textTheme.muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            ColoredBox(
              color: scheme.border.withValues(alpha: 0.4),
              child: const SizedBox(height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({
    required this.command,
    required this.selected,
    required this.onTap,
    required this.onHover,
  });

  final ZfaCommand command;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onHover;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final foreground = command.enabled
        ? scheme.foreground
        : scheme.mutedForeground;
    return MouseRegion(
      onEnter: (_) => onHover(),
      cursor: command.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: command.enabled ? onTap : null,
        child: Semantics(
          button: true,
          enabled: command.enabled,
          selected: selected,
          label: command.label,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? scheme.accent : const Color(0x00000000),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                if (command.icon != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: IconTheme.merge(
                      data: IconThemeData(size: 16, color: foreground),
                      child: command.icon!,
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(command.label, style: TextStyle(color: foreground)),
                      if (command.description != null)
                        Text(
                          command.description!,
                          style: theme.textTheme.muted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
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
