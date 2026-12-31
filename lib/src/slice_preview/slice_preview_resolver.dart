// Manifest route→document→schema resolution for a slice preview (ZUI-021).
//
// Resolution runs before launch: every reference is followed, every document
// is decoded at the v8 boundary, and every failure becomes a structured
// [SlicePreviewDiagnostic] instead of a blank screen or a host crash. The
// resolver is pure Dart: it touches no Flutter widget and no global state.

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_diagnostic.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_spec.dart';
import 'package:zuraffa_ui/src/slice_preview/stable_digest.dart';

/// One route that resolved to a decoded, bounded document.
@immutable
final class SlicePreviewResolvedRoute {
  /// Creates a resolved route.
  const SlicePreviewResolvedRoute({
    required this.path,
    required this.document,
    required this.documentHash,
    required this.contractIds,
    this.schemaHash,
  });

  /// The route path.
  final String path;

  /// The decoded document.
  final UiScreenDocument document;

  /// The digest of the document's canonical wire JSON.
  final String documentHash;

  /// The digest of the referenced schema's canonical JSON, when one exists.
  final String? schemaHash;

  /// Every contract id in the document, in traversal order.
  final List<String> contractIds;
}

/// The outcome of resolving a [SlicePreviewSpec] against its assets.
@immutable
final class SlicePreviewResolution {
  /// Creates a resolution.
  const SlicePreviewResolution({
    required this.routes,
    required this.diagnostics,
    this.declaredRoutes = const <String, SlicePreviewRoute>{},
  });

  /// The routes that resolved, by path.
  final Map<String, SlicePreviewResolvedRoute> routes;

  /// Every diagnostic found, in resolution order.
  final List<SlicePreviewDiagnostic> diagnostics;

  /// The spec's declared routes by path, so a diagnostic filed under an
  /// asset path can still be attributed to the route that references it.
  final Map<String, SlicePreviewRoute> declaredRoutes;

  /// Whether no error diagnostic blocks the preview.
  bool get isOk => !diagnostics.any((diagnostic) => diagnostic.isError);

  /// Whether any diagnostic names an unregistered native slot.
  bool get hasUnsupportedSlot => diagnostics.any(
    (diagnostic) =>
        diagnostic.code == SlicePreviewDiagnosticCode.unregisteredSlot,
  );

  /// Whether any diagnostic came from the boundary/malformed-document path.
  bool get hasBoundaryFailure => diagnostics.any(
    (diagnostic) =>
        diagnostic.code == SlicePreviewDiagnosticCode.malformedDocument ||
        diagnostic.code ==
            SlicePreviewDiagnosticCode.unsupportedSchemaVersion ||
        diagnostic.code == SlicePreviewDiagnosticCode.schemaVersionMismatch ||
        diagnostic.code == SlicePreviewDiagnosticCode.legacyDocument,
  );

  /// The diagnostics raised for [path].
  ///
  /// A route's diagnostics include the ones filed under its document and
  /// schema asset paths: a missing document is attributed to the route that
  /// declared it, not silently dropped.
  List<SlicePreviewDiagnostic> diagnosticsFor(String path) {
    final declared = declaredRoutes[path];
    return <SlicePreviewDiagnostic>[
      for (final diagnostic in diagnostics)
        if (diagnostic.path == path ||
            diagnostic.path.startsWith('$path#') ||
            diagnostic.path == declared?.documentPath ||
            diagnostic.path == declared?.schemaPath)
          diagnostic,
    ];
  }

  /// The resolved route for [path], or `null`.
  SlicePreviewResolvedRoute? route(String path) => routes[path];
}

/// Resolves a spec's routes to bounded documents.
final class SlicePreviewResolver {
  /// Creates a resolver.
  const SlicePreviewResolver({this.parser = const UiScreenBoundaryParser()});

  /// The boundary decoder every document goes through.
  final UiScreenBoundaryParser parser;

