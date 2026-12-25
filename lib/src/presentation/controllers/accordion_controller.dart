part of '../../components/accordion.dart';

/// {@template ShadAccordionController}
/// A controller for managing the state of a [ShadAccordion] widget.
///
/// Supports both single `ShadAccordionController` and multiple item expansion
/// modes `ShadAccordionController.multiple`.
/// {@endtemplate}
class ShadAccordionController<T> extends ValueNotifier<List<T>> {
  /// {@macro ShadAccordionController}
  ShadAccordionController([T? value])
    : _variant = ShadAccordionVariant.single,
      super(List<T>.unmodifiable([?value]));

  ShadAccordionController.multiple([List<T>? value])
    : _variant = ShadAccordionVariant.multiple,
      super(List<T>.unmodifiable(value ?? <T>[]));

  @override
  set value(List<T> newValue) {
    super.value = List<T>.unmodifiable(newValue);
  }

  final ShadAccordionVariant _variant;

  /// Toggles the expansion state of the item with the given value [v].
  ///
  /// In single mode, expands the item if it's not already expanded, or
  /// collapses it if it is. In multiple mode, adds or removes the item from the
  /// list of expanded items.
  void toggle(T v) {
    switch (_variant) {
      case ShadAccordionVariant.single:
        if (value.contains(v)) {
          value = <T>[];
        } else {
          value = <T>[v];
        }
      case ShadAccordionVariant.multiple:
        if (value.contains(v)) {
          value = value.toList()..remove(v);
        } else {
          value = value.toList()..add(v);
        }
    }
  }
}
