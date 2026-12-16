// Pure-Dart AST entrypoint guard (#199).
//
// `package:zuraffa_ui/ast.dart` is the AST surface a consumer with no Flutter
// SDK in its dependency graph imports and runs `dart test` against
// (arrrrny/zuraffa_ui#199). That only compiles while the entrypoint's whole
// import/export/part closure is Flutter-free; the Flutter-bound theme-token
// resolution stays behind `zfa.dart`/`dynamic_ui.dart`. This guard walks the
// closure so a new export cannot silently re-bind the entrypoint to Flutter.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every directive that can pull another library into the compile graph.
/// The whole statement is captured so conditional (`if (...)`) branches are
/// walked too: `import 'a.dart' if (dart.library.io) 'b.dart';` has two.
final _directive = RegExp(r'''(?:import|export|part)\s+(?!of\s)([^;]+);''');
final _quoted = RegExp('''['"]([^'"]+)['"]''');

/// The package's own import prefix, mapping a package URI onto `lib/`.
const _selfPrefix = 'package:zuraffa_ui/';

/// Resolves [uri] against the directory of [from] (both relative paths).
String _resolve(String from, String uri) =>
    File(from).parent.uri.resolve(uri).toFilePath();

void main() {
  test('package:zuraffa_ui/ast.dart closure is Flutter-free', () {
    final root = Directory.current.absolute.path;
    String absolute(String path) => File(path).absolute.path;

    expect(
      File('lib/ast.dart').existsSync(),
      isTrue,
      reason: 'the AST entrypoint under guard must exist',
    );
    final pending = <String>[absolute('lib/ast.dart')];
    final seen = <String>{};
    final offenders = <String>[];

    while (pending.isNotEmpty) {
      final path = pending.removeLast();
      if (!seen.add(path)) continue;
      final file = File(path);
      if (!file.existsSync()) continue;

      final uris = _directive
          .allMatches(file.readAsStringSync())
          .expand((directive) => _quoted.allMatches(directive.group(1)!))
          .map((quoted) => quoted.group(1)!);
      for (final uri in uris) {
        final shown = path.startsWith(root)
            ? path.substring(root.length + 1)
            : path;
        if (uri.startsWith('package:flutter') || uri == 'dart:ui') {
          offenders.add('$shown -> $uri');
        } else if (uri.startsWith(_selfPrefix)) {
          pending.add(absolute('lib/${uri.substring(_selfPrefix.length)}'));
        } else if (!uri.contains(':')) {
          pending.add(_resolve(path, uri));
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'package:zuraffa_ui/ast.dart must stay importable from pure Dart: '
          'keep Flutter-bound libraries out of its closure '
          '(arrrrny/zuraffa_ui#199). '
          'Offenders: ${offenders.join(', ')}',
    );
  });
}
