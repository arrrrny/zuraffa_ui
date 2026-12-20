part of '../../components/menubar.dart';

/// {@template ShadMenubarController}
/// The controller for managing the selected item of the menubar
/// {@endtemplate}
class ShadMenubarController extends ChangeNotifier {
  int? _selectedIndex;

  /// Returns the selected index of the menubar
  int? get selectedIndex => _selectedIndex;

  /// Sets the selected index of the menubar
  set selectedIndex(int? value) {
    if (_selectedIndex == value) return;
    _selectedIndex = value;
    notifyListeners();
  }
}
