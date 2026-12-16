// ZuraffaApp composes with the zuraffa_flutter runtime bridges (issue #186):
// the app shell scopes the bootstrapped runtime container and the host's
// navigation port through ZfaScope, so a UI subtree resolves one runtime + UI
// stack instead of a parallel one.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

final class _MockNavigation extends Mock implements ZfaNavigationPort {}

ZfaContainer _container() => ZfaContainer(
  registry: ZfaTypeRegistry(),
  store: null,
  outboxStorage: InMemoryOutboxStorage(),
  reactionBus: ZfaReactionBus(),
);

void main() {
  testWidgets('scopes the runtime container and the navigation port', (
    tester,
  ) async {
    final container = _container();
    final navigation = _MockNavigation();
    ZfaContainer? seenContainer;
    ZfaNavigationPort? seenNavigation;

    await tester.pumpWidget(
      ZuraffaApp(
        runtime: container,
        navigation: navigation,
        home: Builder(
          builder: (context) {
            seenContainer = ZfaScope.maybeOf<ZfaContainer>(context);
            seenNavigation = ZfaScope.maybeOf<ZfaNavigationPort>(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(seenContainer, same(container));
    expect(seenNavigation, same(navigation));
  });

  testWidgets('mounts no runtime scope it was not given', (tester) async {
    ZfaContainer? seenContainer;

    await tester.pumpWidget(
      ZuraffaApp(
        home: Builder(
          builder: (context) {
            seenContainer = ZfaScope.maybeOf<ZfaContainer>(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(seenContainer, isNull);
  });

  testWidgets('composes with ZuraffaAppRunner as one runtime + UI stack', (
    tester,
  ) async {
    ZfaContainer? seenContainer;
    late ZfaContainer expected;

    await tester.pumpWidget(
      ZuraffaAppRunner(
        bootstrap: () => ZuraffaBootstrap.run(
          descriptors: const <ZorphyEntityDescriptor>[],
          persistence: const ZfaPersistenceDescriptor.inMemory(),
        ),
        loading: (_) => const SizedBox(),
        builder: (context, bootstrap) {
          expected = bootstrap.container;
          return ZuraffaApp(
            runtime: expected,
            home: Builder(
              builder: (context) {
                seenContainer = ZfaScope.maybeOf<ZfaContainer>(context);
                return const SizedBox();
              },
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(seenContainer, same(expected));
  });
}
