/// The v8 document/node/patch wire API, in one pure-Dart import (#194).
///
/// Import this library instead of `package:zuraffa_ui/ast.dart` when the
/// consumer has no Flutter SDK in its dependency graph:
///
/// ```dart
/// import 'package:zuraffa_ast/zuraffa_ast.dart';
///
/// final document = UiScreenDocument.fromWire(wire).getOrThrow();
/// final frame = UiScreenPatchFrame.fromWire(patchWire).getOrThrow();
/// final patched = frame.apply(document);
/// ```
///
/// `zuraffa_ui` re-exports every member through its own `ast.dart`, so the
/// types are identical on both paths; the Flutter-bound theme tokens
/// (`ZfaThemeTokens`, `ZfaResolvedStyle`) stay in `zuraffa_ui`.
library;

export 'src/ast/ui_contract_id.dart';
export 'src/ast/ui_contract_patch_frame.dart';
export 'src/ast/ui_intent_template.dart';
export 'src/ast/ui_localization.dart';
export 'src/ast/ui_node.dart';
export 'src/ast/ui_node_traversal.dart';
export 'src/ast/ui_projection_guard.dart';
export 'src/ast/ui_screen_document.dart';
export 'src/ast/ui_screen_live_patch_frame.dart';
export 'src/ast/ui_style.dart';
export 'src/ast/ui_wire_result.dart';
export 'src/ast/zfa_breakpoint.dart';
// The binding grammar.
export 'src/binding/zfa_binding_uri.dart';
// Validation at the trust boundary.
export 'src/boundary/ui_screen_boundary_parser.dart';
// The interpolating intent template.
export 'src/dispatch/ui_action_template.dart';
// Schema versioning.
export 'src/migration/ui_schema_version.dart';
// The machine-readable vocabulary an agent tool prompt can carry.
export 'src/schema/ui_screen_json_schema.dart';
