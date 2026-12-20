part of '../../components/select.dart';

/// Controls the selection state of a [ShadSelect] widget.
///
/// It extends [ValueNotifier] to provide reactive updates when the selected
/// values change.
class ShadSelectController<T> extends ValueNotifier<Set<T>> {
  ShadSelectController({Set<T>? initialValue}) : super(initialValue ?? {});
}
