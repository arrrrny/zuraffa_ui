part of '../../components/context_menu.dart';

class ShadContextMenuItemController extends ChangeNotifier {
  ShadContextMenuItemController({
    required this.itemKey,
    bool hovered = false,
    bool focused = false,
  }) : _hovered = hovered,
       _focused = focused;

  bool _hovered = false;
  bool get hovered => _hovered;
  void setHovered(bool hovered) {
    if (hovered == _hovered) return;
    _hovered = hovered;
    notifyListeners();
  }

  bool _focused = false;
  bool get focused => _focused;
  void setFocused(bool focused) {
    if (focused == _focused) return;
    _focused = focused;
    notifyListeners();
  }

  final Key itemKey;

  /// Maps the item key to the item controller
  final Map<Key, ShadContextMenuItemController> items = {};

  bool get selected =>
      _hovered || _focused || items.values.any((e) => e.selected);

  void registerSubItem(ShadContextMenuItemController controller) {
    items[controller.itemKey] = controller;
  }

  void unregisterSubItem(ShadContextMenuItemController controller) {
    items.remove(controller.itemKey);
  }
}
