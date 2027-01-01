// LTR + RTL directional matrix (#177).
//
// Every certified component (`SkinContractKit.certifiedIds`: app, button,
// input, card, sheet, dialog, toaster) plus the engine components the issue
// names (tabs, data table, breadcrumb) is pumped in both text directions with
// long German (space-free compounds) and CJK labels. A render exception of
// any kind fails the case, so a `RenderFlex overflowed` error is caught in the
// direction that caused it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

/// A space-free German compound: the classic overflow trigger, because it
/// cannot wrap between words.
const longGerman =
    'Rindfleischetikettierungsüberwachungsaufgabenübertragungsgesetz';

/// A space-free CJK run: wraps per character, so it exercises a different
/// line-breaking path than the German compound.
const longCjk = '国际化対応のための非常に長いラベルのテキストです';

const longGermanSentence =
    'Diese Beschriftung ist absichtlich sehr lang, damit das Layout in jeder '
    'Leserichtung umbrechen muss, statt überzulaufen.';

const surface = Size(360, 720);

/// Pumps [child] inside a `ShadApp` in [direction], at a phone-sized surface.
///
/// Direction comes from the app locale (Arabic for RTL), not from an inner
/// `Directionality`: modal routes and toasts render in the app's overlay,
/// above `home`, so an inner wrapper would leave them LTR.
Future<void> pumpDirection(
  WidgetTester tester,
  Widget child,
  TextDirection direction,
) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ShadApp(
      locale: Locale(direction == TextDirection.rtl ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 320, child: child),
        ),
      ),
    ),
  );
  // The localizations delegate loads the locale asynchronously (deferred
  // library), so the subtree appears a few microtasks after the first frame.
  await tester.pumpAndSettle();
}

/// The direction the pumped subtree actually resolved, so a case can never
/// pass while silently rendering in the wrong direction.
TextDirection resolvedDirection(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder));

void expectClean(
  WidgetTester tester, {
  required String caseName,
  required TextDirection direction,
}) {
  final error = tester.takeException();
  expect(
    error,
    isNull,
    reason: '$caseName threw in ${direction.name}: $error',
  );
}

