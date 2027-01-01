// The contract-id harness mounts the ambient widgets a widget test needs; a
// ZfaThemeScope is one of them, so a styled document resolves without the
// test wrapping it by hand (#265).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/zinc.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';
import '../../packages/zuraffa_ui_testing/test/contract_id_finders.dart';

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

void main() {
  testWidgets('pumpUiScreen mounts a default ZfaThemeScope', (tester) async {
    // Zinc is not the default slate theme, so the assertion below cannot be
    // satisfied by ZfaThemeTokens.defaultTokens.
    final theme = ShadThemeData(
      colorScheme: const ShadZincColorScheme.light(),
    );
    await tester.pumpUiScreen(
      _styledScreen(),
      controller: _TestController(),
      store: ZfaStore(registry: ZfaTypeRegistry()),
      theme: theme,
    );

    // The renderer's own fallback scope sits BELOW UiScreenRenderer, so the
    // nearest ZfaThemeScope ancestor is the one pumpUiScreen mounted. Removing
    // the harness scope leaves no ancestor and fails here.
    final harnessScope = tester.widget<ZfaThemeScope>(
      find
          .ancestor(
            of: find.byType(UiScreenRenderer),
            matching: find.byType(ZfaThemeScope),
          )
          .first,
    );
    expect(harnessScope.tokens, ZfaThemeTokens.fromThemeData(theme));
    expect(harnessScope.tokens, isNot(ZfaThemeTokens.defaultTokens));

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
