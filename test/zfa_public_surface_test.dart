// Public-surface guard for the v8 engine (issue #126).
//
// This file may import ONLY `package:zuraffa_ui/zfa.dart` (plus the test
// package): every name below must be reachable without a private `src/`
// import. Removing one export from the barrel breaks this test at compile
// time, which is exactly the regression it exists to catch.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  test('zfa.dart exports every v8 engine entry point', () {
    // AST (src/ast).
    final astTypes = <Type>[
      UiNode,
      LayoutUiNode,
      ZfaColumnNode,
      ZfaRowNode,
      ZfaStackNode,
      ZfaGridNode,
      ZfaCardNode,
      ZfaScrollNode,
      ZfaResponsiveScaffoldNode,
      DisplayUiNode,
      ZfaTextNode,
      ZfaBadgeNode,
      ZfaImageNode,
      ZfaPriceTagNode,
      ZfaIconNode,
      ZfaProgressNode,
      InteractiveUiNode,
      CollectionUiNode,
      SlotUiNode,
      AsyncBoundaryUiNode,
      UiStyle,
      UiBreakpointStyles,
      UiScreenDocument,
      UiScreenDocumentPatch,
      UiColorToken,
      UiTypographyToken,
      UiSpacing,
      ZfaBreakpoint,
      ZfaThemeTokens,
      ZfaContrast,
      ZfaResolvedStyle,
    ];

    // Boundary (src/boundary).
    final boundaryTypes = <Type>[
      UiScreenBoundaryParser,
      UiBoundaryErrorCard,
    ];

    // Dispatch (src/dispatch).
    final dispatchTypes = <Type>[
      UiActionDispatcher,
      UiActionOutcome,
      UiActionDispatched,
      UiActionBlockedInFlight,
      UiActionRejected,
      UiActionTemplate,
      UiActionContext,
      UiActionTemplateResult,
      UiActionTemplateOk,
      UiActionTemplateViolations,
      ZfaIntentCodecRegistry,
    ];

    // Migration (src/migration).
    final migrationTypes = <Type>[
      UiScreenSchemaVersion,
      UiV8Codemod,
      UiMigrationResult,
      UiMigrationDiagnostic,
      UiMigrationDiagnosticKind,
    ];

    // Registry (src/registry).
    final registryTypes = <Type>[
      ZfaWidgetRegistry,
      ZfaSlotDiagnostic,
      ZfaUnknownSlot,
      ZfaUnknownNode,
      UiRenderContext,
      ZfaContractMarker,
      ZfaThemeScope,
    ];

    // Widgets (src/widgets).
    final widgetTypes = <Type>[
      UiScreenRenderer,
      ZfaAsyncBoundaryNode,
      ZfaSlotNode,
      ZfaCollectionRow,
      ZfaRowData,
      ZfaCollectionRows,
      ZfaRowScope,
      ZfaDataTableNode,
      ZfaListViewNode,
      ZfaTextDisplay,
      ZfaBadgeDisplay,
      ZfaImageDisplay,
      ZfaPriceTagDisplay,
      ZfaIconDisplay,
      ZfaProgressDisplay,
      ZfaTemplateText,
      ZfaButtonNode,
      ZfaInputNode,
      ZfaToggleNode,
      ZfaSelectNode,
      ZfaSliderNode,
      ZfaPlaceholderNode,
    ];

    final types = <Type>[
      ...astTypes,
      ...boundaryTypes,
      ...dispatchTypes,
      ...migrationTypes,
      ...registryTypes,
      ...widgetTypes,
    ];
    expect(types.toSet(), hasLength(types.length));

    // Public top-level functions are part of the surface too: a tear-off fails
    // to compile when its declaring library is no longer exported.
    final functions = <Object>[
      redactBoundaryActual,
      intentDigestOf,
      buildResponsiveScaffoldNode,
      isNodeVisible,
      buildLayoutNode,
      buildColumnNode,
      buildRowNode,
      buildStackNode,
      buildGridNode,
      buildCardNode,
      buildScrollNode,
      visibleChildren,
      layoutChildren,
      registerInteractiveNodeBuilders,
      buildInteractiveNode,
      registerDisplayNodeBuilders,
      buildDisplayNode,
      buildListViewNode,
      buildDataTableNode,
      registerCollectionNodeBuilders,
      buildCollectionNode,
      plainCollectionItems,
      registerSlotNodeBuilders,
      buildSlotNode,
      registerAsyncBoundaryNodeBuilders,
      buildAsyncBoundaryNode,
    ];
    expect(functions, hasLength(functions.length));

    // Extensions are only nameable through a member call.
    expect(const UiSpacing.fromTrusted().step('md'), isNull);
    expect(
      const UiBreakpointStyles.fromTrusted().forBreakpoint(
        ZfaBreakpoint.compact,
      ),
      isNull,
    );
    expect(
      const UiStyle.fromTrusted().forBreakpoint(ZfaBreakpoint.compact),
      isA<UiStyle>(),
    );
    const SlotUiNode? slotNode = null;
    expect(slotNode?.stringParam('name'), isNull);

    // Typedefs are only nameable as types.
    ZfaIntentDecoder? intentDecoder;
    ZfaNodeBuilder<UiNode>? nodeBuilder;
    ZfaSlotBuilder? slotBuilder;
    expect(
      <Object?>[intentDecoder, nodeBuilder, slotBuilder],
      everyElement(isNull),
    );
  });
}
