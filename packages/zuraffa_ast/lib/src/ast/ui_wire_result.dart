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

class _JsonFrame {
  const _JsonFrame(this.value, this.depth, {this.leaving = false});

  final Object? value;
  final int depth;
  final bool leaving;
}
