// Universal UiNode.style application.
//
// A style used to reach only the display leaves that read it themselves; the
// registry now wraps every rendered node in ZfaStyledNode. This test proves a
// LAYOUT node's style lands: background, radius, spacing and foreground.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/registry/zfa_styled_node.dart';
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

  group('ZfaStyledNode without a theme scope', () {
    Future<void> pumpBare(WidgetTester tester, UiStyle style) =>
        tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: ZfaStyledNode(style: style, child: const SizedBox()),
          ),
        );

    testWidgets('layout fields apply with only Directionality', (tester) async {
      await pumpBare(
        tester,
        const UiStyle.fromTrusted(
          width: 120,
          height: 40,
          maxWidth: 200,
          margin: 8,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == 120 && widget.height == 40,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox && widget.constraints.maxWidth == 200,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsetsDirectional.all(8),
        ),
        findsOneWidget,
      );
    });

    testWidgets('negative lengths are clamped instead of asserting', (
      tester,
    ) async {
      await pumpBare(
        tester,
        const UiStyle.fromTrusted(
          width: -1,
          height: -2,
          maxWidth: -3,
          margin: -4,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ConstrainedBox), findsNothing);
      expect(find.byType(Padding), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width == null &&
              widget.height == null,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a breakpoint override applies without a theme scope', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            // Compact: a 420dp window.
            data: MediaQueryData(size: Size(420, 800)),
            child: ZfaStyledNode(
              style: UiStyle.fromTrusted(
                width: 120,
                breakpoints: UiBreakpointStyles.fromTrusted(
                  compact: UiStyle.fromTrusted(width: 50),
                ),
              ),
              child: SizedBox(),
            ),
          ),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.width == 50,
        ),
        findsOneWidget,
      );
    });
  });

  group('ZfaStyledNode text scaling (issue 471)', () {
    testWidgets('renders at baseFontSize * 2, not baseFontSize * 4', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(900, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(theme),
              child: const ZfaStyledNode(
                style: UiStyle.fromTrusted(
                  typography: 'text.headline',
                ),
                child: Text('hi'),
              ),
            ),
          ),
        ),
      );

      final baseFontSize = theme.textTheme.h1.fontSize!;
      final paragraph =
          find.text('hi').evaluate().single.renderObject! as RenderParagraph;
      final effective = paragraph.textScaler.scale(
        paragraph.text.style!.fontSize!,
      );
      expect(effective, baseFontSize * 2);
    });
  });
}
