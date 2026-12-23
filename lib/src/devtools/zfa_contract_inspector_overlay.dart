/// The debug-only contract inspector overlay (ZUI-015).
///
/// The overlay annotates a rendered [UiNode] tree with its `contractId`
/// badges and lets a developer tap a badge to read the node's binding
/// metadata: the resolved state path, the value's type, the binding revision
/// and a stable digest. Payloads stay hidden unless `includePayloads` is set,
/// and a key that names a secret is redacted even then.
///
/// Everything here is a debug surface: the overlay subtree is built inside an
/// `assert`, which release builds strip together with the entries and payload
/// snapshots it would create. The inspector never reflects over a node: the
/// tree walk switches over the sealed branches, and every field is read
/// through a generated [ZorphyLens] or a typed getter.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_element.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';

/// Key fragments that mark a payload field as a secret.
///
/// Matching is on the normalized key (lowercase, alphanumerics only), so
/// `api_key`, `apiKey` and `API-KEY` all match. Over-redaction is deliberate:
/// a hidden value costs a developer one opt-in flag, a leaked one costs a
/// credential.
const List<String> _sensitiveFragments = <String>[
  'password',
  'passwd',
  'secret',
  'token',
  'apikey',
  'authorization',
  'credential',
  'cookie',
  'session',
  'privatekey',
  'bearer',
];

/// Whether [key] names a secret payload field.
bool _isSensitiveKey(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  return _sensitiveFragments.any(normalized.contains);
}

/// The runtime type name of [value], `Null` included.
String _typeName(Object? value) =>
    value == null ? 'Null' : value.runtimeType.toString();

