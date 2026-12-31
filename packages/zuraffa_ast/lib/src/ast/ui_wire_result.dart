/// The wire vocabulary shared by every v8 document primitive (#167).
///
/// One violation shape and one closed result type, so a projection, a node
/// codec and a patch decoder all report a malformed payload the same way: a
/// JSON-pointer [WireViolation.path], the [WireViolation.expected] shape,
/// what was [WireViolation.actual]ly there, and a stable
/// [WireViolation.code] a caller can switch on. Nothing here throws on
/// untrusted input; a failure is a [WireErr] the caller decides what to do
/// with.
library;

import 'dart:collection';

import 'package:zorphy_annotation/zorphy_annotation.dart';

/// One machine-readable defect found while reading an untrusted wire value.
@immutable
final class WireViolation {
  /// Creates a violation.
  const WireViolation({
    required this.path,
    required this.expected,
    required this.actual,
    this.code,
  });

  /// JSON-pointer to the offending value (`/root/children/0/contractId`).
  final String path;

  /// What the schema required there.
  final String expected;

  /// What the payload actually carried, as bounded text.
  final String actual;

  /// A stable, machine-readable reason, when one applies.
  final String? code;

  @override
  bool operator ==(Object other) =>
      other is WireViolation &&
      other.path == path &&
      other.expected == expected &&
      other.actual == actual &&
      other.code == code;

  @override
  int get hashCode => Object.hash(path, expected, actual, code);

  @override
  String toString() =>
      'WireViolation($path: expected $expected, got $actual'
      '${code == null ? '' : ' [$code]'})';
}

/// The all-or-nothing answer of a boundary read: [WireOk] or [WireErr].
sealed class WireResult<T> {
  const WireResult();

  /// Whether this is a [WireOk].
  bool get isOk => this is WireOk<T>;

  /// The decoded value when [isOk], otherwise `null`.
  T? get valueOrNull => switch (this) {
    WireOk<T>(:final value) => value,
    WireErr<T>() => null,
  };

  /// The decoded value, or a [StateError] naming every violation.
  T getOrThrow() => switch (this) {
    WireOk<T>(:final value) => value,
    final WireErr<T> err => throw StateError(
      'wire decode failed: ${err.violations.map((v) => v.path).join(', ')}',
    ),
  };
}

/// A value decoded in full.
final class WireOk<T> extends WireResult<T> {
  /// Wraps [value].
  const WireOk(this.value);

  /// The decoded value.
  final T value;
}

/// Every violation found; no partial value is ever returned.
final class WireErr<T> extends WireResult<T> {
  /// Wraps [violations].
  WireErr(List<WireViolation> violations)
    : violations = List<WireViolation>.unmodifiable(violations);

  /// The defects, in document order.
  final List<WireViolation> violations;
}

/// Whether [value] is JSON-safe: null, a finite number, a bool, a String, or
/// a List/Map of JSON-safe values with String keys.
///
/// The walk is iterative and bounded: a container nested deeper than
/// [maxDepth] (the document root is depth 0), or one that is already on the
/// current path (a cycle), answers `false` instead of recursing until the
/// stack overflows. Shared acyclic references are not cycles and stay safe.
bool isJsonSafe(Object? value, {int maxDepth = 64}) {
  final onPath = HashSet<Object>.identity();
  final stack = <_JsonFrame>[_JsonFrame(value, 0)];
  while (stack.isNotEmpty) {
    final frame = stack.removeLast();
    if (frame.leaving) {
      onPath.remove(frame.value);
      continue;
    }
    final current = frame.value;
    if (current is List || current is Map) {
      if (frame.depth > maxDepth) return false;
      final container = current!;
      if (!onPath.add(container)) return false;
      stack.add(_JsonFrame(container, frame.depth, leaving: true));
      if (current is List) {
        for (final item in current) {
          stack.add(_JsonFrame(item, frame.depth + 1));
        }
      } else {
        for (final entry in (current as Map).entries) {
          if (entry.key is! String) return false;
          stack.add(_JsonFrame(entry.value, frame.depth + 1));
        }
      }
      continue;
    }
    if (current == null || current is String || current is bool) continue;
    if (current is num) {
      if (current is double && !current.isFinite) return false;
      continue;
    }
    return false;
  }
  return true;
}

