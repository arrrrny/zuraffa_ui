// Shared fixtures for the slice-preview tests (ZUI-021).
//
// Documents are built through the typed AST and encoded with `toWire`, so the
// fixtures are real versioned documents, not hand-written JSON that could
// drift from the schema.

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_spec.dart';

/// The document asset path for a route slug.
String documentPath(String slug) => 'fixtures/$slug.ui.json';

/// The schema asset path shared by the fixture routes.
const String schemaPath = 'fixtures/ui_screen_document.schema.json';

/// Encodes [root] as a versioned document wire map.
Map<String, Object?> documentWire({
  required String screenId,
  required UiNode root,
  int schemaVersion = 1,
}) => UiScreenDocument.fromTrusted(
  screenId: screenId,
  title: screenId,
  schemaVersion: schemaVersion,
  root: root,
  initialLocalParams: const <String, Object?>{},
).toWire();

/// A simple static document.
Map<String, Object?> simpleDocument(String screenId) => documentWire(
  screenId: screenId,
  root: ZfaColumnNode.fromTrusted(
    contractId: '$screenId.page',
    children: <UiNode>[
      ZfaTextNode.fromTrusted(
        contractId: '$screenId.title',
        text: 'Hello $screenId',
      ),
    ],
  ),
);

/// A document with a button, an async boundary and a native slot.
Map<String, Object?> interactiveDocument(String screenId) => documentWire(
  screenId: screenId,
  root: ZfaColumnNode.fromTrusted(
    contractId: '$screenId.page',
    children: <UiNode>[
      ZfaTextNode.fromTrusted(
        contractId: '$screenId.title',
        text: 'Checkout',
      ),
      AsyncBoundaryUiNode.fromTrusted(
        contractId: '$screenId.items',
        bind: 'domain:/items',
        loadingNode: ZfaTextNode.fromTrusted(
          contractId: '$screenId.loading',
          text: 'loading',
        ),
        errorNode: ZfaTextNode.fromTrusted(
          contractId: '$screenId.error',
          text: 'failed',
        ),
        contentNode: ZfaTextNode.fromTrusted(
          contractId: '$screenId.content',
          text: 'ready',
        ),
      ),
      InteractiveUiNode.fromTrusted(
        contractId: '$screenId.submit',
        enabled: true,
        interactiveType: 'button',
        label: 'Submit',
        onTapIntent: const <String, Object?>{'kind': 'increment', 'by': 1},
      ),
      SlotUiNode.fromTrusted(
        contractId: '$screenId.native_map',
        slotName: 'map.view',
        slotParams: const <String, Object?>{'zoom': 4},
      ),
    ],
  ),
);

/// The two-route spec every fixture test starts from.
SlicePreviewSpec twoRouteSpec({
  String initialRoute = '/checkout/confirmation',
  Set<String> allowedSlots = const <String>{'map.view'},
}) => SlicePreviewSpec(
  sliceId: 'checkout',
  initialRoute: initialRoute,
  routes: const <SlicePreviewRoute>[
    SlicePreviewRoute(
      path: '/checkout/confirmation',
      documentPath: 'fixtures/confirmation.ui.json',
      schemaPath: schemaPath,
    ),
    SlicePreviewRoute(
      path: '/checkout/items',
      documentPath: 'fixtures/items.ui.json',
    ),
  ],
  allowedSlots: allowedSlots,
);

/// The schema the fixture routes reference, in draft 2020-12 shape: the
/// `schemaVersion` bounds live under `properties`, matching
/// `schema/ui_screen_document.schema.json` (#497).
Map<String, Object?> fixtureSchema() => const <String, Object?>{
  r'$id': 'https://zuraffa.dev/ui_screen_document.schema.json',
  'required': <String>['screenId', 'title', 'schemaVersion', 'root'],
  'properties': <String, Object?>{
    'schemaVersion': <String, Object?>{'minimum': 1, 'maximum': 8},
  },
};

/// The assets bundle matching [twoRouteSpec].
SlicePreviewAssets fixtureAssets({
  Map<String, Object?>? confirmation,
  Map<String, Object?>? items,
  Map<String, Object?>? schema,
}) => SlicePreviewAssets(
  documents: <String, Map<String, Object?>>{
    'fixtures/confirmation.ui.json':
        confirmation ?? interactiveDocument('confirmation'),
    'fixtures/items.ui.json': items ?? simpleDocument('items'),
  },
  schemas: <String, Map<String, Object?>>{
    schemaPath: schema ?? fixtureSchema(),
  },
);
