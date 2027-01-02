// dart format width=80
part of 'product.dart';

// ignore_for_file: type=lint
final class Product
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Product.fromTrusted({
    required this.sku,
    required this.name,
    required this.price,
    required this.inStock,
    required this.compareAtPrice,
  });

  final String sku;

  final String name;

  final double price;

  final bool inStock;

  final double compareAtPrice;

  static const ProductLenses lenses = ProductLenses();

  static const ZorphySingleKeyDescriptor<Product> descriptor =
      _ProductDescriptor._();

  static const String skuPointer = '/sku';

  static const String namePointer = '/name';

  static const String pricePointer = '/price';

  static const String inStockPointer = '/inStock';

  static const String compareAtPricePointer = '/compareAtPrice';

  ProductCopyWith get copyWith => _ProductCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        this.sku == other.sku &&
        this.name == other.name &&
        this.price == other.price &&
        this.inStock == other.inStock &&
        this.compareAtPrice == other.compareAtPrice;
  }

  @override
  int get hashCode =>
      Object.hashAll([sku, name, price, inStock, compareAtPrice]);

  @override
  String toString() =>
      'Product(sku: ${sku}, name: ${name}, price: ${price}, inStock: ${inStock}, compareAtPrice: ${compareAtPrice})';

  String get principalKey => sku;

  static ZorphyBoundaryResult<Product> fromWire(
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
      return BoundaryErr<Product>(
        targetType: 'Product',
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
          'sku',
          'name',
          'price',
          'inStock',
          'compareAtPrice',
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
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_price = rawMap['price'];
    final double? _price = _boundaryDouble(raw_price, pricePointer, violations);
    final Object? raw_inStock = rawMap['inStock'];
    final bool? _inStock = _boundaryAs<bool>(
      raw_inStock,
      inStockPointer,
      violations,
    );
    final Object? raw_compareAtPrice = rawMap['compareAtPrice'];
    final double? _compareAtPrice = _boundaryDouble(
      raw_compareAtPrice,
      compareAtPricePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Product>(
        targetType: 'Product',
        violations: violations,
      );
    }
    return BoundaryOk<Product>(
      Product.fromTrusted(
        sku: _sku!,
        name: _name!,
        price: _price!,
        inStock: _inStock!,
        compareAtPrice: _compareAtPrice!,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Product',
      );
    }
    final map = <String, Object?>{};
    map['sku'] = this.sku;
    map['name'] = this.name;
    map['price'] = this.price;
    map['inStock'] = this.inStock;
    map['compareAtPrice'] = this.compareAtPrice;
    return map;
  }

  static ZorphyBoundaryResult<Product> fromJson(Map<String, dynamic> json) {
    return Product.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Product].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Product, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      skuPointer => ZorphyLens<Product, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      namePointer => ZorphyLens<Product, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      pricePointer => ZorphyLens<Product, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as double),
      ),
      inStockPointer => ZorphyLens<Product, Object?>(
        path: inStockPointer,
        get: (root) => root.inStock,
        set: (root, value) => root.copyWith(inStock: value as bool),
      ),
      compareAtPricePointer => ZorphyLens<Product, Object?>(
        path: compareAtPricePointer,
        get: (root) => root.compareAtPrice,
        set: (root, value) => root.copyWith(compareAtPrice: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductCopyWith {
  Product call({
    String? sku,
    String? name,
    double? price,
    bool? inStock,
    double? compareAtPrice,
  });
}

final class _ProductCopyWith implements ProductCopyWith {
  const _ProductCopyWith(this._value);

  final Product _value;

  @override
  Product call({
    Object? sku,
    Object? name,
    Object? price,
    Object? inStock,
    Object? compareAtPrice,
  }) {
    _value;
    return Product.fromTrusted(
      sku: sku == null ? _value.sku : sku as String,
      name: name == null ? _value.name : name as String,
      price: price == null ? _value.price : price as double,
      inStock: inStock == null ? _value.inStock : inStock as bool,
      compareAtPrice: compareAtPrice == null
          ? _value.compareAtPrice
          : compareAtPrice as double,
    );
  }
}

final class ProductPatch implements ZorphyPatch<Product> {
  ProductPatch({
    PatchValue<String> sku = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<double> price = const PatchValue.unchanged(),
    PatchValue<bool> inStock = const PatchValue.unchanged(),
    PatchValue<double> compareAtPrice = const PatchValue.unchanged(),
  }) : sku = sku,
       name = name,
       price = price,
       inStock = inStock,
       compareAtPrice = compareAtPrice;

  final PatchValue<String> sku;

  final PatchValue<String> name;

  final PatchValue<double> price;

  final PatchValue<bool> inStock;

  final PatchValue<double> compareAtPrice;

  ProductPatch withSku(String value) {
    return ProductPatch(
      sku: PatchValue.set(value),
      name: this.name,
      price: this.price,
      inStock: this.inStock,
      compareAtPrice: this.compareAtPrice,
    );
  }

  ProductPatch withName(String value) {
    return ProductPatch(
      sku: this.sku,
      name: PatchValue.set(value),
      price: this.price,
      inStock: this.inStock,
      compareAtPrice: this.compareAtPrice,
    );
  }

  ProductPatch withPrice(double value) {
    return ProductPatch(
      sku: this.sku,
      name: this.name,
      price: PatchValue.set(value),
      inStock: this.inStock,
      compareAtPrice: this.compareAtPrice,
    );
  }

  ProductPatch withInStock(bool value) {
    return ProductPatch(
      sku: this.sku,
      name: this.name,
      price: this.price,
      inStock: PatchValue.set(value),
      compareAtPrice: this.compareAtPrice,
    );
  }

  ProductPatch withCompareAtPrice(double value) {
    return ProductPatch(
      sku: this.sku,
      name: this.name,
      price: this.price,
      inStock: this.inStock,
      compareAtPrice: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return sku.isUnchanged &&
        name.isUnchanged &&
        price.isUnchanged &&
        inStock.isUnchanged &&
        compareAtPrice.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.sku.changedPaths) {
      paths.add(
        pointer.isEmpty ? Product.skuPointer : '${Product.skuPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.namePointer
            : '${Product.namePointer}$pointer',
      );
    }
    for (final pointer in this.price.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.pricePointer
            : '${Product.pricePointer}$pointer',
      );
    }
    for (final pointer in this.inStock.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.inStockPointer
            : '${Product.inStockPointer}$pointer',
      );
    }
    for (final pointer in this.compareAtPrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.compareAtPricePointer
            : '${Product.compareAtPricePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Product apply(covariant Product target) {
    if (isEmpty) return target;
    return target.copyWith(
      sku: this.sku.isUnchanged ? target.sku : this.sku.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      price: this.price.isUnchanged ? target.price : this.price.valueOrNull,
      inStock: this.inStock.isUnchanged
          ? target.inStock
          : this.inStock.valueOrNull,
      compareAtPrice: this.compareAtPrice.isUnchanged
          ? target.compareAtPrice
          : this.compareAtPrice.valueOrNull,
    );
  }

  @override
  ProductPatch compose(ZorphyPatch<Product> next) {
    if (next.isEmpty) return this;
    if (next is! ProductPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductPatch(
      sku: next.sku.isUnchanged ? this.sku : next.sku,
      name: next.name.isUnchanged ? this.name : next.name,
      price: next.price.isUnchanged ? this.price : next.price,
      inStock: next.inStock.isUnchanged ? this.inStock : next.inStock,
      compareAtPrice: next.compareAtPrice.isUnchanged
          ? this.compareAtPrice
          : next.compareAtPrice,
    );
  }

  @override
  ProductPatch invert(Product before) {
    return ProductPatch(
      sku: this.sku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sku),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      price: this.price.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.price),
      inStock: this.inStock.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.inStock),
      compareAtPrice: this.compareAtPrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.compareAtPrice),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.sku.isSet) wire['sku'] = this.sku.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.price.isSet) wire['price'] = this.price.valueOrNull;
    if (this.inStock.isSet) wire['inStock'] = this.inStock.valueOrNull;
    if (this.compareAtPrice.isSet)
      wire['compareAtPrice'] = this.compareAtPrice.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Product',
      'patchKind': 'Product',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductPatch diff(
    Product previous,
    Product next,
  ) {
    if (identical(previous, next)) return ProductPatch();
    final patch_sku = previous.sku != next.sku
        ? PatchValue<String>.set(next.sku)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_price = previous.price != next.price
        ? PatchValue<double>.set(next.price)
        : const PatchValue<double>.unchanged();
    final patch_inStock = previous.inStock != next.inStock
        ? PatchValue<bool>.set(next.inStock)
        : const PatchValue<bool>.unchanged();
    final patch_compareAtPrice = previous.compareAtPrice != next.compareAtPrice
        ? PatchValue<double>.set(next.compareAtPrice)
        : const PatchValue<double>.unchanged();
    return ProductPatch(
      sku: patch_sku,
      name: patch_name,
      price: patch_price,
      inStock: patch_inStock,
      compareAtPrice: patch_compareAtPrice,
    );
  }

  static ZorphyBoundaryResult<ProductPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? skuValue;
    if (ops != null && ops.containsKey('sku')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sku'],
        '$prefix/sku',
        violations,
      );
      skuValue = (() {
        final skuDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sku',
          violations,
        );
        return skuDecoded == null ? null : PatchValue<String>.set(skuDecoded);
      })();
    }
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
      })();
    }
    PatchValue<double>? priceValue;
    if (ops != null && ops.containsKey('price')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['price'],
        '$prefix/price',
        violations,
      );
      priceValue = (() {
        final priceDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/price',
          violations,
        );
        return priceDecoded == null
            ? null
            : PatchValue<double>.set(priceDecoded);
      })();
    }
    PatchValue<bool>? inStockValue;
    if (ops != null && ops.containsKey('inStock')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['inStock'],
        '$prefix/inStock',
        violations,
      );
      inStockValue = (() {
        final inStockDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/inStock',
          violations,
        );
        return inStockDecoded == null
            ? null
            : PatchValue<bool>.set(inStockDecoded);
      })();
    }
    PatchValue<double>? compareAtPriceValue;
    if (ops != null && ops.containsKey('compareAtPrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['compareAtPrice'],
        '$prefix/compareAtPrice',
        violations,
      );
      compareAtPriceValue = (() {
        final compareAtPriceDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/compareAtPrice',
          violations,
        );
        return compareAtPriceDecoded == null
            ? null
            : PatchValue<double>.set(compareAtPriceDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductPatch>(
        targetType: 'ProductPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductPatch>(
      ProductPatch(
        sku: skuValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        price: priceValue ?? const PatchValue<double>.unchanged(),
        inStock: inStockValue ?? const PatchValue<bool>.unchanged(),
        compareAtPrice:
            compareAtPriceValue ?? const PatchValue<double>.unchanged(),
      ),
    );
  }
}

class ProductMockData {
  ProductMockData._();

  static Product single({
    int seed = 0,
    int depth = 0,
  }) {
    return Product.fromTrusted(
      sku: 'sku-${seed}',
      name: 'name-${seed}',
      price: (seed % 97 + 601).toDouble() + 0.5,
      inStock: (seed + 961) % 2 == 0,
      compareAtPrice: (seed % 97 + 553).toDouble() + 0.5,
    );
  }

  static Product? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Product> list({int count = 10}) {
    return List<Product>.generate(count, (index) => single(seed: index));
  }

  static ProductPatch samplePatch() {
    var patch = ProductPatch();
    patch = patch.withSku('sku-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withPrice((0 % 97 + 601).toDouble() + 0.5);
    patch = patch.withInStock((0 + 961) % 2 == 0);
    patch = patch.withCompareAtPrice((0 % 97 + 553).toDouble() + 0.5);
    return patch;
  }
}

class ProductWireFixtures {
  ProductWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..['price'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('inStock'));
    maps.add(Map<String, Object?>.of(base)..['inStock'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('compareAtPrice'));
    maps.add(
      Map<String, Object?>.of(base)..['compareAtPrice'] = 'not-a-number',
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [Product] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Product.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductLenses {
  const ProductLenses();

  ZorphyLens<Product, String> get sku => const ZorphyLens<Product, String>(
    path: Product.skuPointer,
    get: _getSku,
    set: _setSku,
  );

  static String _getSku(Product root) => root.sku;

  static Product _setSku(
    Product root,
    String value,
  ) => root.copyWith(sku: value);

  ZorphyLens<Product, String> get name => const ZorphyLens<Product, String>(
    path: Product.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Product root) => root.name;

  static Product _setName(
    Product root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<Product, double> get price => const ZorphyLens<Product, double>(
    path: Product.pricePointer,
    get: _getPrice,
    set: _setPrice,
  );

  static double _getPrice(Product root) => root.price;

  static Product _setPrice(
    Product root,
    double value,
  ) => root.copyWith(price: value);

  ZorphyLens<Product, bool> get inStock => const ZorphyLens<Product, bool>(
    path: Product.inStockPointer,
    get: _getInStock,
    set: _setInStock,
  );

  static bool _getInStock(Product root) => root.inStock;

  static Product _setInStock(
    Product root,
    bool value,
  ) => root.copyWith(inStock: value);

  ZorphyLens<Product, double> get compareAtPrice =>
      const ZorphyLens<Product, double>(
        path: Product.compareAtPricePointer,
        get: _getCompareAtPrice,
        set: _setCompareAtPrice,
      );

  static double _getCompareAtPrice(Product root) => root.compareAtPrice;

  static Product _setCompareAtPrice(
    Product root,
    double value,
  ) => root.copyWith(compareAtPrice: value);
}

/// Typed field descriptors over [Product] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductFields.all`.
abstract final class ProductFields {
  static const ZorphyField<Product, String> sku = ZorphyField<Product, String>(
    name: 'sku',
    jsonKey: 'sku',
    pointer: Product.skuPointer,
    get: _getSku,
    set: _setSku,
  );

  static const ZorphyField<Product, String> name = ZorphyField<Product, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Product.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Product, double> price =
      ZorphyField<Product, double>(
        name: 'price',
        jsonKey: 'price',
        pointer: Product.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<Product, bool> inStock = ZorphyField<Product, bool>(
    name: 'inStock',
    jsonKey: 'inStock',
    pointer: Product.inStockPointer,
    get: _getInStock,
    set: _setInStock,
  );

  static const ZorphyField<Product, double> compareAtPrice =
      ZorphyField<Product, double>(
        name: 'compareAtPrice',
        jsonKey: 'compareAtPrice',
        pointer: Product.compareAtPricePointer,
        get: _getCompareAtPrice,
        set: _setCompareAtPrice,
      );

  static final List<ZorphyField<Product, Object?>> all = List.unmodifiable(
    [
      sku.asObject,
      name.asObject,
      price.asObject,
      inStock.asObject,
      compareAtPrice.asObject,
    ],
  );

  static String _getSku(Product root) => root.sku;

  static Product _setSku(
    Product root,
    String value,
  ) => root.copyWith(sku: value);

  static String _getName(Product root) => root.name;

  static Product _setName(
    Product root,
    String value,
  ) => root.copyWith(name: value);

  static double _getPrice(Product root) => root.price;

  static Product _setPrice(
    Product root,
    double value,
  ) => root.copyWith(price: value);

  static bool _getInStock(Product root) => root.inStock;

  static Product _setInStock(
    Product root,
    bool value,
  ) => root.copyWith(inStock: value);

  static double _getCompareAtPrice(Product root) => root.compareAtPrice;

  static Product _setCompareAtPrice(
    Product root,
    double value,
  ) => root.copyWith(compareAtPrice: value);
}

/// The reflection-free descriptor for [Product] (issue #251).
final class _ProductDescriptor
    implements
        ZorphySingleKeyDescriptor<Product>,
        ZorphyPatchWireDecodable<Product>,
        ZorphyKeyMapDigestible<Product>,
        ZorphySingleKeyDigestible<Product> {
  const _ProductDescriptor._();

  static final List<ZorphyDescriptorField<Product, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Product, Object?>(
      'sku',
      (entity) => entity.sku,
      (entity, value) => entity.copyWith(sku: value as String),
    )),
    (ZorphyDescriptorField<Product, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Product, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as double),
    )),
    (ZorphyDescriptorField<Product, Object?>(
      'inStock',
      (entity) => entity.inStock,
      (entity, value) => entity.copyWith(inStock: value as bool),
    )),
    (ZorphyDescriptorField<Product, Object?>(
      'compareAtPrice',
      (entity) => entity.compareAtPrice,
      (entity, value) => entity.copyWith(compareAtPrice: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Product.skuPointer,
    Product.namePointer,
    Product.pricePointer,
    Product.inStockPointer,
    Product.compareAtPricePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Product.skuPointer,
    Product.namePointer,
    Product.pricePointer,
    Product.inStockPointer,
    Product.compareAtPricePointer,
  ];

  String get typeName {
    return 'Product';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Product, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Product, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Product, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Product entity) {
    return <String, Object?>{'sku': entity.sku};
  }

  ZorphyBoundaryResult<void> validateKey(Product entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Product',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Product entity) {
    return _keySegment(
      'sku',
      entity.sku,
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
      throw ArgumentError.value(key, 'sku', 'expected String');
    }
    return _keySegment('sku', key);
  }

  Object? keyComponent(
    Product entity,
    String field,
  ) {
    switch (field) {
      case 'sku':
        return entity.sku;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['sku'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Product.skuPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Product',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Product, Object?>> get fields {
    return [
      ZorphyDescriptorField<Product, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      ZorphyDescriptorField<Product, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Product, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as double),
      ),
      ZorphyDescriptorField<Product, Object?>(
        'inStock',
        (entity) => entity.inStock,
        (entity, value) => entity.copyWith(inStock: value as bool),
      ),
      ZorphyDescriptorField<Product, Object?>(
        'compareAtPrice',
        (entity) => entity.compareAtPrice,
        (entity, value) => entity.copyWith(compareAtPrice: value as double),
      ),
    ];
  }

  List<ZorphyIndex<Product>> get indexes {
    return const <ZorphyIndex<Product>>[];
  }

  ZorphyPatch<Product> diff(
    Product previous,
    Product next,
  ) {
    return ProductPatch.diff(previous, next);
  }

  Product applyPatch(
    Product entity,
    ZorphyPatch<Product> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Product entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Product> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Product.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyBoundaryResult<ZorphyPatch<Product>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Product>>>(
          (value) => BoundaryOk<ZorphyPatch<Product>>(value),
          (error) => BoundaryErr<ZorphyPatch<Product>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('sku', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Product entity) {
    return entity.sku;
  }

  ZorphyDescriptorField<Product, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Product> a,
    ZorphyPatch<Product> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Product> composePatches(
    ZorphyPatch<Product> base,
    ZorphyPatch<Product> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Product, Object?>? _descriptorByPointer(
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
