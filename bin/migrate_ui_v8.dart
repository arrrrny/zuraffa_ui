// Migrates v7 ShadNodeTree JSON documents to the v8 UiScreenDocument schema.
//
// Dry-run by default: it prints what each document would become and every
// semantic decision, and writes nothing. `--apply` writes the migrated JSON;
// a second run over the output is a no-op (idempotence).
//
// Usage:
//   dart run bin/migrate_ui_v8.dart [options] <file-or-directory>...
//
// Options:
//   --apply             write the migrated documents (default: dry run)
//   --in-place          with --apply, overwrite the source and keep its
//                       original bytes at <file>.v7.bak (the rollback)
//   --out-dir <dir>     with --apply, write <name>.v8.json into <dir>
//   --screen-id <id>    override the document's screenId (single document)
//   --title <title>     override the document's title
//   --json              print the machine-readable report instead of text
//   --strict            exit 2 when a document reports manual work
//   --help, -h          print this help
import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_ui/src/migration/ui_v8_codemod.dart';

const _usage = '''
Migrate v7 ShadNodeTree JSON documents to the v8 UiScreenDocument schema.

Usage: dart run bin/migrate_ui_v8.dart [options] <file-or-directory>...

Options:
  --apply             write the migrated documents (default: dry run)
  --in-place          with --apply, overwrite the source, keeping the original
                      bytes at <file>.v7.bak (the rollback)
  --out-dir <dir>     with --apply, write <name>.v8.json into <dir>
  --screen-id <id>    override the document's screenId (single document)
  --title <title>     override the document's title
  --json              print the machine-readable report instead of text
  --strict            exit 2 when a document reports manual work
  --help, -h          print this help
''';

Future<void> main(List<String> arguments) async {
  final paths = <String>[];
  var apply = false;
  var inPlace = false;
  var strict = false;
  var asJson = false;
  String? outDir;
  String? screenId;
  String? title;

  for (var i = 0; i < arguments.length; i++) {
    final argument = arguments[i];
    switch (argument) {
      case '--apply':
        apply = true;
      case '--in-place':
        inPlace = true;
      case '--strict':
        strict = true;
      case '--json':
        asJson = true;
      case '--out-dir':
        outDir = _value(arguments, ++i, '--out-dir');
      case '--screen-id':
        screenId = _value(arguments, ++i, '--screen-id');
      case '--title':
        title = _value(arguments, ++i, '--title');
      case '--help' || '-h':
        stdout.write(_usage);
        return;
      default:
        if (argument.startsWith('-')) {
          stderr.writeln('unknown option: $argument');
          stderr.write(_usage);
          exitCode = 64;
          return;
        }
        paths.add(argument);
    }
  }
  if (paths.isEmpty) {
    stderr.write(_usage);
    exitCode = 64;
    return;
  }
  if (inPlace && outDir != null) {
    stderr.writeln('--in-place and --out-dir are mutually exclusive');
    exitCode = 64;
    return;
  }

  final files = _collect(paths);
  if (files.isEmpty) {
    stderr.writeln('no JSON documents found in ${paths.join(', ')}');
    exitCode = 66;
    return;
  }

  const codemod = UiV8Codemod();
  final results = <UiMigrationResult>[];
  var hadError = false;
  for (final file in files) {
    final source = await File(file).readAsString();
    final result = codemod.migrate(
      source,
      document: file,
      screenId: screenId,
      title: title,
    );
    results.add(result);
    if (!result.isOk) hadError = true;

    if (apply && result.isOk && result.changed) {
      final target = _targetFor(file, inPlace: inPlace, outDir: outDir);
      if (inPlace) {
        final backup = File('$file.v7.bak');
        if (!backup.existsSync()) {
          await backup.writeAsString(source);
        }
      }
      await target.parent.create(recursive: true);
      final migrated = const JsonEncoder.withIndent(
        '  ',
      ).convert(result.migratedWire());
      await target.writeAsString('$migrated\n');
      if (!asJson) stdout.writeln('WROTE   $file -> ${target.path}');
    } else if (!asJson) {
      final state = !result.isOk
          ? 'ERROR  '
          : result.changed
          ? (apply ? 'SKIP   ' : 'DRY-RUN')
          : 'NO-OP  ';
      final version = result.screen?.schemaVersion;
      stdout.writeln('$state $file${version == null ? '' : ' (v$version)'}');
    }
    if (!asJson) {
      if (result.error != null) stderr.writeln('  error: ${result.error}');
      for (final diagnostic in result.diagnostics) {
        stdout.writeln('  $diagnostic');
      }
    }
  }

  if (asJson) {
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert(<String, Object?>{
        'apply': apply,
        'documents': <Object?>[
          for (final result in results) result.debugJson(),
        ],
      }),
    );
  } else {
    final manual = results.where((r) => r.hasManualWork).length;
    stdout.writeln(
      '${apply ? 'Applied' : 'Dry run'}: ${results.length} document(s), '
      '$manual with manual work'
      '${hadError ? ', at least one error' : ''}.',
    );
    if (!apply) {
      stdout.writeln('Re-run with --apply to write the migrated documents.');
    }
  }

  if (hadError) {
    exitCode = 1;
  } else if (strict && results.any((r) => r.hasManualWork)) {
    exitCode = 2;
  }
}

String _value(List<String> arguments, int index, String option) {
  if (index >= arguments.length) {
    stderr.writeln('$option requires a value');
    exit(64);
  }
  return arguments[index];
}

List<String> _collect(List<String> paths) {
  final files = <String>[];
  for (final path in paths) {
    final type = FileSystemEntity.typeSync(path);
    if (type == FileSystemEntityType.file) {
      files.add(path);
    } else if (type == FileSystemEntityType.directory) {
      for (final entity in Directory(path).listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.json')) {
          files.add(entity.path);
        }
      }
    } else {
      stderr.writeln('not found: $path');
    }
  }
  files.sort();
  return files;
}

File _targetFor(String source, {required bool inPlace, String? outDir}) {
  if (inPlace) return File(source);
  final name = source.split(Platform.pathSeparator).last;
  final base = name.endsWith('.json')
      ? name.substring(0, name.length - '.json'.length)
      : name;
  final directory = outDir ?? File(source).parent.path;
  return File('$directory/$base.v8.json');
}