void main() {
  for (final direction in TextDirection.values) {
    group('${direction.name} matrix', () {
      final labels = <String, String>{
        'long German': longGerman,
        'long German sentence': longGermanSentence,
        'long CJK': longCjk,
      };

      labels.forEach((labelName, text) {
        testWidgets('ZfaButton survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            ZfaButton(
              leading: const Icon(LucideIcons.plus),
              trailing: const Icon(LucideIcons.chevronRight),
              child: Text(text),
            ),
            direction,
          );
          expect(resolvedDirection(tester, find.byType(ZfaButton)), direction);
          expect(find.byType(ZfaButton), findsOneWidget);
          expectClean(
            tester,
            caseName: 'ZfaButton ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ZfaInput survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            ZfaInput(
              placeholder: Text(text),
              leading: const Icon(LucideIcons.search),
            ),
            direction,
          );
          expect(resolvedDirection(tester, find.byType(ZfaInput)), direction);
          expectClean(
            tester,
            caseName: 'ZfaInput ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ZfaCard survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            ZfaCard(
              title: Text(text),
              description: Text(text),
              leading: const Icon(LucideIcons.package),
              trailing: const Icon(LucideIcons.moreHorizontal),
              footer: const ZfaButton(child: Text('OK')),
              child: Text(text),
            ),
            direction,
          );
          expect(resolvedDirection(tester, find.byType(ZfaCard)), direction);
          expectClean(
            tester,
            caseName: 'ZfaCard ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ZfaSheet survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            Builder(
              builder: (context) => ZfaButton(
                onPressed: () => ZfaSheet.show<void>(
                  context,
                  title: Text(text),
                  description: Text(text),
                  child: Text(text),
                  actions: [const ZfaButton(child: Text('OK'))],
                ),
                child: const Text('open sheet'),
              ),
            ),
            direction,
          );
          await tester.tap(find.text('open sheet'));
          await tester.pumpAndSettle();
          expect(find.byType(ZfaSheet), findsOneWidget);
          expect(resolvedDirection(tester, find.byType(ZfaSheet)), direction);
          expectClean(
            tester,
            caseName: 'ZfaSheet ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ZfaDialog survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            ZfaDialog(
              title: Text(text),
              description: Text(text),
              actions: const [ZfaButton(child: Text('OK'))],
              child: Text(text),
            ),
            direction,
          );
          expect(resolvedDirection(tester, find.byType(ZfaDialog)), direction);
          await tester.pumpAndSettle();
          expectClean(
            tester,
            caseName: 'ZfaDialog ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ZfaToaster survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            Builder(
              builder: (context) => ZfaButton(
                onPressed: () => ZfaToaster.of(context).show(
                  ShadToast(title: Text(text), description: Text(text)),
                ),
                child: const Text('show toast'),
              ),
            ),
            direction,
          );
          await tester.tap(find.text('show toast'));
          await tester.pump(const Duration(milliseconds: 400));
          expect(resolvedDirection(tester, find.byType(ShadToast)), direction);
          expectClean(
            tester,
            caseName: 'ZfaToaster ($labelName)',
            direction: direction,
          );
          // Let the toast auto-dismiss so no timer outlives the case.
          await tester.pump(const Duration(seconds: 6));
          await tester.pump(const Duration(milliseconds: 400));
        });

        testWidgets('ShadBreadcrumb survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            ShadBreadcrumb(
              children: [
                Text(text),
                Text(text),
                Text(text),
                Text(text),
              ],
            ),
            direction,
          );
          expect(
            resolvedDirection(tester, find.byType(ShadBreadcrumb)),
            direction,
          );
          // The separator chevron points along the reading direction.
          final expectedChevron = direction == TextDirection.rtl
              ? LucideIcons.chevronLeft
              : LucideIcons.chevronRight;
          expect(find.byIcon(expectedChevron), findsNWidgets(3));
          expectClean(
            tester,
            caseName: 'ShadBreadcrumb ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ShadTabs survives $labelName', (tester) async {
          await pumpDirection(
            tester,
            ShadTabs<int>(
              value: 0,
              tabBarConstraints: const BoxConstraints(maxWidth: 320),
              contentConstraints: const BoxConstraints(maxWidth: 320),
              tabs: [
                ShadTab(value: 0, content: Text(text), child: Text(text)),
                ShadTab(value: 1, content: Text(text), child: Text(text)),
              ],
            ),
            direction,
          );
          expect(
            resolvedDirection(tester, find.byType(ShadTabs<int>)),
            direction,
          );
          expectClean(
            tester,
            caseName: 'ShadTabs ($labelName)',
            direction: direction,
          );
        });

        testWidgets('ShadTable (data table) survives $labelName', (
          tester,
        ) async {
          await pumpDirection(
            tester,
            SizedBox(
              height: 300,
              child: ShadTable(
                columnCount: 2,
                rowCount: 3,
                header: (context, column) =>
                    ShadTableCell.header(child: Text(text)),
                builder: (context, vicinity) =>
                    ShadTableCell(child: Text(text)),
              ),
            ),
            direction,
          );
          expect(resolvedDirection(tester, find.byType(ShadTable)), direction);
          expectClean(
            tester,
            caseName: 'ShadTable ($labelName)',
            direction: direction,
          );
        });
      });

      testWidgets('ShadCalendar mirrors its month navigation', (tester) async {
        await pumpDirection(
          tester,
          ShadCalendar(initialMonth: DateTime(2026, 12)),
          direction,
        );
        final expectedBack = direction == TextDirection.rtl
            ? LucideIcons.chevronRight
            : LucideIcons.chevronLeft;
        final expectedForward = direction == TextDirection.rtl
            ? LucideIcons.chevronLeft
            : LucideIcons.chevronRight;
        expect(find.byIcon(expectedBack), findsOneWidget);
        expect(find.byIcon(expectedForward), findsOneWidget);
        expectClean(tester, caseName: 'ShadCalendar', direction: direction);
      });
    });
  }

  testWidgets('ZfaApp resolves RTL from an Arabic locale', (tester) async {
    await tester.pumpWidget(
      const ZuraffaApp(
        locale: Locale('ar'),
        supportedLocales: [Locale('ar'), Locale('en')],
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: ZfaCard(
                title: Text(longGerman),
                child: Text(longCjk),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(ZfaCard))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ZfaPriceTagDisplay puts the compare-at gap at the start', (
    tester,
  ) async {
    const node = ZfaPriceTagNode.fromTrusted(
      contractId: 'display.priceTag',
      price: 10,
      compareAtPrice: 12,
      currency: 'USD',
    );
    await pumpDirection(
      tester,
      const ZfaPriceTagDisplay(node: node),
      TextDirection.rtl,
    );
    final gap = find.byWidgetPredicate(
      (widget) =>
          widget is Padding &&
          widget.padding == const EdgeInsetsDirectional.only(start: 8),
    );
    expect(gap, findsOneWidget);
    expect(
      tester.widget<Padding>(gap).padding.resolve(TextDirection.rtl),
      const EdgeInsets.only(right: 8),
    );
    expectClean(
      tester,
      caseName: 'ZfaPriceTagDisplay',
      direction: TextDirection.rtl,
    );
  });
}
