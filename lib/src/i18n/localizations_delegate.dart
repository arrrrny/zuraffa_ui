import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/i18n/strings.g.dart';

/// Flutter localizations delegate for [ShadLocalizationsData].
///
/// Automatically added by `ShadApp`. Consumers can also provide it manually
/// through `WidgetsApp.localizationsDelegates`.
class GlobalShadLocalizations
    extends LocalizationsDelegate<ShadLocalizationsData> {
  const GlobalShadLocalizations();

  /// The singleton instance of this delegate.
  static const GlobalShadLocalizations delegate = GlobalShadLocalizations();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ShadLocalizationsData> load(Locale locale) {
    // Two-pass: prefer exact language+country match, fall back to
    // language-only, then to English.
    final exact = ShadLocale.values.where((l) {
      return l.languageCode == locale.languageCode &&
          l.countryCode == locale.countryCode;
    }).firstOrNull;
    final match =
        exact ??
        ShadLocale.values
            .where((l) => l.languageCode == locale.languageCode)
            .firstOrNull ??
        ShadLocale.en;

    // The base locale is compiled into this library and never deferred, so it
    // resolves synchronously and the first frame keeps its localizations.
    if (match == ShadLocale.en) {
      return SynchronousFuture<ShadLocalizationsData>(match.buildSync());
    }
    // Every other locale is a deferred library (#177): `buildSync()` throws
    // until it is loaded, so load through `build()`. A failed load (offline,
    // or a tab left open across a deploy) must not leave the app frameless:
    // Flutter defers the first frame for an async delegate and only releases
    // it on success, so fall back to the base locale, which is compiled in.
    return loadDeferred(match).onError((_, _) => ShadLocale.en.buildSync());
  }

  /// Loads [locale]'s deferred strings.
  ///
  /// Exposed for tests: a test overrides this to force the failed-load path
  /// without needing a real chunk fetch to fail.
  @visibleForTesting
  Future<ShadLocalizationsData> loadDeferred(ShadLocale locale) =>
      locale.build();

  @override
  bool shouldReload(GlobalShadLocalizations old) => false;
}

/// Provides access to [ShadLocalizationsData] from the widget tree.
///
/// Usage:
/// ```dart
/// final l = ShadLocalizations.of(context);
/// ```
abstract class ShadLocalizations {
  /// Returns the [ShadLocalizationsData] for the nearest [Localizations]
  /// ancestor.
  ///
  /// Falls back to English when no delegate is found in the widget tree.
  static ShadLocalizationsData of(BuildContext context) {
    final data = Localizations.of<ShadLocalizationsData>(
      context,
      ShadLocalizationsData,
    );
    return data ?? ShadLocalizationsData();
  }
}
