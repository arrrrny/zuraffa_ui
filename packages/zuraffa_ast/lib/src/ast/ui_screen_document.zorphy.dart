// dart format width=80
part of 'ui_screen_document.dart';

// ignore_for_file: type=lint
final class UiScreenDocument
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  UiScreenDocument.fromTrusted({
    required this.screenId,
    required this.title,
    required this.schemaVersion,
    required this.root,
    required Map<String, Object?> initialLocalParams,
  }) : initialLocalParams = Map<String, Object?>.unmodifiable(
         initialLocalParams,
       );

  final String screenId;

  final String title;

  final int schemaVersion;

  final UiNode root;

  final Map<String, Object?> initialLocalParams;

  static const UiScreenDocumentLenses lenses = UiScreenDocumentLenses();

  static const ZorphySingleKeyDescriptor<UiScreenDocument> descriptor =
      _UiScreenDocumentDescriptor._();

  static const String screenIdPointer = '/screenId';

  static const String titlePointer = '/title';

  static const String schemaVersionPointer = '/schemaVersion';

  static const String rootPointer = '/root';

  static const String initialLocalParamsPointer = '/initialLocalParams';

  UiScreenDocumentCopyWith get copyWith => _UiScreenDocumentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiScreenDocument &&
        this.screenId == other.screenId &&
        this.title == other.title &&
        this.schemaVersion == other.schemaVersion &&
        this.root == other.root &&
        ZorphyCollections.equals(
          this.initialLocalParams,
          other.initialLocalParams,
        );
  }

  @override
  int get hashCode => Object.hashAll([
    screenId,
    title,
    schemaVersion,
    root,
    ZorphyCollections.hash(initialLocalParams),
  ]);

  @override
  String toString() =>
      'UiScreenDocument(screenId: ${screenId}, title: ${title}, schemaVersion: ${schemaVersion}, root: ${root}, initialLocalParams: ${initialLocalParams})';

  String get principalKey => screenId;

  static ZorphyBoundaryResult<UiScreenDocument> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    if (depth > maxDepth) {
      return BoundaryErr<UiScreenDocument>(
        targetType: 'UiScreenDocument',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'screenId',
          'title',
          'schemaVersion',
          'root',
          'initialLocalParams',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_screenId = rawMap['screenId'];
    final String? _screenId = _boundaryAs<String>(
      raw_screenId,
      screenIdPointer,
      violations,
    );
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_schemaVersion = rawMap['schemaVersion'];
    final int? _schemaVersion = _boundaryAs<int>(
      raw_schemaVersion,
      schemaVersionPointer,
      violations,
    );
    final Object? raw_root = rawMap['root'];
    UiNode? _root;
    final map_root = _boundaryObject(raw_root, rootPointer, violations);
    if (map_root != null) {
      UiNode.fromWire(
        map_root,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _root = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, rootPointer)),
      );
    }
    final Object? raw_initialLocalParams = rawMap['initialLocalParams'];
    Map<String, Object?>? _initialLocalParams;
    final map_initialLocalParams = _boundaryObject(
      raw_initialLocalParams,
      initialLocalParamsPointer,
      violations,
    );
    if (map_initialLocalParams != null) {
      final decoded_initialLocalParams = <String, Object?>{};
      for (final entry in map_initialLocalParams.entries) {
        final path_initialLocalParams =
            initialLocalParamsPointer +
            '/' +
            ZorphyPatchWire.pointerToken(entry.key);
        if (map_initialLocalParams[entry.key] == null) {
          decoded_initialLocalParams[entry.key] = null;
        } else {
          final element_initialLocalParams = _boundaryAs<Object?>(
            map_initialLocalParams[entry.key],
            path_initialLocalParams,
            violations,
          );
          if (element_initialLocalParams != null) {
            decoded_initialLocalParams[entry.key] = element_initialLocalParams;
          }
        }
      }
      _initialLocalParams = decoded_initialLocalParams;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiScreenDocument>(
        targetType: 'UiScreenDocument',
        violations: violations,
      );
    }
    return BoundaryOk<UiScreenDocument>(
      UiScreenDocument.fromTrusted(
        screenId: _screenId!,
        title: _title!,
        schemaVersion: _schemaVersion!,
        root: _root!,
        initialLocalParams: _initialLocalParams!,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiScreenDocument',
      );
    }
    final map = <String, Object?>{};
    map['screenId'] = this.screenId;
    map['title'] = this.title;
    map['schemaVersion'] = this.schemaVersion;
    map['root'] = this.root.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['initialLocalParams'] = this.initialLocalParams;
    return map;
  }

  static ZorphyBoundaryResult<UiScreenDocument> fromJson(
    Map<String, dynamic> json,
  ) {
    return UiScreenDocument.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiScreenDocument].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiScreenDocument, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/root/')) {
        final nested = UiNode.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<UiScreenDocument, UiNode>(
          path: rootPointer,
          get: (root) => root.root,
          set: (root, value) => root.copyWith(root: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      screenIdPointer => ZorphyLens<UiScreenDocument, Object?>(
        path: screenIdPointer,
        get: (root) => root.screenId,
        set: (root, value) => root.copyWith(screenId: value as String),
      ),
      titlePointer => ZorphyLens<UiScreenDocument, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      schemaVersionPointer => ZorphyLens<UiScreenDocument, Object?>(
        path: schemaVersionPointer,
        get: (root) => root.schemaVersion,
        set: (root, value) => root.copyWith(schemaVersion: value as int),
      ),
      rootPointer => ZorphyLens<UiScreenDocument, Object?>(
        path: rootPointer,
        get: (root) => root.root,
        set: (root, value) => root.copyWith(root: value as UiNode),
      ),
      initialLocalParamsPointer => ZorphyLens<UiScreenDocument, Object?>(
        path: initialLocalParamsPointer,
        get: (root) => root.initialLocalParams,
        set: (root, value) =>
            root.copyWith(initialLocalParams: value as Map<String, Object?>),
      ),
      _ => null,
    };
  }
}

