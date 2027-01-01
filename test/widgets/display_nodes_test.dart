// ZUI-010: the v8 display renderers.
//
// Every assertion runs on the rendered surface: a display node renders its
// typed prop, a bound leaf follows a single-field ZorphyPatch in one frame,
// and a patch to a sibling field rebuilds neither the leaf's parent nor the
// leaf's text.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/components/badge.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/display/display_node_builders.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

UiScreenDocument _document({String title = 'Hello', int version = 1}) =>
    UiScreenDocument.fromTrusted(
      screenId: 'home',
      title: title,
      schemaVersion: version,
      root: const ZfaTextNode.fromTrusted(
        contractId: 'display.root',
        text: 'root',
      ),
      initialLocalParams: const <String, Object?>{},
    );

DisplayUiNode _display({
  String? displayType,
  String? text,
  String? bind,
  String? template,
  String? variant,
  String? src,
  String? alt,
  String? fit,
  double? width,
  double? height,
  String? icon,
  double? size,
  double? value,
  bool? indeterminate,
  double? price,
  double? compareAtPrice,
  String? currency,
  String? compareAtBind,
}) {
  final contractId = 'display.${displayType ?? 'text'}';
  return switch (displayType) {
    'badge' => ZfaBadgeNode.fromTrusted(
      contractId: contractId,
      bind: bind,
      text: text,
      variant: variant,
    ),
    'image' => ZfaImageNode.fromTrusted(
      contractId: contractId,
      bind: bind,
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
    ),
    'priceTag' => ZfaPriceTagNode.fromTrusted(
      contractId: contractId,
      bind: bind,
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
    ),
    'icon' => ZfaIconNode.fromTrusted(
      contractId: contractId,
      bind: bind,
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
    ),
    'progress' => ZfaProgressNode.fromTrusted(
      contractId: contractId,
      bind: bind,
      value: value,
      indeterminate: indeterminate,
      alt: alt,
    ),
    _ => ZfaTextNode.fromTrusted(
      contractId: contractId,
      bind: bind,
      text: text,
      template: template,
    ),
  };
}

