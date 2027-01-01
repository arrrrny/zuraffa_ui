// Web test config — no `dart:io`.
//
// The desktop drift comparator is `dart:io`-only and is not compiled on web
// (issue #604). On web the stock flutter_test golden behavior applies
// unchanged: the web `LocalFileComparator` (flutter_test's `_goldens_web.dart`)
// has no `basedir`, so wiring the desktop comparator here would not compile.
import 'dart:async';

/// Web passthrough: no `dart:io` comparator; stock flutter_test behavior.
Future<void> configureTestExecutable(FutureOr<void> Function() testMain) async {
  await testMain();
}
