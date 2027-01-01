/// The v8 document/node/patch wire API, in one public import (#167).
///
/// A consumer that builds, validates, patches or projects a
/// `UiScreenDocument` imports this library and never reaches into
/// `package:zuraffa_ui/src/...`:
///
/// ```dart
/// import 'package:zuraffa_ui/ast.dart';
///
/// final document = UiScreenDocument.fromWire(wire).getOrThrow();
/// final frame = UiScreenPatchFrame.fromWire(patchWire).getOrThrow();
/// final patched = frame.apply(document);
/// ```
///
/// This is the pure-Dart surface (#199): its whole import/export closure is
/// free of the Flutter SDK, so a consumer with no Flutter in its dependency
/// graph can `dart test` against it. The Flutter-bound theme-token resolution
/// (`ZfaThemeTokens`, `ZfaResolvedStyle`, `UiColorToken`, …) is exported by
/// `zfa.dart` and `dynamic_ui.dart` instead, never from here.
///
/// ## Ownership of the shared helpers
///
/// The generic primitives live in `package:zuraffa_ast` and are re-exported
/// here; domain projections stay in the app:
///
/// * **Binding URIs** — `ZfaBindingUri` (`package:zuraffa_ast`, re-exported
///   here) owns the grammar (`store:`, `store-query:`, `ui:`, `domain:`), the
///   strict parser and the typed variants. A host's typed lenses stay
///   host-side: `ZfaUiStateBinder` (not exported here) is the seam that binds
///   a pointer to a lens.
/// * **Contract ids** — `ContractId` owns the dotted identity and the
///   encoded-segment builder. The node vocabulary keeps `contractId` as the
///   wire `String` field, so the AST stays codec-generated; an app that wants
///   a typed id parses it at its own boundary.
/// * **Intent templates** — two forms, both from `package:zuraffa_ast`:
///   `IntentTemplate` (the typed `{intent, …args}` wire map) and
///   `UiActionTemplate` (the `${…}`-interpolating form the dispatcher
///   resolves).
/// * **Localization keys** — `LocalizationKey` and `LocalizationCatalog`
///   own the key and the `{name}`-placeholder resolver. A catalog's actual
///   strings are app content and stay in the app.
/// * **Projection guard** — `ProjectionGuard` and `ProjectionViolation` own
///   the sanitize-and-audit gate; the attribute allowlist is passed in.
/// * **Wire violations** — `WireViolation` and `WireResult` are the public
///   vocabulary. The generated codecs still report zorphy's `FieldViolation`
///   at the boundary; a projection that wants the public shape converts it.
/// * **Patches** — `UiScreenPatchFrame` is the contract-addressed leaf patch
///   (decode, validate, apply); `UiScreenLivePatchFrame` wraps a generated
///   `UiScreenDocumentPatch` with the live-protocol revision.
library;

// The canonical traversal helper and the machine-readable JSON-schema
// vocabularies live in `package:zuraffa_ast` (#494) and are re-exported here
// so `package:zuraffa_ui/ast.dart` matches `package:zuraffa_ast/zuraffa_ast.dart`.
export 'package:zuraffa_ast/src/ast/ui_node_traversal.dart';
export 'package:zuraffa_ast/src/schema/ui_screen_json_schema.dart';

// AST
export 'src/ast/ui_contract_id.dart';
export 'src/ast/ui_contract_patch_frame.dart';
export 'src/ast/ui_intent_template.dart';
export 'src/ast/ui_localization.dart';
export 'src/ast/ui_node.dart';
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
