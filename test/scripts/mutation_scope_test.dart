import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the fix for arrrrny/zuraffa_ui#481.
///
/// `mutation-scope.xml` carried two stale entries pointing at files deleted
/// from the tree (`live_ui_screen_renderer_state.dart`,
/// `MigrationNodes.dart`). This test fails on any missing or duplicate
/// `<file>` entry, so the manifest can never drift off disk again.
void main() {
  final scopeFile = File('mutation-scope.xml');

  List<String> fileEntries() {
    final content = scopeFile.readAsStringSync();
    return RegExp(r'<file>(.+?)</file>')
        .allMatches(content)
        .map((m) => m.group(1)!.trim())
        .toList();
  }

  test('mutation-scope.xml exists and lists at least one file', () {
    expect(
      scopeFile.existsSync(),
      isTrue,
      reason: 'mutation-scope.xml not found at repo root',
    );
    expect(fileEntries(), isNotEmpty);
  });

  test('mutation-scope.xml has no duplicate <file> entries', () {
    final entries = fileEntries();
    final duplicates = entries
        .where((e) => entries.where((other) => other == e).length > 1)
        .toSet();
    expect(duplicates, isEmpty, reason: 'duplicate entries: $duplicates');
  });

  test('every <file> entry exists on disk', () {
    final missing = fileEntries().where((p) => !File(p).existsSync()).toList();
    expect(missing, isEmpty, reason: 'missing files: $missing');
  });
}