abstract interface class UiScreenDocumentCopyWith {
  UiScreenDocument call({
    String? screenId,
    String? title,
    int? schemaVersion,
    UiNode? root,
    Map<String, Object?>? initialLocalParams,
  });
}

final class _UiScreenDocumentCopyWith implements UiScreenDocumentCopyWith {
  const _UiScreenDocumentCopyWith(this._value);

  final UiScreenDocument _value;

  @override
  UiScreenDocument call({
    Object? screenId,
    Object? title,
    Object? schemaVersion,
    Object? root,
    Object? initialLocalParams,
  }) {
    _value;
    return UiScreenDocument.fromTrusted(
      screenId: screenId == null ? _value.screenId : screenId as String,
      title: title == null ? _value.title : title as String,
      schemaVersion: schemaVersion == null
          ? _value.schemaVersion
          : schemaVersion as int,
      root: root == null ? _value.root : root as UiNode,
      initialLocalParams: initialLocalParams == null
          ? _value.initialLocalParams
          : initialLocalParams as Map<String, Object?>,
    );
  }
}

final class UiScreenDocumentPatch implements ZorphyPatch<UiScreenDocument> {
  UiScreenDocumentPatch({
    PatchValue<String> screenId = const PatchValue.unchanged(),
    PatchValue<String> title = const PatchValue.unchanged(),
    PatchValue<int> schemaVersion = const PatchValue.unchanged(),
    PatchValue<UiNode> root = const PatchValue.unchanged(),
    PatchValue<Map<String, Object?>> initialLocalParams =
        const PatchValue.unchanged(),
  }) : screenId = screenId,
       title = title,
       schemaVersion = schemaVersion,
       root = root,
       initialLocalParams = initialLocalParams;

  final PatchValue<String> screenId;

  final PatchValue<String> title;

  final PatchValue<int> schemaVersion;

  final PatchValue<UiNode> root;

  final PatchValue<Map<String, Object?>> initialLocalParams;

  UiScreenDocumentPatch withScreenId(String value) {
    return UiScreenDocumentPatch(
      screenId: PatchValue.set(value),
      title: this.title,
      schemaVersion: this.schemaVersion,
      root: this.root,
      initialLocalParams: this.initialLocalParams,
    );
  }

  UiScreenDocumentPatch withTitle(String value) {
    return UiScreenDocumentPatch(
      screenId: this.screenId,
      title: PatchValue.set(value),
      schemaVersion: this.schemaVersion,
      root: this.root,
      initialLocalParams: this.initialLocalParams,
    );
  }

