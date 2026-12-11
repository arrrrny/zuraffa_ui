import 'package:flutter/widgets.dart';

/// The row an item template renders inside, exposed to its subtree.
///
/// A collection renderer wraps every row in this scope, so a nested node can
/// address the row's fields as `${item.<field>}` without the row having to be
/// threaded through every builder signature:
///
/// * display templates resolve `${item.price}` against [item];
/// * action intents resolve `${item.id}` through their `UiActionContext.item`;
/// * `visibleWhen` / `enabledWhen` expressions resolve it too.
///
/// The map is the row entity's wire form, so a field is addressed by the same
/// name the entity's `toWire` emits.
class ZfaItemScope extends InheritedWidget {
  /// Scopes [child] to one row.
  const ZfaItemScope({super.key, required this.item, required super.child});

  /// The current row, as field name → value.
  final Map<String, Object?> item;

  /// The nearest item scope, or `null` outside a collection row.
  static ZfaItemScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ZfaItemScope>();

  /// The nearest row map, empty outside a collection row.
  static Map<String, Object?> itemOf(BuildContext context) =>
      maybeOf(context)?.item ?? const <String, Object?>{};

  @override
  bool updateShouldNotify(ZfaItemScope oldWidget) =>
      !identical(item, oldWidget.item);
}

/// Reads a dot path out of [root]: `price`, `address.city`, `tags.0`.
///
/// A numeric segment indexes a list, mirroring the action template's
/// `${item.…}` addressing. An empty path is the whole map, and a path that
/// does not resolve answers `null`.
Object? readItemPath(Map<String, Object?> root, String path) {
  if (path.isEmpty) return root;
  Object? current = root;
  for (final segment in path.split('.')) {
    if (current is Map<Object?, Object?>) {
      current = current[segment];
    } else if (current is List) {
      final index = int.tryParse(segment);
      if (index == null || index < 0 || index >= current.length) return null;
      current = current[index];
    } else {
      return null;
    }
  }
  return current;
}
