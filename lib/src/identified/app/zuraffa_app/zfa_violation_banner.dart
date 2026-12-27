part of '../zuraffa_app.dart';

class _ZfaViolationBanner extends StatelessWidget {
  const _ZfaViolationBanner({required this.violations});

  final List<ZfaContractViolation> violations;

  @override
  Widget build(BuildContext context) {
    final directionality = Directionality.maybeOf(context);
    Widget banner = ColoredBox(
      color: const Color(0xCCB3261E),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Zfa contract violation (${violations.length})',
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              violations.last.message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
            ),
          ],
        ),
      ),
    );
    if (directionality == null) {
      // The chrome normally supplies a Directionality; keep the banner safe
      // when it is built on its own by resolving the same sources.
      banner = Directionality(
        textDirection: _textDirectionFor(context),
        child: banner,
      );
    }
    return banner;
  }
}

/// Resolves the text direction for a surface that may render above the app's
/// own [Directionality].
///
/// Priority: the ambient [Directionality] (the app's resolved direction),
/// then the scoped or explicitly given [ZfaMarketContext], then the locale
/// language via [Bidi.isRtlLanguage], and LTR only when nothing declares a
/// direction.
TextDirection _textDirectionFor(
  BuildContext context, {
  ZfaMarketContext? market,
  Locale? locale,
}) {
  final ambient = Directionality.maybeOf(context);
  if (ambient != null) {
    return ambient;
  }
  final resolvedMarket = ZfaMarketScope.maybeOf(context) ?? market;
  if (resolvedMarket != null) {
    return resolvedMarket.isRtl ? TextDirection.rtl : TextDirection.ltr;
  }
  final resolvedLocale = locale ?? Localizations.maybeLocaleOf(context);
  if (resolvedLocale != null &&
      Bidi.isRtlLanguage(resolvedLocale.languageCode)) {
    return TextDirection.rtl;
  }
  return TextDirection.ltr;
}
