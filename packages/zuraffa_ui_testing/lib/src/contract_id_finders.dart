// The deterministic `contractId` finders and `WidgetTester` interactions
// (ZUI-016).
//
// Every helper addresses a rendered `UiNode` by its stable `contractId` (the
// `ZfaContractMarker` identity), never by its text, its widget type or a
// `dynamic` property map. A builder may change the Flutter widget it chooses
// without breaking a test written against these helpers.
//
// The interaction and assertion helpers emit a [ContractReceipt] each, so
// coverage is proof of an actual interaction, not of a finder that happened to
// resolve.
// The testing surface only runs inside a test. It is exported from the
// consumer entrypoint `package:zuraffa_ui_testing/contract_id.dart`; the
// package depends on `flutter_test` for it and is consumed dev-only.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

import 'package:zuraffa_ui_testing/src/test_contract_id_runner.dart';

/// Finds rendered nodes by their stable contract identity.
extension ContractIdFinders on CommonFinders {
  /// Finds the single node marked with [contractId].
  ///
  /// The marker is the test-facing identity the registry wraps every rendered
  /// node in, so this finder survives a builder swapping its concrete widget.
  Finder byContractId(String contractId) => byWidgetPredicate(
    (widget) => widget is ZfaContractMarker && widget.contractId == contractId,
    description: 'contract id "$contractId"',
  );

  /// Resolves the one rendered node marked with [contractId].
  ///
  /// Fails with a [TestFailure] that names [contractId] and the number of
  /// nodes actually matched when the id is missing or duplicated, instead of
  /// the raw `StateError` a bare `.single` throws.
  Element contractElement(String contractId) =>
      _singleMarkerElement(byContractId(contractId), contractId);
}

/// The single element [marker] resolves, or a [TestFailure] naming
/// [contractId].
Element _singleMarkerElement(Finder marker, String contractId) {
  final elements = marker.evaluate();
  if (elements.length != 1) {
    throw TestFailure(
      'contract id "$contractId" resolved to ${elements.length} widgets; '
      'expected exactly one',
    );
  }
  return elements.single;
}

