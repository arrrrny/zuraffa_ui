/// Localization keys and the catalog that resolves them (#167).
///
/// A projection never writes user-visible English into a node. It names a
/// [LocalizationKey], resolves it through a [LocalizationCatalog] supplied by
/// the host, and records the key on the document so a later locale switch can
/// re-project without re-scraping. A missing key fails closed instead of
/// leaking the key into the UI.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

/// One stable localization key, e.g. `listing.grid.title`.
@immutable
final class LocalizationKey {
  /// Creates a key.
  const LocalizationKey(this.value)
    : assert(value != '', 'a localization key must not be empty');

  /// The dotted key text.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is LocalizationKey && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

/// A key-to-template map with `{name}` placeholders.
final class LocalizationCatalog {
  /// Creates a catalog over [templates].
  const LocalizationCatalog(this.templates);

  /// The key-to-template map.
  final Map<String, String> templates;

  /// Whether [key] is known here.
  bool contains(LocalizationKey key) => templates.containsKey(key.value);

  /// Resolves [key] with [arguments], replacing every `{name}` placeholder.
  ///
  /// Throws a [StateError] for an unknown key and an [ArgumentError] for a
  /// placeholder with no matching argument: a half-substituted string in the
  /// UI is worse than a loud failure at projection time.
  String resolve(
    LocalizationKey key, [
    Map<String, Object?> arguments = const <String, Object?>{},
  ]) {
    final template = templates[key.value];
    if (template == null) {
      throw StateError('unknown localization key "${key.value}"');
    }
    return template.replaceAllMapped(RegExp(r'\{(\w+)\}'), (match) {
      final name = match.group(1)!;
      if (!arguments.containsKey(name)) {
        throw ArgumentError(
          'localization key "${key.value}" needs argument "$name"',
        );
      }
      return '${arguments[name]}';
    });
  }
}
