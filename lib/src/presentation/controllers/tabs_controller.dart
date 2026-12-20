part of '../../components/tabs.dart';

/// A controller for [ShadTabs] to manage tab selection.
///
/// Extends [ChangeNotifier] to provide reactive updates when the selected tab
/// changes.
class ShadTabsController<T> extends ChangeNotifier {
  /// Creates a [ShadTabsController] with an initial selected value.
  ShadTabsController({required T value}) : selected = value;

  T selected;

  /// Selects the given [value].
  ///
  /// Returns true if the value was changed, false otherwise.
  bool select(T value) {
    if (value == selected) return false;
    selected = value;
    notifyListeners();
    return true;
  }
}

/// A restorable version of [ShadTabsController] for state persistence.
///
/// Useful for maintaining tab selection across widget rebuilds and state
/// restoration.
class RestorableShadTabsController<T>
    extends RestorableChangeNotifier<ShadTabsController<T>> {
  /// Creates a [RestorableShadTabsController].
  factory RestorableShadTabsController({required T value}) =>
      RestorableShadTabsController.fromValue(value);

  /// Creates a [RestorableShadTabsController] from a given value.
  RestorableShadTabsController.fromValue(T value) : selected = value;

  T selected;

  @override
  ShadTabsController<T> createDefaultValue() {
    return ShadTabsController<T>(value: selected);
  }

  @override
  ShadTabsController<T> fromPrimitives(Object? data) {
    return ShadTabsController<T>(value: data! as T);
  }

  @override
  Object? toPrimitives() {
    return selected;
  }
}
