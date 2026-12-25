import 'package:zuraffa_ui/src/utils/extensions/list.dart';
import 'package:zuraffa_ui/src/utils/extensions/map.dart';

/// Deep copy extension for Set.
extension SetDeepCopyExtension on Set<Object?> {
  /// Creates a deep copy of the set, including nested maps, lists, and sets.
  Set<Object?> deepCopy([Set<Object?>? list]) {
    final source = list ?? this;
    final copy = <Object?>{};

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