  UiScreenDocumentPatch withSchemaVersion(int value) {
    return UiScreenDocumentPatch(
      screenId: this.screenId,
      title: this.title,
      schemaVersion: PatchValue.set(value),
      root: this.root,
      initialLocalParams: this.initialLocalParams,
    );
  }

  UiScreenDocumentPatch withRoot(UiNode value) {
    return UiScreenDocumentPatch(
      screenId: this.screenId,
      title: this.title,
      schemaVersion: this.schemaVersion,
      root: PatchValue.set(value),
      initialLocalParams: this.initialLocalParams,
    );
  }

  UiScreenDocumentPatch withInitialLocalParams(Map<String, Object?> value) {
    return UiScreenDocumentPatch(
      screenId: this.screenId,
      title: this.title,
      schemaVersion: this.schemaVersion,
      root: this.root,
      initialLocalParams: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return screenId.isUnchanged &&
        title.isUnchanged &&
        schemaVersion.isUnchanged &&
        root.isUnchanged &&
        initialLocalParams.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.screenId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UiScreenDocument.screenIdPointer
            : '${UiScreenDocument.screenIdPointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UiScreenDocument.titlePointer
            : '${UiScreenDocument.titlePointer}$pointer',
      );
    }
    for (final pointer in this.schemaVersion.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UiScreenDocument.schemaVersionPointer
            : '${UiScreenDocument.schemaVersionPointer}$pointer',
      );
    }
    for (final pointer in this.root.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UiScreenDocument.rootPointer
            : '${UiScreenDocument.rootPointer}$pointer',
      );
    }
    for (final pointer in this.initialLocalParams.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UiScreenDocument.initialLocalParamsPointer
            : '${UiScreenDocument.initialLocalParamsPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  UiScreenDocument apply(covariant UiScreenDocument target) {
    if (isEmpty) return target;
    return target.copyWith(
      screenId: this.screenId.isUnchanged
          ? target.screenId
          : this.screenId.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      schemaVersion: this.schemaVersion.isUnchanged
          ? target.schemaVersion
          : this.schemaVersion.valueOrNull,
      root: this.root.isUnchanged ? target.root : this.root.valueOrNull,
      initialLocalParams: this.initialLocalParams.isUnchanged
          ? target.initialLocalParams
          : this.initialLocalParams.isDelta
          ? this.initialLocalParams.deltaOrNull!.apply(
              target.initialLocalParams,
            )
          : this.initialLocalParams.valueOrNull,
    );
  }

  @override
  UiScreenDocumentPatch compose(ZorphyPatch<UiScreenDocument> next) {
    if (next.isEmpty) return this;
    if (next is! UiScreenDocumentPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'UiScreenDocumentPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return UiScreenDocumentPatch(
      screenId: next.screenId.isUnchanged ? this.screenId : next.screenId,
      title: next.title.isUnchanged ? this.title : next.title,
      schemaVersion: next.schemaVersion.isUnchanged
          ? this.schemaVersion
          : next.schemaVersion,
      root: next.root.isUnchanged ? this.root : next.root,
      initialLocalParams: next.initialLocalParams.isUnchanged
          ? this.initialLocalParams
          : next.initialLocalParams.isSet
          ? next.initialLocalParams
          : this.initialLocalParams.isUnchanged
          ? next.initialLocalParams
          : this.initialLocalParams.isDelta
          ? PatchValue.delta(
              this.initialLocalParams.deltaOrNull!.compose(
                next.initialLocalParams.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.initialLocalParams.deltaOrNull!.apply(
                this.initialLocalParams.valueOrNull!,
              ),
            ),
    );
  }

  @override
  UiScreenDocumentPatch invert(UiScreenDocument before) {
    return UiScreenDocumentPatch(
      screenId: this.screenId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.screenId),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      schemaVersion: this.schemaVersion.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.schemaVersion),
      root: this.root.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.root),
      initialLocalParams: this.initialLocalParams.isUnchanged
          ? const PatchValue.unchanged()
          : this.initialLocalParams.isDelta
          ? PatchValue.delta(
              this.initialLocalParams.deltaOrNull!.invert(
                before.initialLocalParams,
              ),
            )
          : PatchValue.set(before.initialLocalParams),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.screenId.isSet) wire['screenId'] = this.screenId.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.schemaVersion.isSet)
      wire['schemaVersion'] = this.schemaVersion.valueOrNull;
    if (this.root.isSet) wire['root'] = this.root.valueOrNull?.toWire();
    if (this.initialLocalParams.isSet)
      wire['initialLocalParams'] = this.initialLocalParams.valueOrNull?.map(
        (key, value) => MapEntry(key, value),
      );
    if (this.initialLocalParams.isDelta)
      wire['initialLocalParams'] =
          (this.initialLocalParams.deltaOrNull!
                  as MapPatchDelta<String, Object?>)
              .mapEntries(key: (key) => key, value: (value) => value)
              .toWireSteps();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'UiScreenDocument',
      'patchKind': 'UiScreenDocument',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static UiScreenDocumentPatch diff(
    UiScreenDocument previous,
    UiScreenDocument next,
  ) {
    if (identical(previous, next)) return UiScreenDocumentPatch();
    final patch_screenId = previous.screenId != next.screenId
        ? PatchValue<String>.set(next.screenId)
        : const PatchValue<String>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String>.set(next.title)
        : const PatchValue<String>.unchanged();
    final patch_schemaVersion = previous.schemaVersion != next.schemaVersion
        ? PatchValue<int>.set(next.schemaVersion)
        : const PatchValue<int>.unchanged();
    final patch_root = previous.root != next.root
        ? PatchValue<UiNode>.set(next.root)
        : const PatchValue<UiNode>.unchanged();
    final patch_initialLocalParams =
        !zorphyCollectionEquals(
          previous.initialLocalParams,
          next.initialLocalParams,
        )
        ? PatchValue<Map<String, Object?>>.delta(
            MapPatchDelta.diff(
              previous.initialLocalParams,
              next.initialLocalParams,
            ),
          )
        : const PatchValue<Map<String, Object?>>.unchanged();
    return UiScreenDocumentPatch(
      screenId: patch_screenId,
      title: patch_title,
      schemaVersion: patch_schemaVersion,
      root: patch_root,
      initialLocalParams: patch_initialLocalParams,
    );
  }

  static ZorphyBoundaryResult<UiScreenDocumentPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? screenIdValue;
    if (ops != null && ops.containsKey('screenId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['screenId'],
        '$prefix/screenId',
        violations,
      );
      screenIdValue = (() {
        final screenIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/screenId',
          violations,
        );
        return screenIdDecoded == null
            ? null
            : PatchValue<String>.set(screenIdDecoded);
      })();
    }
    PatchValue<String>? titleValue;
    if (ops != null && ops.containsKey('title')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['title'],
        '$prefix/title',
        violations,
      );
      titleValue = (() {
        final titleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/title',
          violations,
        );
        return titleDecoded == null
            ? null
            : PatchValue<String>.set(titleDecoded);
      })();
    }
    PatchValue<int>? schemaVersionValue;
    if (ops != null && ops.containsKey('schemaVersion')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['schemaVersion'],
        '$prefix/schemaVersion',
        violations,
      );
      schemaVersionValue = (() {
        final schemaVersionDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/schemaVersion',
          violations,
        );
        return schemaVersionDecoded == null
            ? null
            : PatchValue<int>.set(schemaVersionDecoded);
      })();
    }
    PatchValue<UiNode>? rootValue;
    if (ops != null && ops.containsKey('root')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['root'],
        '$prefix/root',
        violations,
      );
      rootValue = (() {
        final rootDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/root',
            violations,
          );
          return map == null
              ? null
              : UiNode.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<UiNode?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/root'),
                  );
                  return null;
                });
        })();
        return rootDecoded == null ? null : PatchValue<UiNode>.set(rootDecoded);
      })();
    }
    PatchValue<Map<String, Object?>>? initialLocalParamsValue;
    if (ops != null && ops.containsKey('initialLocalParams')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['initialLocalParams'],
        '$prefix/initialLocalParams',
        violations,
      );
      initialLocalParamsValue = (() {
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.mapValue<String, Object?>(
            rawValue,
            '$prefix/initialLocalParams',
            violations,
            decodeKey: (key, keyPath, violations) =>
                ZorphyPatchWire.as<String>(key, keyPath, violations),
            decodeValue: (entry, entryPath, violations) => (entry == null
                ? null
                : ZorphyPatchWire.as<Object>(entry, entryPath, violations)),
          );
          return decoded == null
              ? null
              : PatchValue<Map<String, Object?>>.set(decoded);
        }
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.mapDelta<String, Object?>(
            rawValue,
            '$prefix/initialLocalParams',
            violations,
            decodeKey: (key, keyPath, violations) =>
                ZorphyPatchWire.as<String>(key, keyPath, violations),
            decodeValue: (entry, entryPath, violations) => (entry == null
                ? null
                : ZorphyPatchWire.as<Object>(entry, entryPath, violations)),
          );
          return decoded == null
              ? null
              : PatchValue<Map<String, Object?>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/initialLocalParams',
            expected: 'Map<Object?, Object?> or a map delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiScreenDocumentPatch>(
        targetType: 'UiScreenDocumentPatch',
        violations: violations,
      );
    }
    return BoundaryOk<UiScreenDocumentPatch>(
      UiScreenDocumentPatch(
        screenId: screenIdValue ?? const PatchValue<String>.unchanged(),
        title: titleValue ?? const PatchValue<String>.unchanged(),
        schemaVersion: schemaVersionValue ?? const PatchValue<int>.unchanged(),
        root: rootValue ?? const PatchValue<UiNode>.unchanged(),
        initialLocalParams:
            initialLocalParamsValue ??
            const PatchValue<Map<String, Object?>>.unchanged(),
      ),
    );
  }
}

