/// The v8 dynamic-UI engine surface: the AST, boundary, dispatch, registry
/// and widget layers, in one import.
///
/// `package:zuraffa_ui/zfa.dart` re-exports this library, so a consumer that
/// imports the engine barrel reaches every v8 entry point without a private
/// `package:zuraffa_ui/src/...` import.
///
/// The legacy v7 `uinode` layer is retired (ZUI-33-02, #154): this library is
/// the whole dynamic-UI surface `zfa.dart` re-exports.
library;

// AST
export 'src/ast/ui_node.dart';
export 'src/ast/ui_screen_document.dart';
export 'src/ast/ui_style.dart';
export 'src/ast/ui_theme_tokens.dart';
export 'src/ast/zfa_breakpoint.dart';
// Boundary
export 'src/boundary/ui_boundary_error_card.dart';
export 'src/boundary/ui_screen_boundary_parser.dart';
// Devtools (debug/profile-only X-Ray surface)
export 'src/devtools/zfa_contract_inspector_overlay.dart';
export 'src/devtools/zfa_xray_actions.dart';
export 'src/devtools/zfa_xray_element.dart';
export 'src/devtools/zfa_xray_seam.dart';
export 'src/devtools/zfa_xray_tree.dart';
// Dispatch
export 'src/dispatch/ui_action_dispatcher.dart';
export 'src/dispatch/ui_action_template.dart';
// Migration (v7 -> v8) and document schema versioning
export 'src/migration/ui_schema_version.dart';
export 'src/migration/ui_v8_codemod.dart';
// Registry
export 'src/registry/ui_render_context.dart';
export 'src/registry/zfa_theme_scope.dart';
export 'src/registry/zfa_widget_registry.dart';
// Widgets
export 'src/widgets/async_slot/async_boundary_node_builder.dart';
export 'src/widgets/async_slot/slot_node_builder.dart';
export 'src/widgets/collections/collection_node_builders.dart';
export 'src/widgets/collections/data_table_node_builder.dart';
export 'src/widgets/collections/list_view_node_builder.dart';
export 'src/widgets/display/display_node_builders.dart';
export 'src/widgets/interactive/interactive_node_builders.dart';
export 'src/widgets/layout/layout_node_builders.dart';
export 'src/widgets/layout/responsive_scaffold_builder.dart';
export 'src/widgets/live_ui_screen_renderer.dart'
    show UiScreenLiveIssue, UiScreenLiveIssueKind;
export 'src/widgets/ui_screen_renderer.dart';
