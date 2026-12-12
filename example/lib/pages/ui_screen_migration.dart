import 'package:example/common/base_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/zfa.dart';

/// A v7 `ShadNodeTree` document as it was stored by existing consumers.
const _v7Screen = '''
{
  "schemaVersion": 1,
  "root": {
    "widgetType": "column",
    "gap": 12,
    "crossAxisAlignment": "start",
    "children": [
      {"widgetType": "text", "text": "Dynamic UI", "style": "h2"},
      {"widgetType": "badge", "label": "v8"},
      {"widgetType": "progress", "value": 0.4},
      {"widgetType": "button", "label": "Buy"}
    ]
  }
}
''';

/// The smallest real [ZfaController]: the page renders, it never dispatches.
final class _Controller
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _Controller() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

/// Renders a v7 document after migrating it with [UiV8Codemod], next to the
/// semantic decisions the migration reported.
class UiScreenMigrationPage extends StatefulWidget {
  const UiScreenMigrationPage({super.key});

  @override
  State<UiScreenMigrationPage> createState() => _UiScreenMigrationPageState();
}

class _UiScreenMigrationPageState extends State<UiScreenMigrationPage> {
  final UiMigrationResult _migration = const UiV8Codemod().migrate(
    _v7Screen,
    document: 'example screen',
    screenId: 'example',
    title: 'Migrated v7 screen',
  );
  final ZfaStore _store = ZfaStore(registry: ZfaTypeRegistry());
  final _Controller _controller = _Controller();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = _migration.screen;
    return BaseScaffold(
      appBarTitle: 'UiScreen migration',
      wrapChildrenInScrollable: false,
      children: [
        Text(
          'schemaVersion ${screen?.schemaVersion ?? '-'} · '
          '${_migration.diagnostics.length} migration note(s)',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SizedBox(
          height: 320,
          child: screen == null
              ? Text(_migration.error ?? 'migration failed')
              : UiScreenRenderer.fromDocument(
                  screen,
                  controller: _controller,
                  store: _store,
                ),
        ),
        if (_migration.hasManualWork)
          Text(
            'Manual work reported: '
            '${_migration.diagnostics.where((d) => d.isManualWork).length}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        for (final diagnostic in _migration.diagnostics)
          Text(
            '${diagnostic.jsonPointer} ${diagnostic.reason}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
