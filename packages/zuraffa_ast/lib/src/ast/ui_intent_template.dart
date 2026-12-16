/// A typed intent template carried by an interactive node (#167).
///
/// A v8 node models an action as wire data, never as a closure: it carries an
/// intent as a map the host's action dispatcher turns into a real intent.
/// This class is the typed form of that map: a non-empty `name` plus
/// JSON-safe `arguments`, so a projection builds and reads it without
/// passing a raw
/// dynamic map around. It is the non-interpolating sibling of
/// `UiActionTemplate`: references are resolved by the dispatcher, not here.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_wire_result.dart';

/// One wire intent template: `{'intent': <name>, …arguments}`.
@immutable
final class IntentTemplate {
  /// Creates a template.
  IntentTemplate(String name, [Map<String, Object?> arguments = const {}])
    : name = name,
      arguments = Map<String, Object?>.unmodifiable(arguments) {
    if (name.isEmpty) {
      throw ArgumentError.value(
        name,
        'name',
        'an intent name must not be empty',
      );
    }
    if (!isJsonSafe(arguments)) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'intent arguments must be JSON-safe',
      );
    }
    if (arguments.containsKey('intent')) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        "the 'intent' key is reserved for the template name",
      );
    }
  }

  /// The intent name the dispatcher resolves.
  final String name;

  /// JSON-safe arguments carried beside the name.
  final Map<String, Object?> arguments;

  /// The wire map the node serializes.
  Map<String, Object?> toWire() => <String, Object?>{
    'intent': name,
    ...arguments,
  };

  /// Decodes [raw], reporting every defect rather than throwing.
  static IntentTemplate? fromWire(
    Object? raw,
    String path,
    List<WireViolation> violations,
  ) {
    if (raw is! Map) {
      violations.add(
        WireViolation(
          path: path,
          expected: 'Map<String, Object?>',
          actual: raw.runtimeType.toString(),
          code: 'invalid_intent_template',
        ),
      );
      return null;
    }
    final map = <String, Object?>{};
    for (final entry in raw.entries) {
      if (entry.key is! String) {
        violations.add(
          WireViolation(
            path: path,
            expected: 'string intent-template keys',
            actual: entry.key.runtimeType.toString(),
            code: 'invalid_intent_template',
          ),
        );
        return null;
      }
      if (!isJsonSafe(entry.value)) {
        violations.add(
          WireViolation(
            path: '$path/${Uri.encodeComponent(entry.key as String)}',
            expected: 'JSON-safe intent argument',
            actual: entry.value.runtimeType.toString(),
            code: 'invalid_intent_argument',
          ),
        );
        return null;
      }
      map[entry.key as String] = entry.value;
    }
    final name = map['intent'];
    if (name is! String || name.isEmpty) {
      violations.add(
        WireViolation(
          path: '$path/intent',
          expected: 'non-empty String',
          actual: name == null ? 'absent' : name.runtimeType.toString(),
          code: 'missing_intent_name',
        ),
      );
      return null;
    }
    map.remove('intent');
    return IntentTemplate(name, map);
  }

  @override
  bool operator ==(Object other) =>
      other is IntentTemplate &&
      other.name == name &&
      _valueEquals(other.arguments, arguments);

  @override
  int get hashCode => Object.hash(name, _valueHash(arguments));

  @override
  String toString() => 'IntentTemplate($name, $arguments)';

  /// Structural equality over JSON-safe values, so a nested map or list
  /// compares by content instead of identity.
  static bool _valueEquals(Object? a, Object? b) {
    if (identical(a, b)) return true;
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final entry in a.entries) {
        if (!b.containsKey(entry.key)) return false;
        if (!_valueEquals(entry.value, b[entry.key])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_valueEquals(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }

  /// A structural hash matching [_valueEquals].
  static int _valueHash(Object? value) {
    if (value is Map) {
      final entries = value.entries.toList()
        ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
      return Object.hashAll(
        entries.map(
          (entry) => Object.hash('${entry.key}', _valueHash(entry.value)),
        ),
      );
    }
    if (value is List) {
      return Object.hashAll(value.map(_valueHash));
    }
    return value.hashCode;
  }
}