void main() {
  late ZfaStore store;
  late ZfaBindingResolver resolver;

  setUp(() {
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    resolver = ZfaBindingResolver(owner: Object(), store: store);
    resolver.registerType(
      UiScreenDocument.descriptor,
      resolvePath: UiScreenDocument.resolvePath,
    );
    store.upsert(UiScreenDocument.descriptor, _document());
  });

  Future<void> pump(
    WidgetTester tester,
    UiNode root, {
    bool withResolver = true,
    ZfaBindingResolver? bindingResolver,
    ImageUrlPolicy? imageUrlPolicy,
    bool allowHttpImages = false,
  }) async {
    await tester.pumpWidget(
      ShadTheme(
        data: ShadThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: UiScreenRenderer.fromDocument(
              UiScreenDocument.fromTrusted(
                screenId: 'home',
                title: 'Home',
                schemaVersion: 1,
                root: root,
                initialLocalParams: const <String, Object?>{},
              ),
              controller: _TestController(),
              store: store,
              resolver: withResolver ? (bindingResolver ?? resolver) : null,
              imageUrlPolicy: imageUrlPolicy,
              allowHttpImages: allowHttpImages,
            ),
          ),
        ),
      ),
    );
  }

  group('display renderers', () {
    testWidgets('text renders its static text', (tester) async {
      await pump(tester, _display(text: 'Hello display'));
      expect(find.text('Hello display'), findsOneWidget);
    });

    testWidgets('badge renders ShadBadge with its variant', (tester) async {
      await pump(
        tester,
        _display(displayType: 'badge', text: 'new', variant: 'secondary'),
      );
      final badge = tester.widget<ShadBadge>(find.byType(ShadBadge));
      expect(badge.variant, ShadBadgeVariant.secondary);
      expect(find.text('new'), findsOneWidget);
    });

    testWidgets('image renders with its semantics label', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        _display(
          displayType: 'image',
          src: 'https://example.invalid/a.png',
          alt: 'product photo',
          width: 24,
          height: 24,
        ),
      );
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.semanticLabel, 'product photo');
      expect(image.width, 24);
      expect(find.bySemanticsLabel('product photo'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('icon renders the resolved glyph', (tester) async {
      await pump(
        tester,
        _display(displayType: 'icon', icon: 'shopping-cart', size: 20),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, 20);
      expect(icon.icon, LucideIcons.shoppingCart);
    });

    testWidgets('an unknown icon falls back to circleAlert', (tester) async {
      await pump(
        tester,
        _display(displayType: 'icon', icon: 'nonexistent-icon', size: 20),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, LucideIcons.circleAlert);
    });

    testWidgets('progress renders its value, null when indeterminate', (
      tester,
    ) async {
      await pump(tester, _display(displayType: 'progress', value: 0.4));
      expect(tester.widget<ShadProgress>(find.byType(ShadProgress)).value, 0.4);

      await pump(
        tester,
        _display(displayType: 'progress', value: 0.4, indeterminate: true),
      );
      expect(
        tester.widget<ShadProgress>(find.byType(ShadProgress)).value,
        isNull,
      );
    });

    testWidgets('price tag formats currency and strikes the compare-at', (
      tester,
    ) async {
      await pump(
        tester,
        _display(
          displayType: 'priceTag',
          price: 1234.5,
          compareAtPrice: 1500,
          currency: 'USD',
        ),
      );
      expect(find.text(r'$1,234.50'), findsOneWidget);
      final compare = tester.widget<Text>(find.text(r'$1,500.00'));
      expect(compare.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('a null price renders no zero amount', (tester) async {
      await pump(tester, _display(displayType: 'priceTag', currency: 'USD'));
      expect(find.text(r'$0.00'), findsNothing);
    });

    testWidgets('price tag semantics label follows the active locale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        ShadApp(
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          home: ShadTheme(
            data: ShadThemeData(),
            child: const ZfaPriceTagDisplay(
              node: ZfaPriceTagNode.fromTrusted(
                contractId: 'display.priceTag',
                price: 1234.5,
                currency: 'USD',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The hardcoded English label was `price`; the localized Arabic one is
      // the catalog's own translation (#264).
      final semantics = tester.widget<Semantics>(
        find.descendant(
          of: find.byType(ZfaPriceTagDisplay),
          matching: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.child is Wrap,
          ),
        ),
      );
      expect(semantics.properties.label, 'السعر');
      handle.dispose();
    });

    testWidgets(
      'price tag shrinks its row in a narrow column at 1.3x German text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          ShadTheme(
            data: ShadThemeData(),
            child: Localizations(
              locale: const Locale('de', 'DE'),
              delegates: const <LocalizationsDelegate<dynamic>>[
                DefaultWidgetsLocalizations.delegate,
              ],
              child: const Directionality(
                textDirection: TextDirection.ltr,
                child: MediaQuery(
                  data: MediaQueryData(
                    textScaler: TextScaler.linear(1.3),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    // The listing-grid cell: a thumbnail beside a flexible
                    // column, which is the ancestor chain the finding
                    // reports (Column ← Flexible ← Row ← Padding).
                    child: Row(
                      children: <Widget>[
                        SizedBox(width: 96, height: 96),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ZfaPriceTagDisplay(
                                node: ZfaPriceTagNode.fromTrusted(
                                  contractId: 'display.priceTag',
                                  price: 12990,
                                  compareAtPrice: 14990,
                                  currency: 'EUR',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final error = tester.takeException();
        expect(error, isNull, reason: 'price tag overflowed: $error');
        expect(find.textContaining('12.990,00'), findsOneWidget);
        expect(find.textContaining('14.990,00'), findsOneWidget);
        // The full amount stays readable to a screen reader across the wrap.
        expect(find.bySemanticsLabel(RegExp(r'12\.990,00')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(r'14\.990,00')), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets('dispatch is type-based, not a displayType string', (
      tester,
    ) async {
      await pump(tester, _display(displayType: 'badge', text: 'typed'));
      expect(find.byType(ShadBadge), findsOneWidget);
    });
  });

  group('hostile numbers are clamped', () {
    testWidgets('negative sizes, thickness and line limits do not assert', (
      tester,
    ) async {
      await pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'clamp.column',
          children: const <UiNode>[
            ZfaSpacerNode.fromTrusted(contractId: 'clamp.spacer', size: -4),
            ZfaDividerNode.fromTrusted(
              contractId: 'clamp.divider',
              thickness: -2,
            ),
            ZfaAvatarNode.fromTrusted(contractId: 'clamp.avatar', size: -3),
            ZfaTextNode.fromTrusted(
              contractId: 'clamp.text',
              text: 'x',
              maxLines: -1,
            ),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(ZfaSpacerDisplay),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is SizedBox && widget.width == 0 && widget.height == 0,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a fractional maxScore draws whole, clamped stars', (
      tester,
    ) async {
      await pump(
        tester,
        const ZfaRatingNode.fromTrusted(
          contractId: 'clamp.rating',
          score: 4.5,
          maxScore: 4.5,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'rating 4.5 of 4',
        ),
        findsOneWidget,
      );
    });
  });

  group('exact money formatting', () {
    const usd = ZfaMoney(amountMinor: 123456789, currencyCode: 'USD');
    // Pin the number locale: the exact expectations below are en_US strings,
    // and the ambient default flips with the host locale.
    const enUs = Locale('en', 'US');

    test('formats the ISO-4217 exponent of the amount currency', () {
      expect(formatZfaMoney(usd, locale: enUs), r'$1,234,567.89');
      // Zero-decimal (JPY), three-decimal (KWD) and four-decimal (CLF)
      // currencies keep their own exponent, never the 2-decimal default.
      expect(
        formatZfaMoney(
          const ZfaMoney(amountMinor: 123456, currencyCode: 'JPY'),
          locale: enUs,
        ),
        '¥123,456',
      );
      expect(
        formatZfaMoney(
          const ZfaMoney(amountMinor: 1234567, currencyCode: 'KWD'),
          locale: enUs,
        ),
        endsWith('1,234.567'),
      );
      expect(
        formatZfaMoney(
          const ZfaMoney(amountMinor: 5, currencyCode: 'CLF'),
          locale: enUs,
        ),
        endsWith('0.0005'),
      );
    });

    test('the most negative int keeps an exact magnitude', () {
      // int.abs() returns int.min unchanged; a BigInt magnitude keeps the
      // major/minor split exact instead of rendering a double negative sign.
      expect(
        formatZfaMoney(
          const ZfaMoney(
            amountMinor: -9223372036854775808,
            currencyCode: 'USD',
          ),
          locale: enUs,
        ),
        r'-$92,233,720,368,547,758.08',
      );
    });

    test('keeps a cent past the double precision boundary', () {
      // 2^53 + 1 minor units cannot survive a round trip through a double:
      // the two neighbours of this integer are both even, so the last cent
      // would be lost. Exact integer formatting keeps it.
      expect(
        formatZfaMoney(
          // The test pins the VM's exact integer path; the literal is
          // deliberately past 2^53, which the web's double-backed int cannot
          // represent.
          // ignore: avoid_js_rounded_ints
          const ZfaMoney(amountMinor: 9007199254740993, currencyCode: 'USD'),
          locale: enUs,
        ),
        r'$90,071,992,547,409.93',
      );
    });

    test(
      'a market selects the number locale, the amount keeps its currency',
      () {
        const market = ZfaMarketContext(
          languageTag: 'de-DE',
          countryCode: 'DE',
          currencyCode: 'EUR',
          timeZoneId: 'Europe/Berlin',
          isRtl: false,
        );
        expect(
          formatZfaMoney(usd, market: market),
          contains('1.234.567,89'),
        );
        // The sign layout is the locale's, not a hand-written '-'.
        expect(
          formatZfaMoney(
            const ZfaMoney(amountMinor: -12345, currencyCode: 'USD'),
            locale: enUs,
          ),
          r'-$123.45',
        );
      },
    );

    test('a decoupled locale tag falls back to a supported base', () {
      // intl keys its number data by canonical locale names (underscore,
      // upper-case region): `en-TR` and `ar-DE` have no data of their own
      // and read as their language, and `und` (no language at all) reads
      // as `en`. Handing the tag to NumberFormat verbatim made `und` throw
      // an ArgumentError; the fallback chain must absorb every one of them.
      final cases = <Locale, String>{
        const Locale('en', 'TR'): 'en',
        const Locale('ar', 'DE'): 'ar',
        const Locale('ar', 'TR'): 'ar',
        const Locale('und'): 'en',
      };
      cases.forEach((locale, base) {
        expect(
          formatZfaMoney(usd, locale: locale),
          formatZfaMoney(usd, locale: Locale(base)),
          reason: locale.toLanguageTag(),
        );
      });
      // A region variant keeps its regional data: `es-419` canonicalizes
      // to intl's `es_419` and must not collapse to the bare `es`.
      expect(
        formatZfaMoney(usd, locale: const Locale('es', '419')),
        r'$1,234,567.89',
      );
    });

    test('keeps cent precision past 2^53 under a fallback locale', () {
      // `en-TR` has no intl number locale of its own; the exact BigInt
      // major/minor split must survive the fallback to `en` unchanged.
      expect(
        formatZfaMoney(
          // The literal is deliberately past 2^53, which the web's
          // double-backed int cannot represent.
          // ignore: avoid_js_rounded_ints
          const ZfaMoney(amountMinor: 9007199254740993, currencyCode: 'USD'),
          locale: const Locale('en', 'TR'),
        ),
        r'$90,071,992,547,409.93',
      );
    });

    testWidgets('a bound ZfaMoney renders its exact minor units', (
      tester,
    ) async {
      final domain = ZfaDomainState()
        ..register(
          '/money/price',
          ZfaSignal<Object?>(
            Object(),
            const ZfaMoney(amountMinor: 123456789, currencyCode: 'USD'),
          ),
        );
      final moneyResolver = ZfaBindingResolver(
        owner: Object(),
        domainState: domain,
      );
      await pump(
        tester,
        _display(displayType: 'priceTag', bind: 'domain:/money/price'),
        bindingResolver: moneyResolver,
      );
      expect(find.text(r'$1,234,567.89'), findsOneWidget);
    });

    testWidgets('a price tag reads a currency-less amount in the market '
        'currency', (tester) async {
      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(),
              child: ZfaPriceTagDisplay(
                node: ZfaPriceTagNode.fromTrusted(
                  contractId: 'display.priceTag',
                  price: 1234.5,
                ),
                market: ZfaMarketContext(
                  languageTag: 'tr-TR',
                  countryCode: 'TR',
                  currencyCode: 'TRY',
                  timeZoneId: 'Europe/Istanbul',
                  isRtl: false,
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('₺1.234,50'), findsOneWidget);
    });

    testWidgets('a price tag reads the ambient market scope', (tester) async {
      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(),
              child: ZfaMarketScope(
                market: ZfaMarketContext(
                  languageTag: 'tr-TR',
                  countryCode: 'TR',
                  currencyCode: 'TRY',
                  timeZoneId: 'Europe/Istanbul',
                  isRtl: false,
                ),
                child: ZfaPriceTagDisplay(
                  node: ZfaPriceTagNode.fromTrusted(
                    contractId: 'display.priceTag',
                    price: 1234.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('₺1.234,50'), findsOneWidget);
    });

    testWidgets('a price tag under an und locale still renders', (
      tester,
    ) async {
      // `und` has no intl number data: the currency fallback used to hand
      // it to NumberFormat.simpleCurrency verbatim and throw before the
      // guarded formatter ran.
      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: Localizations(
            locale: const Locale('und'),
            delegates: const <LocalizationsDelegate<dynamic>>[
              DefaultWidgetsLocalizations.delegate,
            ],
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: MediaQueryData(),
                child: ZfaPriceTagDisplay(
                  node: ZfaPriceTagNode.fromTrusted(
                    contractId: 'display.priceTag',
                    price: 1234.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(r'$1,234.50'), findsOneWidget);
    });

    testWidgets('a non-finite legacy amount renders nothing', (tester) async {
      await pump(
        tester,
        _display(
          displayType: 'priceTag',
          price: double.infinity,
          currency: 'USD',
        ),
      );
      expect(find.byType(Text), findsNothing);
    });
  });

  group('surgical binding', () {
    testWidgets('a bound leaf follows a single-field patch in one frame', (
      tester,
    ) async {
      await pump(
        tester,
        _display(bind: 'store:UiScreenDocument/home/title'),
      );
      expect(find.text('Hello'), findsOneWidget);

      store.patch(
        UiScreenDocument.descriptor,
        'home',
        UiScreenDocumentPatch().withTitle('Patched'),
      );
      await tester.pump();
      expect(find.text('Patched'), findsOneWidget);
    });

    testWidgets('a sibling-field patch rebuilds neither parent nor leaf', (
      tester,
    ) async {
      final key = GlobalKey<_BuildCounterState>();
      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: _BuildCounter(
                key: key,
                child: UiScreenRenderer.fromDocument(
                  UiScreenDocument.fromTrusted(
                    screenId: 'home',
                    title: 'Home',
                    schemaVersion: 1,
                    root: _display(
                      bind: 'store:UiScreenDocument/home/title',
                    ),
                    initialLocalParams: const <String, Object?>{},
                  ),
                  controller: _TestController(),
                  store: store,
                  resolver: resolver,
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Hello'), findsOneWidget);
      final before = key.currentState!.builds;

      store.patch(
        UiScreenDocument.descriptor,
        'home',
        UiScreenDocumentPatch().withSchemaVersion(2),
      );
      await tester.pump();
      expect(find.text('Hello'), findsOneWidget);
      expect(
        key.currentState!.builds,
        before,
        reason: 'a sibling field must not rebuild the parent',
      );
    });

    testWidgets('a template resolves every placeholder and stays reactive', (
      tester,
    ) async {
      await pump(
        tester,
        _display(
          template:
              r'Total: ${store:UiScreenDocument/home/title} '
              r'/ ${store:UiScreenDocument/home/schemaVersion}',
        ),
      );
      expect(find.text('Total: Hello / 1'), findsOneWidget);

      store.patch(
        UiScreenDocument.descriptor,
        'home',
        UiScreenDocumentPatch().withTitle('Cart'),
      );
      await tester.pump();
      expect(find.text('Total: Cart / 1'), findsOneWidget);
    });

    testWidgets('a template without a resolver stays verbatim', (tester) async {
      await pump(
        tester,
        _display(template: r'Total: ${store:UiScreenDocument/home/title}'),
        withResolver: false,
      );
      expect(
        find.text(r'Total: ${store:UiScreenDocument/home/title}'),
        findsOneWidget,
      );
    });

    testWidgets('a broken template placeholder renders a diagnostic', (
      tester,
    ) async {
      await pump(
        tester,
        _display(template: r'Total: ${store:NotRegistered/k/title}'),
      );
      expect(find.textContaining('⚠'), findsOneWidget);
      expect(find.textContaining('ZfaBindingDiagnostic'), findsNothing);
    });

    testWidgets('bind wins over template', (tester) async {
      await pump(
        tester,
        _display(
          bind: 'store:UiScreenDocument/home/title',
          template: r'Template: ${store:UiScreenDocument/home/title}',
        ),
      );
      expect(find.text('Hello'), findsOneWidget);
      expect(find.textContaining('Template:'), findsNothing);
    });

    testWidgets('a broken binding renders an accessible diagnostic', (
      tester,
    ) async {
      await pump(tester, _display(bind: 'store:NotRegistered/k/title'));
      expect(find.textContaining('⚠'), findsOneWidget);
    });

    testWidgets('a bound price follows a patch on its lens', (tester) async {
      await pump(
        tester,
        _display(
          displayType: 'priceTag',
          bind: 'store:UiScreenDocument/home/schemaVersion',
          compareAtBind: 'store:UiScreenDocument/home/schemaVersion',
          currency: 'USD',
        ),
      );
      expect(find.text(r'$1.00'), findsNWidgets(2));

      store.patch(
        UiScreenDocument.descriptor,
        'home',
        UiScreenDocumentPatch().withSchemaVersion(20),
      );
      await tester.pump();
      expect(find.text(r'$20.00'), findsNWidgets(2));
    });

    testWidgets('a compare-at binding with no number renders no struck zero', (
      tester,
    ) async {
      await pump(
        tester,
        _display(
          displayType: 'priceTag',
          price: 10,
          compareAtBind: 'store:UiScreenDocument/home/title',
          currency: 'USD',
        ),
      );
      expect(find.text(r'$0.00'), findsNothing);
    });
  });

  group('image urls are scheme-validated (default policy)', () {
    testWidgets('a file: scheme renders the unavailable placeholder and no '
        'Image', (tester) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'file:///etc/passwd'),
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('a javascript: scheme renders the unavailable placeholder and '
        'no Image', (tester) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'javascript:alert(1)'),
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('an empty-host https URI renders the unavailable placeholder '
        'and no Image', (tester) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'https:///nohost.png'),
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('a scheme-less src renders the unavailable placeholder and no '
        'Image', (tester) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'not-a-url.png'),
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('an http src is rejected by the default policy', (
      tester,
    ) async {
      await pump(
        tester,
        _display(
          displayType: 'image',
          src: 'http://example.invalid/a.png',
        ),
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('a bound image with an invalid value renders the placeholder '
        'and no Image', (tester) async {
      // The document's title is the plain string 'Hello' — not a URL — and the
      // image binds to it, so the bound value is the invalid one.
      await pump(
        tester,
        _display(
          displayType: 'image',
          bind: 'store:UiScreenDocument/home/title',
        ),
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('a host policy can allow an http image', (tester) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'http://example.invalid/a.png'),
        imageUrlPolicy: (src) => Uri.tryParse(src)?.scheme == 'http',
      );
      expect(
        find.descendant(
          of: find.byType(ZfaImageDisplay),
          matching: find.byType(Image),
        ),
        findsOneWidget,
        reason: 'the host policy allows the http URL',
      );
    });

    testWidgets('a host policy can deny an https image', (tester) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'https://example.invalid/a.png'),
        imageUrlPolicy: (src) => false,
      );
      _expectUnavailablePlaceholder(tester);
    });

    testWidgets('allowHttpImages opts http into the default policy', (
      tester,
    ) async {
      await pump(
        tester,
        _display(displayType: 'image', src: 'http://example.invalid/a.png'),
        allowHttpImages: true,
      );
      expect(
        find.descendant(
          of: find.byType(ZfaImageDisplay),
          matching: find.byType(Image),
        ),
        findsOneWidget,
        reason: 'the default policy with allowHttpImages fetches http',
      );
    });
  });
}

/// Asserts the unavailable placeholder is rendered and no network [Image] is
/// built, checked after a single frame. On the unfixed tree the network Image
/// is still mounted (its load error is async), so asserting its absence here
/// is what discriminates; waiting for the error would let errorBuilder swap
/// the Image out and mask the bug.
void _expectUnavailablePlaceholder(WidgetTester tester) {
  expect(
    find.descendant(
      of: find.byType(ZfaImageDisplay),
      matching: find.byType(Image),
    ),
    findsNothing,
    reason: 'an invalid URL must not construct Image.network',
  );
  expect(
    find.descendant(
      of: find.byType(ZfaImageDisplay),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'image unavailable',
      ),
    ),
    findsOneWidget,
    reason: 'the unavailable placeholder must be rendered',
  );
}

class _BuildCounter extends StatefulWidget {
  const _BuildCounter({super.key, required this.child});

  final Widget child;

  @override
  State<_BuildCounter> createState() => _BuildCounterState();
}

class _BuildCounterState extends State<_BuildCounter> {
  int builds = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return widget.child;
  }
}
