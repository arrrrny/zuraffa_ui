// Issue #435: the five bare `catch` blocks in lib/src/ replaced with typed
// `on` clauses.
//
// This is the fail-then-pass regression test for the issue's acceptance
// criterion #1 (zero uncatch `} catch (` under lib/) and for the conversion of
// all five handlers: it fails on the unfixed tree (five bare catches) and
// passes once every one is a typed `on` clause. The xray fix keeps its stack
// bindings via a typed `on Exception catch (...)`, which this regex does not
// match (`} on ... catch (` is not a bare catch).
//
// A gesture-level behavioural test of the X-Ray boundary (#3) was attempted and
// dropped: the boundary reports handled errors via FlutterError.reportError and
// flutter_test surfaces any exception that propagates through the gesture
// binding as an "EXCEPTION CAUGHT BY ... FRAMEWORK" failure independent of the
// test's own expectation, so it cannot assert the swallow/propagate contract as
// a clean green. #3's Error-propagation is enforced by the typed `on Exception`
// clause (Dart does not catch Errors with `on Exception`) plus the invariant
// above; the intent decoder's digest behaviour (including the UnsupportedError
// fallback) is covered by the existing test/dispatch/ui_action_dispatcher_test,
// run in the verification slice.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no bare catch blocks remain under lib/', () {
    final lib = Directory('lib');
    expect(lib.existsSync(), isTrue, reason: 'expected a lib/ tree');
    final hits = <String>[];
    for (final entity in lib.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final line in entity.readAsLinesSync()) {
        if (RegExp(r'\}\s*catch\s*\(').hasMatch(line)) {
          hits.add('${entity.path}: $line');
        }
      }
    }
    expect(
      hits,
      isEmpty,
      reason: 'bare catch blocks remain under lib/:\n${hits.join('\n')}',
    );
  });
}
