import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

/// Interactive desktop-style IDE workspace demo covering REQ-03:
/// [ZfaTitleBar], [ZfaToolbar], [ZfaToolbarItem], [ZfaSidebar],
/// [ZfaSplitPane], [ZfaSplitPanePanel], [ZfaTreeView], [ZfaTreeNode],
/// [ZfaTabStrip], [ZfaTabStripTab], [ZfaTabStripShortcuts],
/// [ZfaContextMenuSurface], [ZfaContextMenuEntry], [ZfaCommandPalette],
/// and [ZfaCommand].
class CertifiedWorkspaceDemo extends StatefulWidget {
  const CertifiedWorkspaceDemo({
    super.key,
    this.onCommandExecuted,
  });

  final ValueChanged<String>? onCommandExecuted;

  @override
  State<CertifiedWorkspaceDemo> createState() => _CertifiedWorkspaceDemoState();
}

class _CertifiedWorkspaceDemoState extends State<CertifiedWorkspaceDemo> {
  final List<String> _openTabIds = <String>['main.dart', 'README.md'];
  final Set<Object> _pinnedIds = <Object>{};
  Set<Object> _expandedIds = <Object>{'lib', 'nested'};
  String _selectedId = 'main.dart';
  String _lastEvent = 'ready';
  bool _sidebarCollapsed = false;
  // WORKAROUND(zfa-context-menu-region): https://github.com/arrrrny/zuraffa_ui/issues/449 — .workarounds/zfa-context-menu-region/workaround.md
  bool _contextMenuVisible = false;

  static const List<ZfaTreeNode> _treeNodes = <ZfaTreeNode>[
    ZfaTreeNode(
      id: 'lib',
      label: Text('lib'),
      children: [
        ZfaTreeNode(id: 'main.dart', label: Text('main.dart')),
        ZfaTreeNode(
          id: 'nested',
          label: Text('src'),
          children: [
            ZfaTreeNode(
              id: 'deep',
              label: Text('widgets'),
              children: [
                ZfaTreeNode(id: 'button.dart', label: Text('button.dart')),
              ],
            ),
          ],
        ),
      ],
    ),
    ZfaTreeNode(id: 'README.md', label: Text('README.md')),
  ];

  void _openNode(Object id) {
    final name = '$id';
    if (name == 'lib' || name == 'nested' || name == 'deep') {
      return;
    }
    setState(() {
      if (!_openTabIds.contains(name)) {
        _openTabIds.add(name);
      }
      _selectedId = name;
      _lastEvent = 'opened:$name';
    });
  }

  void _closeTab(Object id) {
    final name = '$id';
    setState(() {
      _openTabIds.remove(name);
      if (_selectedId == name) {
        _selectedId = _openTabIds.isEmpty ? '' : _openTabIds.first;
      }
      _lastEvent = 'closed:$name';
    });
  }

  void _selectRelative(int delta) {
    if (_openTabIds.isEmpty) return;
    final current = _openTabIds.indexOf(_selectedId);
    final next = (current < 0 ? 0 : current + delta) % _openTabIds.length;
    setState(() {
      _selectedId = _openTabIds[next < 0 ? _openTabIds.length - 1 : next];
      _lastEvent = 'selected:$_selectedId';
    });
  }

