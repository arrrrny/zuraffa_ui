part of '../../components/toggle_group.dart';

/// Controls the selected values of a [ShadToggleGroup].
class ShadToggleGroupController<T> extends ValueNotifier<Set<T>> {
  ShadToggleGroupController({Set<T>? initialValue})
    : super(initialValue ?? <T>{});
}
