// dart format width=80
part of 'catalog_state.dart';

// ignore_for_file: type=lint
final class CatalogState
    implements ZorphyStateBase, ZorphyBoundedWireEncodable {
  const CatalogState.fromTrusted({
    required this.products,
    required this.catalogStatus,
  });

  final AsyncSlice<List<Product>> products;

  final AsyncSlice<String> catalogStatus;

  static const CatalogStateLenses lenses = CatalogStateLenses();

  static const String productsPointer = '/products';

  static const String catalogStatusPointer = '/catalogStatus';

  CatalogStateCopyWith get copyWith => _CatalogStateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CatalogState &&
        this.products == other.products &&
        this.catalogStatus == other.catalogStatus;
  }

  @override
  int get hashCode => Object.hashAll([products, catalogStatus]);

  @override
  String toString() =>
      'CatalogState(products: ${products}, catalogStatus: ${catalogStatus})';

  static ZorphyBoundaryResult<CatalogState> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CatalogState>(
        targetType: 'CatalogState',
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
        if (!<String>{'products', 'catalogStatus'}.contains(key)) {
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
    final Object? raw_products = rawMap['products'];
    final AsyncSlice<List<Product>>? _products =
        _boundaryAs<AsyncSlice<List<Product>>>(
          raw_products,
          productsPointer,
          violations,
        );
    final Object? raw_catalogStatus = rawMap['catalogStatus'];
    final AsyncSlice<String>? _catalogStatus = _boundaryAs<AsyncSlice<String>>(
      raw_catalogStatus,
      catalogStatusPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CatalogState>(
        targetType: 'CatalogState',
        violations: violations,
      );
    }
    return BoundaryOk<CatalogState>(
      CatalogState.fromTrusted(
        products: _products!,
        catalogStatus: _catalogStatus!,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CatalogState',
      );
    }
    final map = <String, Object?>{};
    map['products'] = this.products;
    map['catalogStatus'] = this.catalogStatus;
    return map;
  }

  static ZorphyBoundaryResult<CatalogState> fromJson(
    Map<String, dynamic> json,
  ) {
    return CatalogState.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CatalogState].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CatalogState, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      productsPointer => ZorphyLens<CatalogState, Object?>(
        path: productsPointer,
        get: (root) => root.products,
        set: (root, value) =>
            root.copyWith(products: value as AsyncSlice<List<Product>>),
      ),
      catalogStatusPointer => ZorphyLens<CatalogState, Object?>(
        path: catalogStatusPointer,
        get: (root) => root.catalogStatus,
        set: (root, value) =>
            root.copyWith(catalogStatus: value as AsyncSlice<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class CatalogStateCopyWith {
  CatalogState call({
    AsyncSlice<List<Product>>? products,
    AsyncSlice<String>? catalogStatus,
  });
}

final class _CatalogStateCopyWith implements CatalogStateCopyWith {
  const _CatalogStateCopyWith(this._value);

  final CatalogState _value;

  @override
  CatalogState call({
    Object? products,
    Object? catalogStatus,
  }) {
    _value;
    return CatalogState.fromTrusted(
      products: products == null
          ? _value.products
          : products as AsyncSlice<List<Product>>,
      catalogStatus: catalogStatus == null
          ? _value.catalogStatus
          : catalogStatus as AsyncSlice<String>,
    );
  }
}

final class CatalogStatePatch implements ZorphyPatch<CatalogState> {
  CatalogStatePatch({
    PatchValue<AsyncSlice<List<Product>>> products =
        const PatchValue.unchanged(),
    PatchValue<AsyncSlice<String>> catalogStatus = const PatchValue.unchanged(),
  }) : products = products,
       catalogStatus = catalogStatus;

  final PatchValue<AsyncSlice<List<Product>>> products;

  final PatchValue<AsyncSlice<String>> catalogStatus;

  CatalogStatePatch withProducts(AsyncSlice<List<Product>> value) {
    return CatalogStatePatch(
      products: PatchValue.set(value),
      catalogStatus: this.catalogStatus,
    );
  }

  CatalogStatePatch withCatalogStatus(AsyncSlice<String> value) {
    return CatalogStatePatch(
      products: this.products,
      catalogStatus: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return products.isUnchanged && catalogStatus.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.products.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CatalogState.productsPointer
            : '${CatalogState.productsPointer}$pointer',
      );
    }
    for (final pointer in this.catalogStatus.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CatalogState.catalogStatusPointer
            : '${CatalogState.catalogStatusPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CatalogState apply(covariant CatalogState target) {
    if (isEmpty) return target;
    return target.copyWith(
      products: this.products.isUnchanged
          ? target.products
          : this.products.valueOrNull,
      catalogStatus: this.catalogStatus.isUnchanged
          ? target.catalogStatus
          : this.catalogStatus.valueOrNull,
    );
  }

  @override
  CatalogStatePatch compose(ZorphyPatch<CatalogState> next) {
    if (next.isEmpty) return this;
    if (next is! CatalogStatePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CatalogStatePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CatalogStatePatch(
      products: next.products.isUnchanged ? this.products : next.products,
      catalogStatus: next.catalogStatus.isUnchanged
          ? this.catalogStatus
          : next.catalogStatus,
    );
  }

  @override
  CatalogStatePatch invert(CatalogState before) {
    return CatalogStatePatch(
      products: this.products.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.products),
      catalogStatus: this.catalogStatus.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.catalogStatus),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.products.isSet) wire['products'] = this.products.valueOrNull;
    if (this.catalogStatus.isSet)
      wire['catalogStatus'] = this.catalogStatus.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CatalogState',
      'patchKind': 'CatalogState',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CatalogStatePatch diff(
    CatalogState previous,
    CatalogState next,
  ) {
    if (identical(previous, next)) return CatalogStatePatch();
    final patch_products = previous.products != next.products
        ? PatchValue<AsyncSlice<List<Product>>>.set(next.products)
        : const PatchValue<AsyncSlice<List<Product>>>.unchanged();
    final patch_catalogStatus = previous.catalogStatus != next.catalogStatus
        ? PatchValue<AsyncSlice<String>>.set(next.catalogStatus)
        : const PatchValue<AsyncSlice<String>>.unchanged();
    return CatalogStatePatch(
      products: patch_products,
      catalogStatus: patch_catalogStatus,
    );
  }

  static ZorphyBoundaryResult<CatalogStatePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<AsyncSlice<List<Product>>>? productsValue;
    if (ops != null && ops.containsKey('products')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['products'],
        '$prefix/products',
        violations,
      );
      productsValue = (() {
        final productsDecoded = ZorphyPatchWire.as<AsyncSlice<List<Product>>>(
          rawValue,
          '$prefix/products',
          violations,
        );
        return productsDecoded == null
            ? null
            : PatchValue<AsyncSlice<List<Product>>>.set(productsDecoded);
      })();
    }
    PatchValue<AsyncSlice<String>>? catalogStatusValue;
    if (ops != null && ops.containsKey('catalogStatus')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['catalogStatus'],
        '$prefix/catalogStatus',
        violations,
      );
      catalogStatusValue = (() {
        final catalogStatusDecoded = ZorphyPatchWire.as<AsyncSlice<String>>(
          rawValue,
          '$prefix/catalogStatus',
          violations,
        );
        return catalogStatusDecoded == null
            ? null
            : PatchValue<AsyncSlice<String>>.set(catalogStatusDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CatalogStatePatch>(
        targetType: 'CatalogStatePatch',
        violations: violations,
      );
    }
    return BoundaryOk<CatalogStatePatch>(
      CatalogStatePatch(
        products:
            productsValue ??
            const PatchValue<AsyncSlice<List<Product>>>.unchanged(),
        catalogStatus:
            catalogStatusValue ??
            const PatchValue<AsyncSlice<String>>.unchanged(),
      ),
    );
  }
}

class CatalogStateMockData {
  CatalogStateMockData._();

  static CatalogState single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CatalogStateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'CatalogStateMockData has no seedable value: products is AsyncSlice<List<Product>>, which this emitter cannot seed',
    );
  }

  static CatalogState? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CatalogState> list({int count = 10}) {
    return List<CatalogState>.generate(count, (index) => single(seed: index));
  }
}

class CatalogStateWireFixtures {
  CatalogStateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CatalogStateMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('products'));
    maps.add(Map<String, Object?>.of(base)..remove('catalogStatus'));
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

/// Typed lenses over [CatalogState] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CatalogState.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CatalogStateLenses {
  const CatalogStateLenses();

  ZorphyLens<CatalogState, AsyncSlice<List<Product>>> get products =>
      const ZorphyLens<CatalogState, AsyncSlice<List<Product>>>(
        path: CatalogState.productsPointer,
        get: _getProducts,
        set: _setProducts,
      );

  static AsyncSlice<List<Product>> _getProducts(CatalogState root) =>
      root.products;

  static CatalogState _setProducts(
    CatalogState root,
    AsyncSlice<List<Product>> value,
  ) => root.copyWith(products: value);

  ZorphyLens<CatalogState, AsyncSlice<String>> get catalogStatus =>
      const ZorphyLens<CatalogState, AsyncSlice<String>>(
        path: CatalogState.catalogStatusPointer,
        get: _getCatalogStatus,
        set: _setCatalogStatus,
      );

  static AsyncSlice<String> _getCatalogStatus(CatalogState root) =>
      root.catalogStatus;

  static CatalogState _setCatalogStatus(
    CatalogState root,
    AsyncSlice<String> value,
  ) => root.copyWith(catalogStatus: value);
}