  /// Resolves every route of [spec] against [assets].
  ///
  /// When [registeredNodeTypes] is supplied, every decoded node must have a
  /// renderer registered for its exact type or its sealed branch.
  SlicePreviewResolution resolve(
    SlicePreviewSpec spec,
    SlicePreviewAssets assets, {
    Set<Type>? registeredNodeTypes,
  }) {
    final diagnostics = <SlicePreviewDiagnostic>[];
    final routes = <String, SlicePreviewResolvedRoute>{};
    final seenPaths = <String>{};

    if (spec.routeFor(spec.initialRoute) == null) {
      diagnostics.add(
        SlicePreviewDiagnostic(
          code: SlicePreviewDiagnosticCode.missingInitialRoute,
          path: spec.initialRoute,
          message: 'the initial route is not declared by the slice',
          expected:
              'one of ${spec.routes.map((route) => route.path).join(', ')}',
          hint: 'declare the route or change initialRoute',
        ),
      );
    }

    for (final route in spec.routes) {
      if (!seenPaths.add(route.path)) {
        diagnostics.add(
          SlicePreviewDiagnostic(
            code: SlicePreviewDiagnosticCode.duplicateRoute,
            path: route.path,
            message: 'two routes declare the same path',
            hint: 'route paths must be unique within a slice',
          ),
        );
        continue;
      }

      final raw = assets.documents[route.documentPath];
      if (raw == null) {
        diagnostics.add(
          SlicePreviewDiagnostic(
            code: SlicePreviewDiagnosticCode.missingDocument,
            path: route.documentPath,
            message:
                'route ${route.path} references a document that is not '
                'in the assets bundle',
            expected: 'a UiScreenDocument wire map',
            hint: 'add ${route.documentPath} to SlicePreviewAssets.documents',
          ),
        );
        continue;
      }

      final schemaPath = route.schemaPath;
      Map<String, Object?>? schema;
      if (schemaPath != null) {
        schema = assets.schemas[schemaPath];
        if (schema == null) {
          diagnostics.add(
            SlicePreviewDiagnostic(
              code: SlicePreviewDiagnosticCode.missingSchema,
              path: schemaPath,
              message:
                  'route ${route.path} references a schema that is not '
                  'in the assets bundle',
              expected: 'a schema JSON map',
              hint: 'add $schemaPath to SlicePreviewAssets.schemas',
            ),
          );
        }
      }

      if (_isLegacyDocument(raw)) {
        diagnostics.add(
          SlicePreviewDiagnostic(
            code: SlicePreviewDiagnosticCode.legacyDocument,
            path: '${route.path}#/root/widgetType',
            message:
                'this is a v7 uinode document; the v8 slice preview '
                'cannot render it',
            expected:
                'a v8 UiScreenDocument with "screenId" and "nodeType" '
                'nodes',
            actual: 'v7 "widgetType" nodes',
            hint: 'migrate it through ZUI-020 before previewing',
          ),
        );
        continue;
      }

      final version = raw['schemaVersion'];
      final hasVersionDiagnostic =
          version is! int ||
          version < parser.minimumSchemaVersion ||
          version > parser.currentSchemaVersion;
      if (hasVersionDiagnostic) {
        diagnostics.add(
          SlicePreviewDiagnostic(
            code: SlicePreviewDiagnosticCode.unsupportedSchemaVersion,
            path: '${route.path}#/schemaVersion',
            message:
                'the document schema version is not supported by this '
                'runtime',
            expected:
                'an integer between ${parser.minimumSchemaVersion} and '
                '${parser.currentSchemaVersion}',
            actual: version == null
                ? 'absent'
                : (version is int ? '$version' : '${version.runtimeType}'),
            hint: 'regenerate the document with a supported schema version',
          ),
        );
      }

      if (schema != null) {
        diagnostics.addAll(
          _validateSchema(route.path, raw, schema, hasVersionDiagnostic),
        );
      }

      final parsed = parser.parse(raw);
      switch (parsed) {
        case BoundaryErr<UiScreenDocument>(:final violations):
          for (final violation in violations) {
            // the resolver already filed this exact pointer as
            // unsupportedSchemaVersion: do not duplicate the
            // #/schemaVersion malformedDocument for the same document
            if (hasVersionDiagnostic &&
                violation.path == UiScreenDocument.schemaVersionPointer) {
              continue;
            }
            diagnostics.add(
              SlicePreviewDiagnostic(
                code: SlicePreviewDiagnosticCode.malformedDocument,
                path: '${route.path}${violation.path}',
                message: 'the boundary rejected the document',
                expected: violation.expected,
                actual: violation.actual,
                hint: violation.code == null
                    ? null
                    : 'violation code: ${violation.code}',
              ),
            );
          }
        case BoundaryOk<UiScreenDocument>(:final value):
          final contractIds = <String>[];
          final duplicates = <String>[];
          final seenIds = <String>{};
          for (final node in walk(value.root)) {
            final id = node.contractId;
            contractIds.add(id);
            if (!seenIds.add(id)) duplicates.add(id);

            if (registeredNodeTypes != null &&
                !isRenderable(node, registeredNodeTypes)) {
              diagnostics.add(
                SlicePreviewDiagnostic(
                  code: SlicePreviewDiagnosticCode.unknownNode,
                  path: '${route.path}#$id',
                  message: 'no renderer is registered for ${node.runtimeType}',
                  actual: '${node.runtimeType}',
                  hint: 'register the node type on ZfaWidgetRegistry',
                ),
              );
            }

            if (node is SlotUiNode &&
                !spec.allowedSlots.contains(node.slotName)) {
              diagnostics.add(
                SlicePreviewDiagnostic(
                  code: SlicePreviewDiagnosticCode.unregisteredSlot,
                  path: '${route.path}#$id',
                  message:
                      'the document names a native slot that the slice '
                      'does not allowlist',
                  actual: 'slot "${node.slotName}"',
                  expected: spec.allowedSlots.isEmpty
                      ? 'no native slots declared'
                      : spec.allowedSlots.join(', '),
                  hint:
                      'add the slot to SlicePreviewSpec.allowedSlots only '
                      'after reviewing its native implementation',
                ),
              );
            }
          }
          for (final id in duplicates) {
            diagnostics.add(
              SlicePreviewDiagnostic(
                code: SlicePreviewDiagnosticCode.duplicateContractId,
                path: '${route.path}#$id',
                message: 'two nodes share a contract id',
                hint: 'contract ids must be unique within a document',
              ),
            );
          }
          if (contractIds.isEmpty) {
            diagnostics.add(
              SlicePreviewDiagnostic(
                code: SlicePreviewDiagnosticCode.noContractIds,
                path: route.path,
                message:
                    'the document declares no contract ids, so no '
                    'interaction can be proven against it',
              ),
            );
          }
          routes[route.path] = SlicePreviewResolvedRoute(
            path: route.path,
            document: value,
            documentHash: stableDigest(canonicalJson(raw)),
            schemaHash: schema == null
                ? null
                : stableDigest(canonicalJson(schema)),
            contractIds: contractIds,
          );
      }
    }

    return SlicePreviewResolution(
      routes: routes,
      diagnostics: diagnostics,
      declaredRoutes: <String, SlicePreviewRoute>{
        for (final route in spec.routes) route.path: route,
      },
    );
  }