/// Structural equality over JSON values: lists compare item by item, maps
/// entry by entry (order aside), everything else with `==`.
///
/// Like [isJsonSafe] the walk is iterative and bounded, and unlike the old
/// depth-only walk it tracks identity: a container already on the current
/// path is a cycle, answered by identical on the pair — a cyclic value is
/// equal only to itself, which is what keeps [jsonValueHash] consistent with
/// this equality. A visit budget ([maxVisitedValues], one per container pair)
/// bounds the total work of a diamond DAG, where acyclic sharing would
/// otherwise re-walk the same subtree once per path and blow up
/// exponentially; a budget breach answers `false`. A container nested deeper
/// than [maxDepth] also answers `false`.
bool jsonValueEquals(
  Object? a,
  Object? b, {
  int maxDepth = 64,
  int maxVisitedValues = 50000,
}) {
  final onPath = <Object>{};
  final stack = <_EqualityFrame>[_EqualityFrame(a, b, 0)];
  var visited = 0;
  while (stack.isNotEmpty) {
    final frame = stack.removeLast();
    if (frame.leaving) {
      onPath.remove(frame.left);
      onPath.remove(frame.right);
      continue;
    }
    final left = frame.left;
    final right = frame.right;
    if (identical(left, right)) continue;
    if (left is List && right is List) {
      if (frame.depth > maxDepth) return false;
      if (!onPath.add(left) || !onPath.add(right)) {
        return identical(left, right);
      }
      if (left.length != right.length) return false;
      if (++visited > maxVisitedValues) return false;
      stack.add(_EqualityFrame.leave(left, right));
      for (var i = 0; i < left.length; i++) {
        stack.add(_EqualityFrame(left[i], right[i], frame.depth + 1));
      }
      continue;
    }
    if (left is Map && right is Map) {
      if (frame.depth > maxDepth) return false;
      if (!onPath.add(left) || !onPath.add(right)) {
        return identical(left, right);
      }
      if (left.length != right.length) return false;
      for (final entry in left.entries) {
        if (!right.containsKey(entry.key)) return false;
      }
      if (++visited > maxVisitedValues) return false;
      stack.add(_EqualityFrame.leave(left, right));
      for (final entry in left.entries) {
        stack.add(
          _EqualityFrame(entry.value, right[entry.key], frame.depth + 1),
        );
      }
      continue;
    }
    if (left != right) return false;
  }
  return true;
}

/// The structural hash matching [jsonValueEquals]: equal JSON values hash
/// equal, map order aside.
///
/// Bounded like [jsonValueEquals] and with the same identity tracking: a
/// container already on the current path is a cycle and hashes to a constant
/// (stopping that descent), and a visit budget ([maxVisitedValues]) breach
/// hashes to a constant. As with the depth bound, those can only make unequal
/// values collide, never make equal values disagree.
int jsonValueHash(
  Object? value, {
  int maxDepth = 64,
  int maxVisitedValues = 50000,
}) {
  final onPath = <Object>{};
  final results = <int>[];
  final stack = <Object>[_HashFrame.value(value, 0)];
  var visited = 0;
  while (stack.isNotEmpty) {
    final frame = stack.removeLast();
    if (frame is _HashLeave) {
      onPath.remove(frame.value);
      continue;
    }
    final f = frame as _HashFrame;
    switch (f.kind) {
      case _HashKind.value:
        final current = f.value;
        if (current is List) {
          if (f.depth > maxDepth) {
            results.add(0);
            continue;
          }
          if (onPath.contains(current)) {
            results.add(0); // cycle: constant, stop descending this path
            continue;
          }
          if (++visited > maxVisitedValues) {
            return 0; // budget: bounded constant
          }
          onPath.add(current);
          stack.add(_HashLeave(current));
          stack.add(_HashFrame.list(current.length));
          for (var i = current.length - 1; i >= 0; i--) {
            stack.add(_HashFrame.value(current[i], f.depth + 1));
          }
          continue;
        }
        if (current is Map) {
          if (f.depth > maxDepth) {
            results.add(0);
            continue;
          }
          if (onPath.contains(current)) {
            results.add(0); // cycle: constant, stop descending this path
            continue;
          }
          if (++visited > maxVisitedValues) {
            return 0; // budget: bounded constant
          }
          onPath.add(current);
          stack.add(_HashLeave(current));
          final keys = current.keys.toList(growable: false);
          stack.add(_HashFrame.map(keys));
          for (var i = keys.length - 1; i >= 0; i--) {
            stack.add(_HashFrame.value(current[keys[i]], f.depth + 1));
          }
          continue;
        }
        results.add(current.hashCode);
      case _HashKind.list:
        final start = results.length - f.count;
        final items = results.sublist(start);
        results.length = start;
        results.add(Object.hashAll(items));
      case _HashKind.map:
        final start = results.length - f.keys.length;
        var hash = 0;
        for (var i = 0; i < f.keys.length; i++) {
          hash ^= Object.hash(f.keys[i], results[start + i]);
        }
        results.length = start;
        results.add(hash);
    }
  }
  return results.single;
}

class _EqualityFrame {
  const _EqualityFrame(this.left, this.right, this.depth) : leaving = false;

  const _EqualityFrame.leave(this.left, this.right) : depth = 0, leaving = true;

  final Object? left;
  final Object? right;
  final int depth;
  final bool leaving;
}

enum _HashKind { value, list, map }

class _HashFrame {
  const _HashFrame.value(this.value, this.depth)
    : kind = _HashKind.value,
      count = 0,
      keys = const [];

  const _HashFrame.list(this.count)
    : kind = _HashKind.list,
      value = null,
      depth = 0,
      keys = const [];

  _HashFrame.map(this.keys)
    : kind = _HashKind.map,
      value = null,
      depth = 0,
      count = 0;

  final _HashKind kind;
  final Object? value;
  final int depth;
  final int count;
  final List<Object?> keys;
}

/// Leaves [value] on the hash path once its subtree is done.
class _HashLeave {
  const _HashLeave(this.value);

  final Object? value;
}

class _JsonFrame {
  const _JsonFrame(this.value, this.depth, {this.leaving = false});

  final Object? value;
  final int depth;
  final bool leaving;
}
