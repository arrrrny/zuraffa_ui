import 'package:zuraffa_ui/src/utils/extensions/map.dart';
import 'package:zuraffa_ui/src/utils/extensions/set.dart';

/// Deep copy extension for List.
extension ListDeepCopyExtension on List<Object?> {
  /// Creates a deep copy of the list, including nested maps, lists, and sets.
  List<Object?> deepCopy([List<Object?>? list]) {
    final source = list ?? this;
    final copy = <Object?>[];

    for (final item in source) {
      switch (item) {
        case final Map<Object?, Object?> value:
          copy.add(value.deepCopy(value));
        case final List<Object?> value:
          copy.add(value.deepCopy(value));
        case final Set<Object?> value:
          copy.add(value.deepCopy(value));
        default:
          copy.add(item);
      }
    }
    return copy;
  }
}