  /// Whether [raw] is a v7 `uinode` document: it has a `root` node carrying
  /// the v7 `widgetType` discriminator and no v8 `screenId`.
  bool _isLegacyDocument(Map<String, Object?> raw) {
    if (raw.containsKey('screenId')) return false;
    final root = raw['root'];
    return root is Map && root.containsKey('widgetType');
  }

  List<SlicePreviewDiagnostic> _validateSchema(
    String routePath,
    Map<String, Object?> document,
    Map<String, Object?> schema,
    bool hasVersionDiagnostic,
  ) {
    final diagnostics = <SlicePreviewDiagnostic>[];
    // draft 2020-12: the version bounds live under
    // properties.schemaVersion, not a nonexistent top-level key (#497)
    final properties = schema['properties'];
    final schemaVersionSpec = properties is Map
        ? properties['schemaVersion']
        : null;
    final bounds = schemaVersionSpec is Map ? schemaVersionSpec : null;
    final minimum = bounds?['minimum'];
    final maximum = bounds?['maximum'];
    final documentVersion = document['schemaVersion'];
    // one version diagnostic per document: when the runtime floor already
    // rejected this version, the schema must not emit a duplicate mismatch
    if (!hasVersionDiagnostic &&
        documentVersion is int &&
        minimum is int &&
        maximum is int &&
        (documentVersion < minimum || documentVersion > maximum)) {
      diagnostics.add(
        SlicePreviewDiagnostic(
          code: SlicePreviewDiagnosticCode.schemaVersionMismatch,
          path: '$routePath#/schemaVersion',
          message:
              'the document version disagrees with the schema it '
              'references',
          expected: '$minimum..$maximum',
          actual: '$documentVersion',
        ),
      );
    }
    final required = schema['required'];
    if (required is List) {
      for (final field in required.whereType<String>()) {
        if (!document.containsKey(field)) {
          diagnostics.add(
            SlicePreviewDiagnostic(
              code: SlicePreviewDiagnosticCode.invalidReference,
              path: '$routePath#/$field',
              message:
                  'the schema requires a field the document does not '
                  'declare',
              expected: field,
              actual: 'absent',
            ),
          );
        }
      }
    }
    return diagnostics;
  }

  /// Whether [node] resolves through [registered] by exact type or sealed
  /// branch.
  static bool isRenderable(UiNode node, Set<Type> registered) {
    if (registered.contains(node.runtimeType)) return true;
    return switch (node) {
      LayoutUiNode() => registered.contains(LayoutUiNode),
      DisplayUiNode() => registered.contains(DisplayUiNode),
      InteractiveUiNode() => registered.contains(InteractiveUiNode),
      CollectionUiNode() => registered.contains(CollectionUiNode),
      AsyncBoundaryUiNode() => registered.contains(AsyncBoundaryUiNode),
      SlotUiNode() => registered.contains(SlotUiNode),
    };
  }

  /// Every node in [root], depth first, in document order.
  static Iterable<UiNode> walk(UiNode root) sync* {
    yield root;
    yield* _childrenOf(root).expand(walk);
  }

  static Iterable<UiNode> _childrenOf(UiNode node) sync* {
    switch (node) {
      case LayoutUiNode():
        yield* node.children;
        if (node is ZfaResponsiveScaffoldNode) {
          for (final child in <UiNode?>[
            node.appBar,
            node.body,
            node.bottomBar,
            node.drawer,
            node.rail,
          ]) {
            if (child != null) yield child;
          }
        }
      case CollectionUiNode():
        yield* node.items;
        final template = node.itemTemplate;
        if (template != null) yield template;
      case AsyncBoundaryUiNode():
        for (final child in <UiNode?>[
          node.loadingNode,
          node.errorNode,
          node.contentNode,
        ]) {
          if (child != null) yield child;
        }
      case DisplayUiNode():
      case InteractiveUiNode():
      case SlotUiNode():
        break;
    }
  }
}
