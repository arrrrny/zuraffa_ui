// A styled node is not silently ignored when the host did not wrap the tree
// in a ZfaThemeScope: UiScreenRenderer and ZuraffaApp mount a default scope
// derived from the ambient ShadTheme (#265).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/slate.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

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

/// One styled screen carrying every presentation channel the scope resolves.
UiScreenDocument _styledScreen() => UiScreenDocument.fromTrusted(
  screenId: 'styled',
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

/// Asserts the style resolved against [theme] reached the rendered widgets.
void _expectStyledApplied(WidgetTester tester, ShadThemeData theme) {
  final decorated = tester.widget<DecoratedBox>(
    find
        .ancestor(of: find.text('styled'), matching: find.byType(DecoratedBox))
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
}

void main() {
  final theme = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadSlateColorScheme.light(),
  );

  testWidgets('UiScreenRenderer mounts a default ZfaThemeScope', (
    tester,
  ) async {
    await tester.pumpWidget(
      ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 800)),
            child: UiScreenRenderer.fromDocument(
              _styledScreen(),
              controller: _TestController(),
              store: ZfaStore(registry: ZfaTypeRegistry()),
            ),
          ),
        ),
      ),
    );

    _expectStyledApplied(tester, theme);
  });

  testWidgets('an ancestor ZfaThemeScope is not shadowed', (tester) async {
    const hostColor = Color(0xFF00FF00);
    await tester.pumpWidget(
      ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 800)),
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(
                theme,
                colorOverrides: const {'surface.primary': hostColor},
              ),
              child: UiScreenRenderer.fromDocument(
                _styledScreen(),
                controller: _TestController(),
                store: ZfaStore(registry: ZfaTypeRegistry()),
              ),
            ),
          ),
        ),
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
    expect((decorated.decoration as BoxDecoration).color, hostColor);
  });

  testWidgets('ZuraffaApp mounts a default ZfaThemeScope', (tester) async {
    late ShadThemeData appTheme;
    await tester.pumpWidget(
      ZuraffaApp(
        home: Builder(
          builder: (context) {
            appTheme = ShadTheme.of(context);
            return UiScreenRenderer.fromDocument(
              _styledScreen(),
              controller: _TestController(),
              store: ZfaStore(registry: ZfaTypeRegistry()),
            );
          },
        ),
      ),
    );
    await tester.pump();

    _expectStyledApplied(tester, appTheme);
  });
}
