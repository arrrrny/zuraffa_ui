part of '../ui_v8_codemod.dart';

// Diagnostics, contract ids and the typed v7 wire reads shared by the
// node mapper.
mixin _MigrationSupport {
  String get document;
  final List<UiMigrationDiagnostic> diagnostics = <UiMigrationDiagnostic>[];
  final Set<String> _contractIds = <String>{};

  void report(
    UiMigrationDiagnosticKind kind,
    String pointer,
    String reason,
    String targetApi,
  ) {
    diagnostics.add(
      UiMigrationDiagnostic(
        document: document,
        jsonPointer: pointer,
        reason: reason,
        targetApi: targetApi,
        kind: kind,
      ),
    );
  }

  void dropped(String pointer, String field, [String targetApi = 'none']) {
    report(
      UiMigrationDiagnosticKind.droppedField,
      pointer,
      'v7 field "$field" has no v8 counterpart',
      targetApi,
    );
  }

  String contractId(Object? preferred, String path) {
    var candidate = preferred is String ? preferred.trim() : '';
    if (candidate.isEmpty) {
      candidate = 'v7.${_dotted(path)}';
    }
    var unique = candidate;
    var suffix = 2;
    while (!_contractIds.add(unique)) {
      unique = '$candidate.$suffix';
      suffix++;
    }
    return unique;
  }

  String? _string(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is String) return value;
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a string, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  double? _double(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a number, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  int? _int(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected an integer, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  bool? _bool(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is bool) return value;
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a boolean, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  List<Object?> _list(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return const <Object?>[];
    if (value is List) return value;
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a list, got ${value.runtimeType}',
      'none',
    );
    return const <Object?>[];
  }

  Map<String, Object?>? _map(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final value = map[key];
    if (value == null) return null;
    if (value is Map) return _asMap(value);
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected an object, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  Map<String, Object?>? _intent(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final action = _map(map, key, path);
    if (action == null) return null;
    final name = action['action'];
    if (name is! String) return action;
    final args = action['args'];
    if (args is! Map) return <String, Object?>{'kind': name};
    final flattened = <String, Object?>{..._asMap(args)};
    if (flattened.containsKey('kind')) {
      // The intent kind is the discriminator the dispatcher reads from
      // `/kind`; an argument that happens to be named `kind` must not
      // overwrite it.
      flattened.remove('kind');
      report(
        UiMigrationDiagnosticKind.decision,
        '$path/$key/args/kind',
        "the argument 'kind' was dropped; the intent kind "
            "'$name' is the discriminator",
        'InteractiveUiNode.onTapIntent / onSubmittedIntent',
      );
    }
    return <String, Object?>{'kind': name, ...flattened};
  }

  static String _dotted(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    return trimmed
        .replaceAll('/', '.')
        .replaceAll('[', '.')
        .replaceAll(']', '')
        .replaceAll('..', '.');
  }

  UiNode _toggle(Map<String, Object?> raw, String path, String id) {
    if (raw['value'] != null) {
      dropped('$path/value', 'value', 'InteractiveUiNode.bind');
    }
    return InteractiveUiNode.fromTrusted(
      contractId: id,
      enabled: _bool(raw, 'enabled', path) ?? true,
      interactiveType: 'toggle',
      label: _string(raw, 'label', path),
      onTapIntent: _intent(raw, 'action', path),
    );
  }
}
