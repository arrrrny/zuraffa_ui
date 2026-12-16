// ZuraffaApp composes with ZuraffaAppRunner: when a bootstrap is supplied the
// app owns the runtime lifecycle (loading, error + retry, success) and exposes
// the booted runtime to its subtree through ZfaScope.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

Future<Result<ZuraffaBootstrap, AppFailure>> _boot() {
  return ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
}

void main() {
  group('ZuraffaApp under ZuraffaAppRunner', () {
    testWidgets('renders the loading builder while the bootstrap runs', (
      tester,
    ) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      await tester.pumpWidget(
        ZuraffaApp(
          bootstrap: () => gate.future,
          loadingBuilder: (_) => const Text('booting'),
          home: const Text('ready'),
        ),
      );
      await tester.pump();

      expect(find.text('booting'), findsOneWidget);
      expect(find.text('ready'), findsNothing);

      gate.complete(await _boot());
      await tester.pumpAndSettle();

      expect(find.text('ready'), findsOneWidget);
      expect(find.text('booting'), findsNothing);
    });

    testWidgets('renders the error builder and retries the bootstrap', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        ZuraffaApp(
          bootstrap: () {
            calls++;
            if (calls == 1) {
              return Future.syncValue(
                Err(AppFailure.timeout(message: 'runtime did not start')),
              );
            }
            return _boot();
          },
          errorBuilder: (context, failure, retry) => GestureDetector(
            onTap: retry,
            child: Text('retry: ${failure.message}'),
          ),
          home: const Text('ready'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('retry: runtime did not start'), findsOneWidget);
      expect(find.text('ready'), findsNothing);

      await tester.tap(find.text('retry: runtime did not start'));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('ready'), findsOneWidget);
    });

    testWidgets('scopes the booted bootstrap and container for the subtree', (
      tester,
    ) async {
      ZuraffaBootstrap? booted;
      ZfaContainer? scoped;
      ZuraffaBootstrap? scopedBootstrap;
      await tester.pumpWidget(
        ZuraffaApp(
          bootstrap: () async {
            final result = await _boot();
            booted = result.valueOrNull;
            return result;
          },
          home: Builder(
            builder: (context) {
              scoped = ZfaScope.maybeOf<ZfaContainer>(context);
              scopedBootstrap = ZfaScope.maybeOf<ZuraffaBootstrap>(context);
              return const Text('ready');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ready'), findsOneWidget);
      expect(identical(scoped, booted!.container), isTrue);
      expect(identical(scopedBootstrap, booted), isTrue);
    });

    testWidgets('without a bootstrap the app renders directly', (
      tester,
    ) async {
      await tester.pumpWidget(const ZuraffaApp(home: Text('plain')));
      await tester.pumpAndSettle();

      expect(find.text('plain'), findsOneWidget);
    });
  });
}
