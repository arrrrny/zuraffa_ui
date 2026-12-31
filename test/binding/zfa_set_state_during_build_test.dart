// Regression for arrrrny/zuraffa_ui#508: a reactive write that lands during a
// build must not run a synchronous `setState` — Flutter rejects
// "setState() or markNeedsBuild() called during build" when the rebuild
// target is outside the current build root. The fix defers the rebuild to a
// post-frame callback when `SchedulerPhase.persistentCallbacks` is active.
//
// Topology: a real `ZfaBoundBuilder` (one of the four widgets in the issue)
// is the rebuild target; a descendant writer narrow-rebuilds and writes the
// bound signal during that build, so the builder's setState lands outside the
// build root and the unfixed code throws. After the fix the write is deferred
// and the builder updates on the next frame without throwing.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';

/// Rebuilds itself once [fire] turns true, writing [signal] during that
/// rebuild — placing a reactive write inside the build phase.
class _WriteOnFire extends StatefulWidget {
  const _WriteOnFire({
    required this.signal,
    required this.fire,
    required this.child,
  });

  final ZfaSignal<Object?> signal;
  final ValueNotifier<bool> fire;
  final Widget child;

  @override
  State<_WriteOnFire> createState() => _WriteOnFireState();
}

class _WriteOnFireState extends State<_WriteOnFire> {
  bool _written = false;

  @override
  void initState() {
    super.initState();
    widget.fire.addListener(_onFire);
  }

  void _onFire() {
    if (widget.fire.value) setState(() {}); // rebuild this subtree only
  }

  @override
  void dispose() {
    widget.fire.removeListener(_onFire);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fire.value && !_written) {
      _written = true;
      // A reactive write landing inside the build phase. Unfixed, this notifies
      // the bound builder and its synchronous setState throws (the target is
      // outside this narrow build root). Fixed, it is deferred to a post-frame
      // callback and the builder updates without throwing.
      widget.signal.value = 'changed';
    }
    return widget.child;
  }
}

void main() {
  late Object owner;
  late ZfaDomainState domainState;
  late ZfaStore store;
  late ZfaBindingResolver resolver;

  setUp(() {
    owner = Object();
    domainState = ZfaDomainState();
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    resolver = ZfaBindingResolver(
      owner: owner,
      store: store,
      domainState: domainState,
    );
    resolver.registerType(
      UiScreenDocument.descriptor,
      resolvePath: UiScreenDocument.resolvePath,
    );
  });

  testWidgets(
    'defers a reactive write during a narrow build instead of throwing',
    (tester) async {
      final slice = ZfaSignal<Object?>(owner, 'initial');
      domainState.register('/value', slice);
      final fire = ValueNotifier<bool>(false);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            child: ZfaBoundBuilder(
              binding: 'domain:/value',
              resolver: resolver,
              builder: (context, value) => Column(
                children: [
                  Text('B:$value'),
                  _WriteOnFire(
                    signal: slice,
                    fire: fire,
                    child: const Text('writer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('B:initial'), findsOneWidget);

      // Narrow rebuild of the writer (descendant), writing the bound signal
      // during that build. The bound builder is an ancestor outside the build
      // root: unfixed, its synchronous setState throws; fixed, it defers.
      fire.value = true;
      await tester.pump();
      await tester.pump();
      expect(find.text('B:changed'), findsOneWidget);
    },
  );
}