class UiScreenDocumentMockData {
  UiScreenDocumentMockData._();

  static UiScreenDocument single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UiScreenDocumentMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UiScreenDocument.fromTrusted(
      screenId: 'screenid-${seed}',
      title: 'title-${seed}',
      schemaVersion: seed % 97 + 327,
      root: UiNodeMockData.single(seed: seed, depth: depth + 1),
      initialLocalParams: {},
    );
  }

  static UiScreenDocument? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiScreenDocument> list({int count = 10}) {
    return List<UiScreenDocument>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static UiScreenDocumentPatch samplePatch() {
    var patch = UiScreenDocumentPatch();
    patch = patch.withScreenId('screenid-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withSchemaVersion(0 % 97 + 327);
    patch = patch.withInitialLocalParams({});
    return patch;
  }
}

class UiScreenDocumentWireFixtures {
  UiScreenDocumentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiScreenDocumentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('screenId'));
    maps.add(Map<String, Object?>.of(base)..['screenId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('title'));
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('schemaVersion'));
    maps.add(Map<String, Object?>.of(base)..['schemaVersion'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('root'));
    maps.add(Map<String, Object?>.of(base)..remove('initialLocalParams'));
    maps.add(
      Map<String, Object?>.of(base)..['initialLocalParams'] = 'not-a-map',
    );
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
}

T? _boundaryAs<T>(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [UiScreenDocument] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiScreenDocument.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiScreenDocumentLenses {
  const UiScreenDocumentLenses();

  ZorphyLens<UiScreenDocument, String> get screenId =>
      const ZorphyLens<UiScreenDocument, String>(
        path: UiScreenDocument.screenIdPointer,
        get: _getScreenId,
        set: _setScreenId,
      );

  static String _getScreenId(UiScreenDocument root) => root.screenId;

  static UiScreenDocument _setScreenId(
    UiScreenDocument root,
    String value,
  ) => root.copyWith(screenId: value);

  ZorphyLens<UiScreenDocument, String> get title =>
      const ZorphyLens<UiScreenDocument, String>(
        path: UiScreenDocument.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(UiScreenDocument root) => root.title;

  static UiScreenDocument _setTitle(
    UiScreenDocument root,
    String value,
  ) => root.copyWith(title: value);

  ZorphyLens<UiScreenDocument, int> get schemaVersion =>
      const ZorphyLens<UiScreenDocument, int>(
        path: UiScreenDocument.schemaVersionPointer,
        get: _getSchemaVersion,
        set: _setSchemaVersion,
      );

  static int _getSchemaVersion(UiScreenDocument root) => root.schemaVersion;

  static UiScreenDocument _setSchemaVersion(
    UiScreenDocument root,
    int value,
  ) => root.copyWith(schemaVersion: value);

  ZorphyLens<UiScreenDocument, UiNode> get root =>
      const ZorphyLens<UiScreenDocument, UiNode>(
        path: UiScreenDocument.rootPointer,
        get: _getRoot,
        set: _setRoot,
      );

  static UiNode _getRoot(UiScreenDocument root) => root.root;

  static UiScreenDocument _setRoot(
    UiScreenDocument root,
    UiNode value,
  ) => root.copyWith(root: value);

  ZorphyLens<UiScreenDocument, Map<String, Object?>> get initialLocalParams =>
      const ZorphyLens<UiScreenDocument, Map<String, Object?>>(
        path: UiScreenDocument.initialLocalParamsPointer,
        get: _getInitialLocalParams,
        set: _setInitialLocalParams,
      );

  static Map<String, Object?> _getInitialLocalParams(UiScreenDocument root) =>
      root.initialLocalParams;

  static UiScreenDocument _setInitialLocalParams(
    UiScreenDocument root,
    Map<String, Object?> value,
  ) => root.copyWith(initialLocalParams: value);
}

/// Typed field descriptors over [UiScreenDocument] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiScreenDocumentFields.all`.
abstract final class UiScreenDocumentFields {
  static const ZorphyField<UiScreenDocument, String> screenId =
      ZorphyField<UiScreenDocument, String>(
        name: 'screenId',
        jsonKey: 'screenId',
        pointer: UiScreenDocument.screenIdPointer,
        get: _getScreenId,
        set: _setScreenId,
      );

  static const ZorphyField<UiScreenDocument, String> title =
      ZorphyField<UiScreenDocument, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: UiScreenDocument.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<UiScreenDocument, int> schemaVersion =
      ZorphyField<UiScreenDocument, int>(
        name: 'schemaVersion',
        jsonKey: 'schemaVersion',
        pointer: UiScreenDocument.schemaVersionPointer,
        get: _getSchemaVersion,
        set: _setSchemaVersion,
      );

  static const ZorphyField<UiScreenDocument, UiNode> root =
      ZorphyField<UiScreenDocument, UiNode>(
        name: 'root',
        jsonKey: 'root',
        pointer: UiScreenDocument.rootPointer,
        get: _getRoot,
        set: _setRoot,
      );

  static const ZorphyField<UiScreenDocument, Map<String, Object?>>
  initialLocalParams = ZorphyField<UiScreenDocument, Map<String, Object?>>(
    name: 'initialLocalParams',
    jsonKey: 'initialLocalParams',
    pointer: UiScreenDocument.initialLocalParamsPointer,
    get: _getInitialLocalParams,
    set: _setInitialLocalParams,
  );

  static final List<ZorphyField<UiScreenDocument, Object?>> all =
      List.unmodifiable(
        [
          screenId.asObject,
          title.asObject,
          schemaVersion.asObject,
          root.asObject,
          initialLocalParams.asObject,
        ],
      );

  static String _getScreenId(UiScreenDocument root) => root.screenId;

  static UiScreenDocument _setScreenId(
    UiScreenDocument root,
    String value,
  ) => root.copyWith(screenId: value);

  static String _getTitle(UiScreenDocument root) => root.title;

  static UiScreenDocument _setTitle(
    UiScreenDocument root,
    String value,
  ) => root.copyWith(title: value);

  static int _getSchemaVersion(UiScreenDocument root) => root.schemaVersion;

  static UiScreenDocument _setSchemaVersion(
    UiScreenDocument root,
    int value,
  ) => root.copyWith(schemaVersion: value);

  static UiNode _getRoot(UiScreenDocument root) => root.root;

  static UiScreenDocument _setRoot(
    UiScreenDocument root,
    UiNode value,
  ) => root.copyWith(root: value);

  static Map<String, Object?> _getInitialLocalParams(UiScreenDocument root) =>
      root.initialLocalParams;

  static UiScreenDocument _setInitialLocalParams(
    UiScreenDocument root,
    Map<String, Object?> value,
  ) => root.copyWith(initialLocalParams: value);
}

/// The reflection-free descriptor for [UiScreenDocument] (issue #251).
final class _UiScreenDocumentDescriptor
    implements
        ZorphySingleKeyDescriptor<UiScreenDocument>,
        ZorphyPatchWireDecodable<UiScreenDocument>,
        ZorphyKeyMapDigestible<UiScreenDocument>,
        ZorphySingleKeyDigestible<UiScreenDocument> {
  const _UiScreenDocumentDescriptor._();

  static final List<ZorphyDescriptorField<UiScreenDocument, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiScreenDocument, Object?>(
      'screenId',
      (entity) => entity.screenId,
      (entity, value) => entity.copyWith(screenId: value as String),
    )),
    (ZorphyDescriptorField<UiScreenDocument, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String),
    )),
    (ZorphyDescriptorField<UiScreenDocument, Object?>(
      'schemaVersion',
      (entity) => entity.schemaVersion,
      (entity, value) => entity.copyWith(schemaVersion: value as int),
    )),
    (ZorphyDescriptorField<UiScreenDocument, Object?>(
      'root',
      (entity) => entity.root,
      (entity, value) => entity.copyWith(root: value as UiNode),
    )),
    (ZorphyDescriptorField<UiScreenDocument, Object?>(
      'initialLocalParams',
      (entity) => entity.initialLocalParams,
      (entity, value) =>
          entity.copyWith(initialLocalParams: value as Map<String, Object?>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiScreenDocument.screenIdPointer,
    UiScreenDocument.titlePointer,
    UiScreenDocument.schemaVersionPointer,
    UiScreenDocument.rootPointer,
    UiScreenDocument.initialLocalParamsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiScreenDocument.screenIdPointer,
    UiScreenDocument.titlePointer,
    UiScreenDocument.schemaVersionPointer,
    UiScreenDocument.rootPointer,
    UiScreenDocument.initialLocalParamsPointer,
  ];

  String get typeName {
    return 'UiScreenDocument';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<UiScreenDocument, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<UiScreenDocument, Object?>(
        'screenId',
        (entity) => entity.screenId,
        (entity, value) => entity.copyWith(screenId: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<UiScreenDocument, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(UiScreenDocument entity) {
    return <String, Object?>{'screenId': entity.screenId};
  }

  ZorphyBoundaryResult<void> validateKey(UiScreenDocument entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'UiScreenDocument',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(UiScreenDocument entity) {
    return _keySegment(
      'screenId',
      entity.screenId,
    );
  }

  static String _keySegment(
    String field,
    Object? value,
  ) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'screenId', 'expected String');
    }
    return _keySegment('screenId', key);
  }

  Object? keyComponent(
    UiScreenDocument entity,
    String field,
  ) {
    switch (field) {
      case 'screenId':
        return entity.screenId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['screenId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: UiScreenDocument.screenIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'UiScreenDocument',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<UiScreenDocument, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiScreenDocument, Object?>(
        'screenId',
        (entity) => entity.screenId,
        (entity, value) => entity.copyWith(screenId: value as String),
      ),
      ZorphyDescriptorField<UiScreenDocument, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      ZorphyDescriptorField<UiScreenDocument, Object?>(
        'schemaVersion',
        (entity) => entity.schemaVersion,
        (entity, value) => entity.copyWith(schemaVersion: value as int),
      ),
      ZorphyDescriptorField<UiScreenDocument, Object?>(
        'root',
        (entity) => entity.root,
        (entity, value) => entity.copyWith(root: value as UiNode),
      ),
      ZorphyDescriptorField<UiScreenDocument, Object?>(
        'initialLocalParams',
        (entity) => entity.initialLocalParams,
        (entity, value) =>
            entity.copyWith(initialLocalParams: value as Map<String, Object?>),
      ),
    ];
  }

  List<ZorphyIndex<UiScreenDocument>> get indexes {
    return const <ZorphyIndex<UiScreenDocument>>[];
  }

  ZorphyPatch<UiScreenDocument> diff(
    UiScreenDocument previous,
    UiScreenDocument next,
  ) {
    return UiScreenDocumentPatch.diff(previous, next);
  }

  UiScreenDocument applyPatch(
    UiScreenDocument entity,
    ZorphyPatch<UiScreenDocument> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(UiScreenDocument entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiScreenDocument> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiScreenDocument.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyBoundaryResult<ZorphyPatch<UiScreenDocument>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return UiScreenDocumentPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<UiScreenDocument>>>(
          (value) => BoundaryOk<ZorphyPatch<UiScreenDocument>>(value),
          (error) => BoundaryErr<ZorphyPatch<UiScreenDocument>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('screenId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(UiScreenDocument entity) {
    return entity.screenId;
  }

  ZorphyDescriptorField<UiScreenDocument, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<UiScreenDocument> a,
    ZorphyPatch<UiScreenDocument> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<UiScreenDocument> composePatches(
    ZorphyPatch<UiScreenDocument> base,
    ZorphyPatch<UiScreenDocument> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<UiScreenDocument, Object?>? _descriptorByPointer(
    String pointer,
  ) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
