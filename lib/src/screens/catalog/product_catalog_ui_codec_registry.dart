/// The codec registry shipped beside `product_catalog_screen.json`.
///
/// The screen document is a contract, and this map is its other half: every
/// `contractId` the document renders resolves here to the node type that
/// renders it. `test/screens/product_catalog_screen_contract_test.dart`
/// loads both, so a document node without a codec (or a dead codec entry)
/// fails the build instead of silently rendering nothing at runtime.
library;

/// The contract-id to node-type registry of the shipped product catalog
/// screen.
class ProductCatalogUiCodecRegistry {
  const ProductCatalogUiCodecRegistry._();

  /// `contractId` -> `nodeType`, exactly the set the screen document renders.
  static const Map<String, String> codecs = <String, String>{
    'catalog.screen': 'zfa_responsive_scaffold_node',
    'catalog.appbar': 'zfa_row_node',
    'catalog.appbar.title': 'zfa_text_node',
    'catalog.appbar.badge': 'zfa_badge_node',
    'catalog.body': 'zfa_column_node',
    'catalog.status': 'zfa_text_node',
    'catalog.products': 'collection_ui_node',
    'catalog.products.item.name': 'zfa_text_node',
    'catalog.draft.price': 'zfa_price_tag_node',
    'catalog.draft.name': 'interactive_ui_node',
  };
}
