// Regression for #511: ZfaStyledNode._decorate fed a negative or non-finite
// wire radius straight into BorderRadius.circular, corrupting border rendering
// / asserting in Flutter. The width/height/maxWidth/margin clamps above it did
// not cover radius. Every negative or non-finite radius must be clamped to
// unset (null); zero and positive radii still apply.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/registry/zfa_styled_node.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/slate.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

Future<void> pumpStyled(WidgetTester tester, UiStyle style) async {
  final theme = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadSlateColorScheme.light(),
  );
  await tester.pumpWidget(
    ShadTheme(
      data: theme,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaThemeScope(
          tokens: ZfaThemeTokens.fromThemeData(theme),
          child: ZfaStyledNode(style: style, child: const Text('styled')),
        ),
      ),
    ),
  );
}

BoxDecoration decorationOf(WidgetTester tester) {
  final decorated = tester.widget<DecoratedBox>(
    find
        .ancestor(
          of: find.text('styled'),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return decorated.decoration as BoxDecoration;
}

void main() {
  testWidgets(
    'styled_node: a negative wire radius is clamped, not passed to BorderRadius.circular',
    (tester) async {
      await pumpStyled(
        tester,
        const UiStyle.fromTrusted(
          background: 'surface.primary',
          radius: -5,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(decorationOf(tester).borderRadius, isNull);
    },
  );

  testWidgets('styled_node: a NaN wire radius is clamped', (tester) async {
    await pumpStyled(
      tester,
      const UiStyle.fromTrusted(
        background: 'surface.primary',
        radius: double.nan,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(decorationOf(tester).borderRadius, isNull);
  });

  testWidgets('styled_node: an infinite wire radius is clamped', (
    tester,
  ) async {
    await pumpStyled(
      tester,
      const UiStyle.fromTrusted(
        background: 'surface.primary',
        radius: double.infinity,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(decorationOf(tester).borderRadius, isNull);
  });

  testWidgets('styled_node: a positive radius still applies', (tester) async {
    await pumpStyled(
      tester,
      const UiStyle.fromTrusted(
        background: 'surface.primary',
        radius: 8,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(decorationOf(tester).borderRadius, BorderRadius.circular(8));
  });

  testWidgets('styled_node: a zero radius still applies as BorderRadius.zero', (
    tester,
  ) async {
    await pumpStyled(
      tester,
      const UiStyle.fromTrusted(
        background: 'surface.primary',
        radius: 0,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(decorationOf(tester).borderRadius, BorderRadius.circular(0));
  });

  testWidgets(
    'styled_node: a style with background but no radius leaves it unset',
    (
      tester,
    ) async {
      await pumpStyled(
        tester,
        const UiStyle.fromTrusted(background: 'surface.primary'),
      );
      expect(tester.takeException(), isNull);
      expect(decorationOf(tester).borderRadius, isNull);
    },
  );
}
