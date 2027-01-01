// UiScreenRenderer.live is a render path of its own: a live document's UiStyle
// must resolve even when the host mounts no ZfaThemeScope (#265).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/zinc.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

UiScreenDocument _styledDocument() => UiScreenDocument.fromTrusted(
  screenId: 'styled.live',
  title: 'Styled',
  schemaVersion: 1,
  initialLocalParams: const <String, Object?>{},
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.column',
    style: const UiStyle.fromTrusted(
      background: 'surface.primary',
      foreground: 'text.primary',
      radius: 8,
      typography: 'text.body',
      spacing: 'space.md',
    ),
    children: const [
      ZfaTextNode.fromTrusted(contractId: 'text.child', text: 'styled'),
    ],
  ),
);

void main() {
  testWidgets('UiScreenRenderer.live mounts a default ZfaThemeScope', (
    tester,
  ) async {
    final theme = ShadThemeData(
      colorScheme: const ShadZincColorScheme.light(),
    );
    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    store.upsert(UiScreenDocument.descriptor, _styledDocument());

    await tester.pumpWidget(
      // No ZfaThemeScope anywhere above the renderer: the live render path
      // mounts its own, derived from this ShadTheme.
      ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 800)),
            child: Overlay(
              initialEntries: <OverlayEntry>[
                OverlayEntry(
                  builder: (context) => UiScreenRenderer.live(
                    screenId: 'styled.live',
                    controller: _TestController(),
                    store: store,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final decorated = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('styled'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = decorated.decoration as BoxDecoration;
    expect(decoration.color, theme.colorScheme.background);
    expect(decoration.borderRadius, BorderRadius.circular(8));

    final padded = tester.widget<Padding>(
      find
          .ancestor(of: find.text('styled'), matching: find.byType(Padding))
          .first,
    );
    expect(padded.padding, const EdgeInsetsDirectional.all(16));

    final textStyle = tester.widget<DefaultTextStyle>(
      find
          .ancestor(
            of: find.text('styled'),
            matching: find.byType(DefaultTextStyle),
          )
          .first,
    );
    expect(textStyle.style.color, theme.colorScheme.foreground);
  });
}