  List<ZfaCommand> get _commands => <ZfaCommand>[
    ZfaCommand(
      id: 'open-button',
      label: 'Open button.dart',
      description: 'Jump to the nested widget file',
      keywords: const ['widget', 'button'],
      onSelected: () {
        _openNode('button.dart');
        widget.onCommandExecuted?.call('open-button');
      },
    ),
    ZfaCommand(
      id: 'toggle-sidebar',
      label: 'Toggle Sidebar',
      description: 'Collapse or expand the workspace sidebar',
      keywords: const ['rail', 'panel'],
      onSelected: () {
        setState(() {
          _sidebarCollapsed = !_sidebarCollapsed;
          _lastEvent = 'sidebar:${_sidebarCollapsed ? 'collapsed' : 'open'}';
        });
        widget.onCommandExecuted?.call('toggle-sidebar');
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final commands = _commands;
    return ZfaCommandPalette(
      commands: commands,
      onSelected: (command) => setState(() => _lastEvent = 'cmd:${command.id}'),
      child: ZfaTabStripShortcuts(
        onClose: () => _closeTab(_selectedId),
        onNext: () => _selectRelative(1),
        onPrevious: () => _selectRelative(-1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZfaTitleBar(
              title: const Text('Zuraffa Workspace'),
              subtitle: Text(_lastEvent),
              toolbar: ZfaToolbar(
                items: [
                  ZfaToolbarItem(
                    icon: const Text('⌘'),
                    label: const Text('Palette'),
                    tooltip: 'Open command palette',
                    onPressed: () async {
                      final selected = await ZfaCommandPalette.open(
                        context,
                        commands: commands,
                      );
                      if (selected == null) return;
                      if (mounted) {
                        setState(() => _lastEvent = 'cmd:${selected.id}');
                      }
                      selected.onSelected?.call();
                    },
                  ),
                  ZfaToolbarItem(
                    icon: const Text('+'),
                    label: const Text('Open button.dart'),
                    tooltip: 'Open nested file',
                    onPressed: () => _openNode('button.dart'),
                  ),
                ],
                trailing: Text(_selectedId.isEmpty ? 'No tab' : _selectedId),
              ),
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZfaSidebar(
                    initiallyCollapsed: _sidebarCollapsed,
                    onCollapsedChanged: (collapsed) =>
                        setState(() => _sidebarCollapsed = collapsed),
                    collapsedIcon: const Text('📁'),
                    child: ZfaTreeView(
                      nodes: _treeNodes,
                      selectedId: _selectedId,
                      expandedIds: _expandedIds,
                      onExpandedChanged: (ids) =>
                          setState(() => _expandedIds = ids),
                      onSelected: _openNode,
                      header: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('EXPLORER'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ZfaSplitPane(
                      panels: [
                        ZfaSplitPanePanel(
                          id: 'editor',
                          defaultSize: 0.7,
                          minSize: 0.3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ZfaTabStrip(
                                selectedId: _selectedId,
                                onSelected: (id) =>
                                    setState(() => _selectedId = '$id'),
                                onClosed: _closeTab,
                                onPinnedChanged: (id, pinned) {
                                  setState(() {
                                    if (pinned) {
                                      _pinnedIds.add(id);
                                    } else {
                                      _pinnedIds.remove(id);
                                    }
                                    _lastEvent = 'pin:$id:$pinned';
                                  });
                                },
                                onReordered: (oldIndex, newIndex) {
                                  setState(() {
                                    final item = _openTabIds.removeAt(oldIndex);
                                    _openTabIds.insert(newIndex, item);
                                    _lastEvent = 'reorder:$oldIndex->$newIndex';
                                  });
                                },
                                tabs: [
                                  for (final id in _openTabIds)
                                    ZfaTabStripTab(
                                      id: id,
                                      label: Text(id),
                                      pinned: _pinnedIds.contains(id),
                                    ),
                                ],
                              ),
                              Expanded(
                                // WORKAROUND(zfa-context-menu-region): https://github.com/arrrrny/zuraffa_ui/issues/449 — .workarounds/zfa-context-menu-region/workaround.md
                                // WORKAROUND(arrrrny/zuraffa_ui#449): ZfaContextMenuSurface wraps ShadContextMenu instead of ShadContextMenuRegion.
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onSecondaryTap: () => setState(
                                    () => _contextMenuVisible = true,
                                  ),
                                  child: ZfaContextMenuSurface(
                                    visible: _contextMenuVisible,
                                    items: [
                                      ZfaContextMenuEntry(
                                        shortcut: const SingleActivator(
                                          LogicalKeyboardKey.keyR,
                                          meta: true,
                                        ),
                                        onPressed: () => setState(() {
                                          _contextMenuVisible = false;
                                          _lastEvent = 'ctx:run';
                                        }),
                                        child: const Text('Run File'),
                                      ),
                                      ZfaContextMenuEntry(
                                        onPressed: () {
                                          setState(
                                            () => _contextMenuVisible = false,
                                          );
                                          _closeTab(_selectedId);
                                        },
                                        child: const Text('Close Active Tab'),
                                      ),
                                    ],
                                    child: Center(
                                      child: Text(
                                        _selectedId.isEmpty
                                            ? 'Empty editor'
                                            : 'Active: $_selectedId',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ZfaSplitPanePanel(
                          id: 'inspector',
                          defaultSize: 0.3,
                          minSize: 0.2,
                          collapsible: true,
                          child: Center(child: Text('Inspector')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