/// Drives a rendered screen and asserts on it through contract ids.
extension ContractIdWidgetTester on WidgetTester {
  /// Pumps [screen] through the v8 renderer.
  ///
  /// The renderer installs no ambient widgets, so this mounts the
  /// [Directionality], a default [MediaQuery], a [ShadTheme] (the engine
  /// components require one), a [ZfaThemeScope] (so a node's `UiStyle`
  /// resolves instead of being silently ignored) and an [Overlay] (editable
  /// fields require one) a widget test needs.
  Future<void> pumpUiScreen(
    UiScreenDocument screen, {
    required ZfaController<Object, ZorphyIntentBase, Object> controller,
    required ZfaStore store,
    ZfaWidgetRegistry? registry,
    ZfaBindingResolver? resolver,
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    ShadThemeData? theme,
    TextDirection textDirection = TextDirection.ltr,
    MediaQueryData? mediaQuery,
  }) {
    final themeData = theme ?? ShadThemeData();
    return pumpWidget(
      Directionality(
        textDirection: textDirection,
        child: MediaQuery(
          data: mediaQuery ?? const MediaQueryData(),
          child: ShadTheme(
            data: themeData,
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(themeData),
              child: Overlay(
                initialEntries: <OverlayEntry>[
                  OverlayEntry(
                    builder: (context) => UiScreenRenderer.fromDocument(
                      screen,
                      controller: controller,
                      store: store,
                      registry: registry,
                      resolver: resolver,
                      uiState: uiState,
                      actions: actions,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Taps the node marked with [contractId].
  ///
  /// The finder is [Finder.hitTestable], so a node that is off-screen, covered
  /// or zero-sized resolves to nothing and the tap throws: a `passed` receipt
  /// is only emitted for a tap that actually reached the widget.
  Future<void> tapContract(
    String contractId, {
    bool warnIfMissed = true,
  }) async {
    final finder = find.byContractId(contractId).hitTestable();
    try {
      await tap(finder, warnIfMissed: warnIfMissed);
      _emit(contractId, ContractReceipt.roleTap);
    } on Object catch (error, stackTrace) {
      _emit(
        contractId,
        ContractReceipt.roleTap,
        status: ContractReceipt.statusFailed,
        detail: error.toString(),
      );
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Enters [text] into the editable field marked with [contractId].
  Future<void> enterContractText(String contractId, String text) async {
    final finder = find.byContractId(contractId);
    try {
      await enterText(finder, text);
      _emit(contractId, ContractReceipt.roleEnterText);
    } on Object catch (error, stackTrace) {
      _emit(
        contractId,
        ContractReceipt.roleEnterText,
        status: ContractReceipt.statusFailed,
        detail: error.toString(),
      );
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Asserts that the node marked with [contractId] renders [text].
  ///
  /// Both plain text widgets and editable field contents are considered, so
  /// the same assertion reads a label and an input value.
  void expectContractText(String contractId, String text) {
    final marker = find.byContractId(contractId);
    try {
      expect(
        marker,
        findsOneWidget,
        reason: 'contract id "$contractId" is not rendered',
      );
      final rendered = _textsUnder(contractId, marker);
      expect(
        rendered,
        contains(text),
        reason: 'contract id "$contractId" renders $rendered, not "$text"',
      );
      _emit(contractId, ContractReceipt.roleExpectText, detail: text);
    } on Object catch (error, stackTrace) {
      _emit(
        contractId,
        ContractReceipt.roleExpectText,
        status: ContractReceipt.statusFailed,
        detail: error.toString(),
      );
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Asserts that the node marked with [contractId] is rendered and visible.
  ///
  /// Visible means laid out on screen: the marker resolves (the finder skips
  /// offstage subtrees) and its render object has a non-empty size.
  void expectContractVisible(String contractId) {
    final marker = find.byContractId(contractId);
    try {
      expect(
        marker,
        findsOneWidget,
        reason: 'contract id "$contractId" is not rendered',
      );
      final renderObject = _singleMarkerElement(
        marker,
        contractId,
      ).renderObject;
      expect(
        renderObject,
        isA<RenderBox>(),
        reason: 'contract id "$contractId" has no render box',
      );
      final box = renderObject! as RenderBox;
      expect(
        box.hasSize && !box.size.isEmpty,
        isTrue,
        reason: 'contract id "$contractId" is rendered but has no size',
      );
      _emit(contractId, ContractReceipt.roleExpectVisible);
    } on Object catch (error, stackTrace) {
      _emit(
        contractId,
        ContractReceipt.roleExpectVisible,
        status: ContractReceipt.statusFailed,
        detail: error.toString(),
      );
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  List<String> _textsUnder(String contractId, Finder marker) {
    final owner = _singleMarkerElement(marker, contractId);

    // The nearest marker ancestor decides ownership: a text inside a nested
    // child contract belongs to that child, never to [owner], so a parent
    // contract cannot be satisfied by text a descendant rendered.
    bool ownedByMarker(Element element) {
      var owned = false;
      element.visitAncestorElements((ancestor) {
        if (ancestor == owner) {
          owned = true;
          return false;
        }
        return ancestor.widget is! ZfaContractMarker;
      });
      return owned;
    }

    final texts = <String>[
      for (final element
          in find
              .descendant(of: marker, matching: find.byType(Text))
              .evaluate())
        if (ownedByMarker(element))
          if (element.widget case final Text text)
            text.data ?? text.textSpan?.toPlainText() ?? '',
      for (final element
          in find
              .descendant(of: marker, matching: find.byType(EditableText))
              .evaluate())
        if (ownedByMarker(element))
          if (element.widget case final EditableText editable)
            editable.controller.text,
    ];
    return texts;
  }

  void _emit(
    String contractId,
    String role, {
    String status = ContractReceipt.statusPassed,
    String? detail,
  }) {
    emitContractReceipt(
      ContractReceipt(
        contractId: contractId,
        role: role,
        status: status,
        detail: detail,
      ),
    );
  }
}
