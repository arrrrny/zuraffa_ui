/// The public slice-preview surface (ZUI-021): the UI-side adapter that a
/// composed v8 feature slice's `zfa slice run`/`zfa slice verify` lifecycle
/// consumes.
///
/// ```dart
/// import 'package:zuraffa_ui/slice_preview.dart';
///
/// final spec = SlicePreviewSpec(
///   sliceId: 'checkout',
///   initialRoute: '/checkout/confirmation',
///   routes: const [
///     SlicePreviewRoute(
///       path: '/checkout/confirmation',
///       documentPath: 'checkout/confirmation.ui.json',
///       schemaPath: 'ui_screen_document.schema.json',
///     ),
///   ],
/// );
/// final resolution = const SlicePreviewResolver().resolve(spec, assets);
/// ```
///
/// The contract-id verifier (`SlicePreviewVerifier`) lives in
/// `package:zuraffa_ui_testing/zuraffa_ui_testing.dart`, next to the ZUI-016
/// harness it drives, because it runs inside `flutter_test`.
library;

export 'src/slice_preview/slice_preview_diagnostic.dart';
export 'src/slice_preview/slice_preview_host.dart';
export 'src/slice_preview/slice_preview_receipt.dart';
export 'src/slice_preview/slice_preview_resolver.dart';
export 'src/slice_preview/slice_preview_scenario.dart';
export 'src/slice_preview/slice_preview_spec.dart';
export 'src/slice_preview/stable_digest.dart';
