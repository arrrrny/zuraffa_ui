// The UiScreenDocument schema-version negotiation policy (ZUI-020).
//
// `schemaVersion` is the DOCUMENT protocol version carried in the payload,
// independent of the zorphy descriptor's own `schemaVersion` (which versions
// the codec envelope) and of `UiScreenLivePatchFrame.protocolVersion` (which
// versions the live-patch transport). One policy lives here so the boundary
// parser, the migration tool and the exported JSON Schema cannot disagree.
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_screen_document.dart';

/// The supported range of `UiScreenDocument.schemaVersion` values.
///
/// The policy mirrors the v7 `ShadNodeParser`: a document stamped with an
/// older version than the runtime is read through the same (additive) node
/// vocabulary, and a newer one is refused instead of being misparsed.
/// Writers always emit [current]; readers accept [minimum]..[current].
abstract final class UiScreenSchemaVersion {
  /// The newest document schema this runtime speaks.
  ///
  /// v8 is the release that first versions the `nodeType` document envelope;
  /// every writer (the renderer, the migration tool) stamps it.
  static const int current = 8;

  /// The oldest document schema this runtime still reads.
  static const int minimum = 1;

  /// The version the v7 `ShadNodeTree` documents carried before the
  /// migration; kept as a named constant so the migration can say what it
  /// came from instead of hard-coding `1`.
  static const int legacyV7 = 1;

  /// The human-readable supported range, `1..8`.
  static String get supportedRange => '$minimum..$current';

  /// The human-readable range for an explicit [minimum]/[maximum] pair.
  static String rangeDescription(int minimum, int maximum) =>
      'schemaVersion in $minimum..$maximum';

  /// Whether [version] is inside the supported range.
  static bool supports(int version) => version >= minimum && version <= current;

  /// Negotiates [raw] as a document schema version.
  ///
  /// Returns an empty list when [raw] is a supported integer, otherwise ONE
  /// [FieldViolation] at [path] with a machine-readable code:
  ///
  /// * `missing_schema_version` — `null`/absent;
  /// * `invalid_schema_version` — not an integer (a JSON double, a string…);
  /// * `unsupported_schema_version` — an integer outside [supportedRange].
  ///
  /// Never casts and never throws: a bad version is data to report.
  static List<FieldViolation> negotiate(
    Object? raw, {
    String path = UiScreenDocument.schemaVersionPointer,
  }) {
    if (raw == null) {
      return <FieldViolation>[
        FieldViolation(
          path: path,
          expected: 'integer schemaVersion',
          actual: 'absent',
          code: 'missing_schema_version',
        ),
      ];
    }
    if (raw is! int) {
      return <FieldViolation>[
        FieldViolation(
          path: path,
          expected: 'integer schemaVersion',
          actual: raw.runtimeType.toString(),
          code: 'invalid_schema_version',
        ),
      ];
    }
    if (!supports(raw)) {
      return <FieldViolation>[
        FieldViolation(
          path: path,
          expected: rangeDescription(minimum, current),
          actual: '$raw',
          code: 'unsupported_schema_version',
        ),
      ];
    }
    return const <FieldViolation>[];
  }
}
