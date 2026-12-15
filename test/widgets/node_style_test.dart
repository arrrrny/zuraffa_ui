// Universal UiNode.style application.
//
// A style used to reach only the display leaves that read it themselves; the
// registry now wraps every rendered node in ZfaStyledNode. This test proves a
// LAYOUT node's style lands: background, radius, spacing and foreground.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/slate.dart';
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

void main() {
  final theme = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadSlateColorScheme.light(),
  );

  Future<void> pumpStyled(WidgetTester tester, UiNode root) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 800)),
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(theme),
              child: UiScreenRenderer.fromDocument(
                UiScreenDocument.fromTrusted(
                  screenId: 'styled',
                  title: 'Styled',
                  schemaVersion: 1,
                  root: root,
                  initialLocalParams: const <String, Object?>{},
                ),
                controller: _TestController(),
                store: ZfaStore(registry: ZfaTypeRegistry()),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a layout node applies background, radius, spacing and color', (
    tester,
  ) async {
    await pumpStyled(
      tester,
      ZfaColumnNode.fromTrusted(
        contractId: 'layout.column',
        style: const UiStyle.fromTrusted(
          background: 'surface.primary',
          foreground: 'text.primary',
          radius: 8,
          spacing: 'space.md',
        ),
        children: const [
          ZfaTextNode.fromTrusted(contractId: 'text.child', text: 'styled'),
        ],
      ),
    );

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

  testWidgets('a node without a style is unchanged', (tester) async {
    await pumpStyled(
      tester,
      ZfaColumnNode.fromTrusted(
        contractId: 'layout.column',
        children: const [
          ZfaTextNode.fromTrusted(contractId: 'text.child', text: 'plain'),
        ],
      ),
    );

    expect(find.text('plain'), findsOneWidget);
    expect(
      find.ancestor(of: find.text('plain'), matching: find.byType(Padding)),
      findsNothing,
    );
  });
}
