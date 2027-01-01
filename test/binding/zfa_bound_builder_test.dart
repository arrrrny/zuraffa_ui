// #510: ZfaBoundBuilder renders stale data after deactivate()/activate()
// reparenting.
//
// Mechanism: `deactivate()` detaches the binding listener but does not record
// the bound value; `activate()` re-attaches the listener without checking
// whether the value mutated while detached, so a reactivated element keeps
// serving its last-built (stale) value.
//
// The public GlobalKey reparent path is masked by the framework in this Flutter
// version — a moved element is rebuilt or remounted, so the stale window never
// surfaces through a widget test's element lifecycle. The regression below
// drives the State's real `deactivate()` / `activate()` with a real binding
// and mutates the binding between them: that is the exact mechanism the issue
// reports, and it is observable only by driving the lifecycle directly. It
// fails on the unfixed tree (stale value, no rebuild) and passes once the fix
// rebuilds on a value change while detached.
//
// `State.deactivate()`/`activate()` are @protected, but this test intentionally
// drives the protected lifecycle directly (the framework's reparent path masks
// the defect), so the protected-member warning is suppressed file-wide.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';

// The test intentionally drives the protected State lifecycle directly (the
// framework's reparent path masks the defect), so the warning is suppressed.
// ignore_for_file: invalid_use_of_protected_member

class _Harness extends StatefulWidget {
  const _Harness({required this.source, required this.boundKey, super.key});

  final ZfaSignal<Map<String, Object?>> source;
  final GlobalKey boundKey;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late final ZfaBindingResolver _resolver;
  late final ZfaBoundBuilder _builder;
  int rebuilds = 0;

  @override
  void initState() {
    super.initState();
    _resolver = ZfaBindingResolver(
      owner: this,
      localParams: () => widget.source.value,
    );
    _builder = ZfaBoundBuilder(
      key: widget.boundKey,
      binding: 'local:/title',
      resolver: _resolver,
      builder: (context, value) {
        rebuilds++;
        return Text('$value');
      },
    );
  }

  @override
  Widget build(BuildContext context) => _builder;
}

void main() {
  group('ZfaBoundBuilder deactivate/activate with a changed value (#510)', () {
    testWidgets('rebuilds when the binding changed while the element was '
        'detached', (tester) async {
      final source = ZfaSignal<Map<String, Object?>>(
        Object(),
        <String, Object?>{'title': 'v0'},
      );
      final harnessKey = GlobalKey<_HarnessState>();
      final boundKey = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: _Harness(
            key: harnessKey,
            source: source,
            boundKey: boundKey,
          ),
        ),
      );
      expect(find.text('v0'), findsOneWidget);
      final harness = harnessKey.currentState!;
      final bound = boundKey.currentState!;
      final before = harness.rebuilds;

      // Deactivate the element for real: the listener detaches.
      bound.deactivate();

      // Mutate while detached: the detached listener must not fire, so nothing
      // schedules a rebuild.
      source.value = <String, Object?>{'title': 'v1'};

      // Re-activate the same element: the re-attached listener must notice the
      // value changed while detached and rebuild.
      bound.activate();
      await tester.pump();

      expect(
        find.text('v1'),
        findsOneWidget,
        reason:
            'activate() must rebuild when the binding changed while '
            'detached, not serve the stale pre-detach value',
      );
      expect(
        harness.rebuilds,
        greaterThan(before),
        reason:
            'a value change while detached must trigger one rebuild on '
            're-activation',
      );
    });

    testWidgets('does not rebuild when the binding value is unchanged', (
      tester,
    ) async {
      final source = ZfaSignal<Map<String, Object?>>(
        Object(),
        <String, Object?>{'title': 'v0'},
      );
      final harnessKey = GlobalKey<_HarnessState>();
      final boundKey = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: _Harness(
            key: harnessKey,
            source: source,
            boundKey: boundKey,
          ),
        ),
      );
      expect(find.text('v0'), findsOneWidget);
      final harness = harnessKey.currentState!;
      final bound = boundKey.currentState!;
      final before = harness.rebuilds;

      bound.deactivate();
      // No mutation: the value is unchanged, so reactivation must not rebuild.
      bound.activate();
      await tester.pump();

      expect(
        harness.rebuilds,
        before,
        reason: 're-activation with an unchanged value must not rebuild',
      );
      expect(find.text('v0'), findsOneWidget);
    });
  });
}
