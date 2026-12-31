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
final class CatalogIntent implements ZorphyIntentBase {
  /// Creates an intent; [payload] is the resolved wire map (kind included).
  const CatalogIntent({required this.kind, this.payload = const {}});

  /// The wire intent kind.
  final String kind;

  /// The resolved intent payload, kind included.
  final Map<String, Object?> payload;

  String intentDigest() {
    final keys = payload.keys.toList()..sort();
    return '$kind|${keys.map((key) => '$key=${payload[key]}').join('&')}';
  }

  @override
  String toString() => 'CatalogIntent($kind, $payload)';
}

/// Decodes any catalog intent payload; `kind` is the discriminator.
ZorphyBoundaryResult<ZorphyIntentBase> catalogIntentDecoder(
  Map<String, Object?> payload,
) {
  final kind = payload['kind'];
  if (kind is! String || kind.isEmpty) {
    return BoundaryErr<ZorphyIntentBase>(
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
  return BoundaryOk<ZorphyIntentBase>(
    CatalogIntent(
      kind: kind,
      payload: Map<String, Object?>.unmodifiable(payload),
    ),
  );
}

/// Receives a decoded [CatalogIntent] and the node that triggered it.
typedef CatalogIntentHandler =
    void Function(
      CatalogIntent intent,
      String sourceContractId,
    );

/// The dispatcher-facing controller: hands each decoded intent to [onIntent].
final class CatalogIntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  /// Creates a controller that hands every decoded intent to [onIntent].
  CatalogIntentController({required this.onIntent})
    : _state = ZfaSignal<Object>(Object(), Object());

  /// The host's handler for a decoded catalog intent.
  final CatalogIntentHandler onIntent;

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    if (intent is CatalogIntent) {
      onIntent(intent, '${ctx.metadata['sourceContractId'] ?? ''}');
    }
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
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
