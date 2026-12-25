// Exports the published UiScreenDocument JSON Schema into zuraffa_ast.
//
// The schema file is the canonical artifact (docs/migration-v8.md points at
// it); the pure-Dart AST carries the same document as a generated payload so
// `uiScreenJsonSchema()` is importable without the Flutter package. The root
// schema test asserts the two are equal, so a schema edit that forgets to
// regenerate fails CI instead of drifting.
//
//   dart run scripts/export_ui_schema.dart
import 'dart:convert';
import 'dart:io';

const String _source = 'schema/ui_screen_document.schema.json';
const String _target =
    'packages/zuraffa_ast/lib/src/schema/ui_screen_json_schema_payload.dart';

void main() {
  final raw = File(_source).readAsStringSync();
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, Object?>) {
    throw StateError('$_source is not a JSON object');
  }
  // Re-encode canonically: formatting drift in the JSON file must not churn
  // the generated payload, only a content change should.
  final canonical = const JsonEncoder.withIndent('  ').convert(decoded);
  if (canonical.contains("'''")) {
    throw StateError(
      '$_source contains a triple quote; the raw-string payload cannot carry '
      'it',
    );
  }
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT EDIT BY HAND.')
    ..writeln('// Source: $_source')
    ..writeln('// Regenerate: dart run scripts/export_ui_schema.dart')
    ..writeln()
    ..writeln('/// The UiScreenDocument JSON Schema, as canonical JSON text.')
    ..writeln('///')
    ..writeln(
      '/// Decoded by `uiScreenJsonSchema()`; kept as text so the schema',
    )
    ..writeln(
      '/// stays readable and diffable exactly as the published file is.',
    )
    ..writeln("const String uiScreenJsonSchemaJson = r'''")
    ..writeln(canonical)
    ..writeln("''';");
  File(_target)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(buffer.toString());
  stdout.writeln('wrote $_target (${canonical.length} bytes)');
}
