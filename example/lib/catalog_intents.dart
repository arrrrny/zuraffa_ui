// The catalog's intent pipeline: the wire intents its document advertises,
// the decoder that turns them into typed commands, and the controller the
// renderer's UiActionDispatcher drives.
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/zfa.dart';

/// Every intent kind the showcase document wires.
const Set<String> catalogIntentKinds = <String>{
  'reload_products',
  'sort_products',
  'select_product',
  'save_draft',
  'apply_filters',
};

/// A decoded catalog command: the wire `kind` plus its interpolated payload.
final class CatalogIntent implements ZfaIntent {
  /// Creates an intent; [payload] is the resolved wire map (kind included).
  const CatalogIntent({required this.kind, this.payload = const {}});

  @override
  final String kind;

  /// The resolved intent payload, kind included.
  final Map<String, Object?> payload;

  @override
  String intentDigest() {
    final keys = payload.keys.toList()..sort();
    return '$kind|${keys.map((key) => '$key=${payload[key]}').join('&')}';
  }

  @override
  String toString() => 'CatalogIntent($kind, $payload)';
}

/// Decodes any catalog intent payload; `kind` is the discriminator.
ZorphyBoundaryResult<ZfaIntent> catalogIntentDecoder(
  Map<String, Object?> payload,
) {
  final kind = payload['kind'];
  if (kind is! String || kind.isEmpty) {
    return BoundaryErr<ZfaIntent>(
      targetType: 'CatalogIntent',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'non-empty String',
          actual: '$kind',
        ),
      ],
    );
  }
  return BoundaryOk<ZfaIntent>(
    CatalogIntent(
      kind: kind,
      payload: Map<String, Object?>.unmodifiable(payload),
    ),
  );
}

/// Receives a decoded [CatalogIntent] and the node that triggered it.
typedef CatalogIntentHandler =
    void Function(CatalogIntent intent, String sourceContractId);

/// The dispatcher-facing controller: executes each intent once at a time.
final class CatalogIntentController implements ZfaIntentController {
  /// Creates a controller that hands every decoded intent to [onIntent].
  CatalogIntentController({required this.onIntent});

  /// The host's handler for a decoded catalog intent.
  final CatalogIntentHandler onIntent;

  final Set<String> _inFlight = <String>{};

  @override
  Set<String> get inFlightIntentDigests => Set<String>.unmodifiable(_inFlight);

  @override
  Future<void> dispatch(
    ZfaIntent intent, {
    required String sourceContractId,
  }) async {
    final digest = intent.intentDigest();
    if (!_inFlight.add(digest)) return;
    try {
      if (intent is CatalogIntent) onIntent(intent, sourceContractId);
    } finally {
      _inFlight.remove(digest);
    }
  }
}

/// The action dispatcher for the catalog document, decoding every wired kind.
UiActionDispatcher catalogActionDispatcher({
  required CatalogIntentHandler onIntent,
}) {
  return UiActionDispatcher(
    codecs: ZfaIntentCodecRegistry(
      decoders: <String, ZfaIntentDecoder>{
        for (final kind in catalogIntentKinds) kind: catalogIntentDecoder,
      },
    ),
    controller: CatalogIntentController(onIntent: onIntent),
  );
}

/// The renderer controller: the catalog dispatches its intents elsewhere.
final class CatalogController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  /// Creates a controller whose signal is scoped to [owner].
  CatalogController({required Object owner})
    : _state = ZfaSignal<Object>(owner, Object());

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