/// A stable, non-cryptographic digest of [value]'s canonical text.
///
/// FNV-1a is all the inspector needs: two values that render the same metadata
/// line should digest the same, and the digest must never be reversible into
/// the payload it summarizes.
String _digestOf(Object? value) {
  var hash = 0x811c9dc5;
  for (final unit in _canonicalText(value).codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return 'fnv1a32:${hash.toRadixString(16).padLeft(8, '0')}';
}

/// [value] as JSON when it is encodable, else a type-qualified `toString`.
String _canonicalText(Object? value) {
  try {
    return jsonEncode(value);
    // jsonEncode reports any non-encodable value (cycles included) as a
    // JsonUnsupportedObjectError, an Error subclass by design; the fallback
    // is the whole point of this helper, not an error being swallowed.
    // A non-encodable object must degrade to a debug string instead of
    // crashing the inspector; JsonUnsupportedObjectError is an Error.
  } catch (error) {
    if (error is! JsonUnsupportedObjectError) rethrow;
    return '${value.runtimeType}:$value';
  }
}

/// [value] with every secret-named field redacted.
///
/// Without [expose] every leaf is replaced by its type name; with it, leaves
/// survive unchanged except under a secret key.
///
/// [ancestors] holds the containers on the current path, so a cyclic payload
/// is cut at the first back-edge instead of overflowing the stack. Only
/// ancestors are tracked (not every visited container): a shared, acyclic
/// sub-payload still renders in full at each of its positions.
Object? _redacted(
  Object? value, {
  required bool expose,
  Set<Object>? ancestors,
}) {
  if (value is Map) {
    final seen = ancestors ?? Set<Object>.identity();
    if (!seen.add(value)) return '[cyclic]';
    try {
      final out = <String, Object?>{};
      for (final entry in value.entries) {
        final key = '${entry.key}';
        out[key] = _isSensitiveKey(key)
            ? '[redacted]'
            : _redacted(entry.value, expose: expose, ancestors: seen);
      }
      return out;
    } finally {
      seen.remove(value);
    }
  }
  if (value is List) {
    final seen = ancestors ?? Set<Object>.identity();
    if (!seen.add(value)) return '[cyclic]';
    try {
      return <Object?>[
        for (final item in value)
          _redacted(item, expose: expose, ancestors: seen),
      ];
    } finally {
      seen.remove(value);
    }
  }
  return expose ? value : _typeName(value);
}

/// One binding's inspected metadata, never its raw payload by default.
@immutable
final class ZfaInspectorBinding {
  /// Creates a binding inspection.
  const ZfaInspectorBinding({
    required this.uri,
    required this.source,
    required this.path,
    this.valueType,
    this.revision,
    this.digest,
    this.payload,
    this.note,
  });

  /// The binding URI exactly as the node carries it.
  final String uri;

  /// The URI scheme, e.g. `ui` or `store`.
  final String source;

  /// The resolved state path, e.g. `/editDraft/price`.
  final String path;

  /// The bound value's runtime type name, when a value was read.
  final String? valueType;

  /// How many accepted writes the binding has patched, for `ui:` bindings.
  final int? revision;

  /// The digest of the bound value, when a value was read.
  final String? digest;

  /// The redacted payload, only when payload exposure was requested.
  final Object? payload;

  /// Why the value could not be read, when it could not.
  final String? note;
}

/// One intent template's inspected metadata, never its raw payload by
/// default.
@immutable
final class ZfaInspectorIntent {
  /// Creates an intent inspection.
  const ZfaInspectorIntent({
    required this.kind,
    required this.digest,
    required this.fields,
    this.template,
  });

  /// The template's `kind`, when it carries one.
  final String? kind;

  /// The digest of the whole template.
  final String digest;

  /// Each template field's type name, or `[redacted]` for a secret key.
  final Map<String, String> fields;

  /// The redacted template, only when payload exposure was requested.
  final Map<String, Object?>? template;
}

/// The metadata the overlay shows for one [UiNode].
@immutable
final class ZfaContractInspection {
  const ZfaContractInspection._({
    required this.contractId,
    required this.nodeType,
    this.binding,
    this.tapIntent,
  });

  /// Inspects [node], reading bound values through [uiState] and [resolver]
  /// when they are supplied.
  ///
  /// [includePayloads] exposes non-secret payload values; secret-named fields
  /// stay redacted regardless.
  factory ZfaContractInspection.inspect(
    UiNode node, {
    ZfaUiStateBinder? uiState,
    ZfaBindingResolver? resolver,
    bool includePayloads = false,
  }) {
    final bindLens = UiNode.resolvePath(UiNode.bindPointer);
    final rawBinding = bindLens?.get(node);
    final intentLens = UiNode.resolvePath(
      InteractiveUiNode.onTapIntentPointer,
    );
    final rawIntent = intentLens?.get(node);
    return ZfaContractInspection._(
      contractId: node.contractId,
      nodeType: node.runtimeType.toString(),
      binding: rawBinding is String
          ? _inspectBinding(rawBinding, uiState, resolver, includePayloads)
          : null,
      tapIntent: rawIntent is Map<String, Object?>
          ? _inspectIntent(rawIntent, includePayloads)
          : null,
    );
  }

  /// The node's stable component-contract identity.
  final String contractId;

  /// The node's runtime type name.
  final String nodeType;

  /// The node's binding metadata, when it carries a binding.
  final ZfaInspectorBinding? binding;

  /// The node's tap-intent metadata, when it carries one.
  final ZfaInspectorIntent? tapIntent;

  /// The lines the details panel renders.
  List<String> describe() {
    final lines = <String>[
      'contractId: $contractId',
      'node: $nodeType',
    ];
    final binding = this.binding;
    if (binding != null) {
      lines.add('binding: ${binding.uri}');
      lines.add('path: ${binding.path}');
      final valueType = binding.valueType;
      if (valueType != null) lines.add('type: $valueType');
      final revision = binding.revision;
      if (revision != null) lines.add('revision: $revision');
      final digest = binding.digest;
      if (digest != null) lines.add('digest: $digest');
      final payload = binding.payload;
      if (payload != null) lines.add('value: $payload');
      final note = binding.note;
      if (note != null) lines.add('note: $note');
    }
    final intent = tapIntent;
    if (intent != null) {
      final kind = intent.kind;
      if (kind != null) lines.add('intent: $kind');
      lines.add('intent digest: ${intent.digest}');
      final fields = intent.fields.entries
          .map((entry) => '${entry.key}=${entry.value}')
          .join(', ');
      lines.add('intent fields: $fields');
      final template = intent.template;
      if (template != null) lines.add('intent template: $template');
    }
    return lines;
  }

  static ZfaInspectorBinding _inspectBinding(
    String raw,
    ZfaUiStateBinder? uiState,
    ZfaBindingResolver? resolver,
    bool includePayloads,
  ) {
    final uri = ZfaBindingUri.parse(raw);
    final source = _sourceOf(uri);
    final path = _pathOf(uri);
    switch (uri) {
      case ZfaUiBindingUri():
        final binding = uiState?.binding(uri.raw);
        if (binding == null) {
          return ZfaInspectorBinding(
            uri: raw,
            source: source,
            path: path,
            note: 'no ZfaUiStateBinder registration for $path',
          );
        }
        return _signal(
          uri: raw,
          source: source,
          path: path,
          value: binding.value,
          revision: binding.revision,
          includePayloads: includePayloads,
        );
      case ZfaStoreBindingUri() ||
          ZfaStoreQueryBindingUri() ||
          ZfaDomainBindingUri() ||
          ZfaLocalBindingUri():
        final bound = resolver?.bind(raw);
        if (bound == null) {
          return ZfaInspectorBinding(
            uri: raw,
            source: source,
            path: path,
            note: 'no ZfaBindingResolver in scope',
          );
        }
        return _signal(
          uri: raw,
          source: source,
          path: path,
          value: bound.value,
          includePayloads: includePayloads,
          note: bound.diagnostic?.message,
        );
      case ZfaInvalidBindingUri(:final reason):
        return ZfaInspectorBinding(
          uri: raw,
          source: source,
          path: path,
          note: reason,
        );
    }
  }

  static ZfaInspectorBinding _signal({
    required String uri,
    required String source,
    required String path,
    required Object? value,
    int? revision,
    bool includePayloads = false,
    String? note,
  }) => ZfaInspectorBinding(
    uri: uri,
    source: source,
    path: path,
    valueType: _typeName(value),
    revision: revision,
    digest: _digestOf(value),
    payload: includePayloads ? _redacted(value, expose: true) : null,
    note: note,
  );

  static ZfaInspectorIntent _inspectIntent(
    Map<String, Object?> template,
    bool includePayloads,
  ) {
    final kindValue = template['kind'];
    return ZfaInspectorIntent(
      kind: kindValue is String ? kindValue : null,
      digest: _digestOf(template),
      fields: <String, String>{
        for (final entry in template.entries)
          entry.key: _isSensitiveKey(entry.key)
              ? '[redacted]'
              : _typeName(entry.value),
      },
      template: includePayloads
          ? _redacted(template, expose: true)! as Map<String, Object?>
          : null,
    );
  }

  static String _sourceOf(ZfaBindingUri uri) => switch (uri) {
    ZfaUiBindingUri() => 'ui',
    ZfaDomainBindingUri() => 'domain',
    ZfaLocalBindingUri() => 'local',
    ZfaStoreBindingUri() => 'store',
    ZfaStoreQueryBindingUri() => 'store-query',
    ZfaInvalidBindingUri(:final scheme) => scheme.isEmpty ? 'invalid' : scheme,
  };

  static String _pathOf(ZfaBindingUri uri) => switch (uri) {
    ZfaUiBindingUri(:final jsonPointer) => jsonPointer,
    ZfaDomainBindingUri(:final jsonPointer) => jsonPointer,
    ZfaLocalBindingUri(:final jsonPointer) => jsonPointer,
    ZfaStoreBindingUri(
      :final entityType,
      :final principalKey,
      :final jsonPointer,
    ) =>
      '$entityType/$principalKey$jsonPointer',
    ZfaStoreQueryBindingUri(:final entityType, :final where, :final sorts) =>
      _queryPath(entityType, where, sorts),
    ZfaInvalidBindingUri(:final raw) => raw,
  };

  /// The path line of a `store-query:` binding: the entity type plus the
  /// filter and sort text, so two queries over one entity are distinguishable.
  ///
  /// Rendered from the parsed wire maps rather than the raw URI, so the same
  /// query spelled with different percent-encoding reads the same.
  static String _queryPath(
    String entityType,
    Map<String, Object?>? where,
    List<Map<String, Object?>> sorts,
  ) {
    final parts = <String>[
      if (where != null) 'where=${jsonEncode(where)}',
      for (final sort in sorts) 'sort=${jsonEncode(sort)}',
    ];
    return parts.isEmpty ? entityType : '$entityType?${parts.join('&')}';
  }
}

/// A debug-only overlay that annotates a rendered [UiNode] tree with
/// `contractId` badges and a tap-to-inspect metadata panel.
///
/// The overlay is a no-op outside debug builds: its subtree is built inside an
/// `assert`, so a release build renders [child] alone and the compiler can
/// tree-shake every inspection class and payload snapshot. [enabled] turns the
/// overlay off in a debug build as well (widget tests, golden runs).
///
/// ```dart
/// ZfaContractInspectorOverlay(
///   root: document.root,
///   uiState: uiStateBinder,
///   child: UiScreenRenderer.fromDocument(document, …),
/// )
/// ```
class ZfaContractInspectorOverlay extends StatefulWidget {
  /// Creates an inspector overlay around [child] for the tree under [root].
  const ZfaContractInspectorOverlay({
    super.key,
    required this.child,
    required this.root,
    this.enabled = true,
    this.uiState,
    this.resolver,
    this.includePayloads = false,
  });

  /// The key of the inspect-mode toggle.
  static const Key toggleKey = ValueKey<String>('zfa-inspector-toggle');

  /// The key of the details panel.
  static const Key detailsKey = ValueKey<String>('zfa-inspector-details');

  /// Whether this build carries the overlay at all.
  static bool get isEnabledInThisBuild => kDebugMode;

  /// The rendered content the overlay annotates.
  final Widget child;

  /// The node tree [child] was rendered from.
  final UiNode root;

  /// Whether the overlay may appear in this debug build.
  final bool enabled;

  /// The two-way `ui:` lenses bound nodes read through, when the host has one.
  final ZfaUiStateBinder? uiState;

  /// The reactive binding resolver bound nodes read through, when the host
  /// has one.
  final ZfaBindingResolver? resolver;

  /// Whether non-secret payload values are exposed in the details panel.
  final bool includePayloads;

  @override
  State<ZfaContractInspectorOverlay> createState() =>
      _ZfaContractInspectorOverlayState();
}

final class _ZfaContractInspectorOverlayState
    extends State<ZfaContractInspectorOverlay> {
  bool _inspect = true;
  ZfaContractInspection? _selected;

  /// The X-Ray probe this overlay installs while mounted, in debug/profile
  /// builds only. Release builds const-fold the branch away.
  ZfaXrayProbe? _xrayProbe;

  String _xrayLocale = 'und';
  TextDirection? _xrayTextDirection;

  @override
  void initState() {
    super.initState();
    if (!kReleaseMode) {
      _xrayProbe = ZfaXrayProbe(
        surface: ZfaXraySurface.overlay,
        capture: _captureXrayTree,
        actions: ZfaXrayElementActionHandler(() => context as Element),
      );
      ZfaXraySeam.install(_xrayProbe!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kReleaseMode) {
      _xrayLocale =
          Localizations.maybeLocaleOf(context)?.toLanguageTag() ?? 'und';
      _xrayTextDirection = Directionality.maybeOf(context);
    }
  }

  /// Captures the mounted element tree for the X-Ray seam.
  ///
  /// The overlay has no render context of its own, so a node with a
  /// `visibleWhen` expression is evaluated by the seam's best available
  /// evaluator (the live render context of the renderer mounted around the
  /// same tree); without one the expression is recorded with the static
  /// fallback visibility.
  ZfaXrayTreeSnapshot _captureXrayTree() {
    if (!mounted) return ZfaXrayTreeSnapshot.empty();
    return ZfaXrayElementCapture.capture(
      context as Element,
      context: ZfaXrayCaptureContext(
        locale: _xrayLocale,
        textDirection: _xrayTextDirection,
        isVisible: ZfaXraySeam.visibilityEvaluator,
      ),
    );
  }

  @override
  void dispose() {
    final probe = _xrayProbe;
    if (probe != null) {
      ZfaXraySeam.uninstall(probe);
      _xrayProbe = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var result = widget.child;
    assert(() {
      if (!kDebugMode || !widget.enabled) return true;
      result = _debugBuild();
      return true;
    }());
    return result;
  }

  Widget _debugBuild() {
    final nodes = _walk(widget.root).toList(growable: false);
    final selected = _selected;
    return Stack(
      children: <Widget>[
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          bottom: 0,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _toggleButton(),
                if (_inspect)
                  for (final node in nodes) _badge(node),
              ],
            ),
          ),
        ),
        if (_inspect && selected != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _detailsPanel(selected),
          ),
      ],
    );
  }

  Widget _toggleButton() => GestureDetector(
    key: ZfaContractInspectorOverlay.toggleKey,
    onTap: () => setState(() => _inspect = !_inspect),
    child: _chip(
      _inspect ? 'INSPECT OFF' : 'INSPECT ON',
      background: const Color(0xFF1E88E5),
    ),
  );

  Widget _badge(UiNode node) => GestureDetector(
    key: ValueKey<String>('zfa-inspector-badge-${node.contractId}'),
    onTap: () => setState(() {
      _selected = ZfaContractInspection.inspect(
        node,
        uiState: widget.uiState,
        resolver: widget.resolver,
        includePayloads: widget.includePayloads,
      );
    }),
    child: _chip(node.contractId, background: const Color(0xCCFFFFFF)),
  );

  Widget _chip(String label, {required Color background}) => Container(
    margin: const EdgeInsets.only(bottom: 2),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    color: background,
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF000000),
        fontSize: 11,
        decoration: TextDecoration.none,
      ),
    ),
  );

  Widget _detailsPanel(ZfaContractInspection inspection) => Container(
    key: ZfaContractInspectorOverlay.detailsKey,
    color: const Color(0xF0000000),
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final line in inspection.describe())
          Text(
            line,
            style: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 11,
              decoration: TextDecoration.none,
            ),
          ),
      ],
    ),
  );
}

/// Every node of [root] in pre-order.
///
/// The walk switches over the sealed branches and reads typed getters: no
/// reflection and no runtime property map ever touches a node.
Iterable<UiNode> _walk(UiNode root) sync* {
  yield root;
  switch (root) {
    case final LayoutUiNode layout:
      for (final child in layout.children) {
        yield* _walk(child);
      }
      if (layout is ZfaResponsiveScaffoldNode) {
        for (final slot in <UiNode?>[
          layout.appBar,
          layout.body,
          layout.bottomBar,
          layout.drawer,
          layout.rail,
        ]) {
          if (slot != null) yield* _walk(slot);
        }
      }
    case final CollectionUiNode collection:
      for (final item in collection.items) {
        yield* _walk(item);
      }
      final template = collection.itemTemplate;
      if (template != null) yield* _walk(template);
    case final AsyncBoundaryUiNode asyncBoundary:
      for (final slot in <UiNode?>[
        asyncBoundary.loadingNode,
        asyncBoundary.errorNode,
        asyncBoundary.contentNode,
      ]) {
        if (slot != null) yield* _walk(slot);
      }
    case DisplayUiNode() || InteractiveUiNode() || SlotUiNode():
      break;
  }
}
