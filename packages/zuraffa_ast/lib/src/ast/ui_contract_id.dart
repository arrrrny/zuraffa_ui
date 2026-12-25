/// A stable component-contract identity for v8 UI documents (#167).
///
/// A contract id is derived only from what a node *is* (namespace, screen,
/// role and the identity of the row it shows), never from its position in a
/// list or from a counter. Reordering a grid, inserting an item or applying a
/// price patch therefore leaves every surviving id unchanged, which is what
/// makes a patch addressable and a golden document comparable across
/// revisions.
///
/// The canonical form is dotted segments (`zikzak.shell.navigation.rail`).
/// [ContractId.parse] enforces the structural rules every consumer needs
/// (at least two non-empty segments, no whitespace or control characters);
/// the stricter lowercase-kebab style some apps adopt is exposed as
/// `isKebabCase` rather than enforced, because an id built by
/// [ContractId.of] percent-encodes its identity parts and is still a valid
/// contract id.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

/// One stable contract identity.
@immutable
final class ContractId implements Comparable<ContractId> {
  /// Parses [value] as a dotted contract id.
  ///
  /// Throws an [ArgumentError] for an empty id, a single segment, an empty
  /// segment, or a segment carrying whitespace or control characters.
  factory ContractId.parse(String value) {
    final segments = value.split('.');
    if (segments.length < 2) {
      throw ArgumentError.value(
        value,
        'value',
        'a contract id needs at least two dotted segments',
      );
    }
    for (final segment in segments) {
      _checkSegment(segment, value, 'value');
    }
    return ContractId._(value, List<String>.unmodifiable(segments));
  }

  /// Builds `<namespace>.<screen>.<role>.<identity…>`.
  ///
  /// Every part is percent-encoded and `.` is encoded as `%2E`, so the
  /// separator is unambiguous whatever text a screen, role or identity part
  /// carries.
  factory ContractId.of({
    required String namespace,
    required String screen,
    required String role,
    Iterable<Object> identity = const <Object>[],
  }) {
    final parts = <String>[
      namespace,
      screen,
      role,
      for (final part in identity) '$part',
    ];
    final segments = <String>[];
    for (final part in parts) {
      if (part.isEmpty) {
        throw ArgumentError.value(
          part,
          'part',
          'a contract id part must not be empty',
        );
      }
      segments.add(Uri.encodeComponent(part).replaceAll('.', '%2E'));
    }
    return ContractId._(
      segments.join('.'),
      List<String>.unmodifiable(segments),
    );
  }

  const ContractId._(this.value, this.segments);

  static final RegExp _kebab = RegExp(r'^[a-z][a-z0-9-]*$');
  static final RegExp _forbidden = RegExp(r'[\s\x00-\x1F\x7F]');

  /// The canonical dotted form.
  final String value;

  /// The dotted segments, first segment first.
  final List<String> segments;

  /// The top-level namespace.
  String get namespace => segments.first;

  /// Whether every segment is lowercase kebab-case.
  bool get isKebabCase => segments.every(_kebab.hasMatch);

  /// A new id under this one, one segment deeper.
  ContractId child(String segment) {
    _checkSegment(segment, segment, 'segment');
    if (segment.contains('.')) {
      throw ArgumentError.value(
        segment,
        'segment',
        'must be one segment; use ContractId.parse for a dotted id',
      );
    }
    return ContractId.parse('$value.$segment');
  }

  /// Whether [other] is this id or lives beneath it.
  bool contains(ContractId other) =>
      other.value == value || other.value.startsWith('$value.');

  @override
  int compareTo(ContractId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) => other is ContractId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;

  static void _checkSegment(String segment, String value, String name) {
    if (segment.isEmpty) {
      throw ArgumentError.value(value, name, 'has an empty segment');
    }
    if (_forbidden.hasMatch(segment)) {
      throw ArgumentError.value(
        value,
        name,
        'a segment carries whitespace or a control character',
      );
    }
  }
}
