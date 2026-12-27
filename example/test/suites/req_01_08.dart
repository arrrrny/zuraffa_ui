import 'package:disco/disco.dart';
import 'package:example/certified_shell_demo.dart';
import 'package:example/certified_workspace_demo.dart';
import 'package:example/main.dart'
    show directionalityProvider, themeModeProvider;
import 'package:example/pages/accordion.dart';
import 'package:example/pages/alert.dart';
import 'package:example/pages/avatar.dart';
import 'package:example/pages/badge.dart';
import 'package:example/pages/breadcrumb.dart';
import 'package:example/pages/button.dart';
import 'package:example/pages/calendar.dart';
import 'package:example/pages/card.dart';
import 'package:example/pages/checkbox.dart';
import 'package:example/pages/checkbox_form_field.dart';
import 'package:example/pages/context_menu.dart';
import 'package:example/pages/date_picker.dart';
import 'package:example/pages/date_picker_form_field.dart';
import 'package:example/pages/dialog.dart';
import 'package:example/pages/icon_button.dart';
import 'package:example/pages/input.dart';
import 'package:example/pages/input_form_field.dart';
import 'package:example/pages/input_otp.dart';
import 'package:example/pages/input_otp_form_field.dart';
import 'package:example/pages/item.dart';
import 'package:example/pages/keyboard_toolbar.dart';
import 'package:example/pages/menubar.dart';
import 'package:example/pages/popover.dart';
import 'package:example/pages/portal.dart';
import 'package:example/pages/progress.dart';
import 'package:example/pages/radio_group.dart';
import 'package:example/pages/radio_group_form_field.dart';
import 'package:example/pages/resizable.dart';
import 'package:example/pages/select.dart';
import 'package:example/pages/select_form_field.dart';
import 'package:example/pages/separator.dart';
import 'package:example/pages/sheet.dart';
import 'package:example/pages/slider.dart';
import 'package:example/pages/sonner.dart';
import 'package:example/pages/switch.dart';
import 'package:example/pages/switch_form_field.dart';
import 'package:example/pages/table.dart';
import 'package:example/pages/tabs.dart';
import 'package:example/pages/textarea.dart';
import 'package:example/pages/textarea_form_field.dart';
import 'package:example/pages/time_picker.dart';
import 'package:example/pages/time_picker_form_field.dart';
import 'package:example/pages/toast.dart';
import 'package:example/pages/toggle.dart';
import 'package:example/pages/toggle_group.dart';
import 'package:example/pages/tooltip.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/zfa.dart';

// Explicitly also keep the certified surface import checked by tests.
// WORKAROUND(zfa-toast-barrel-export): https://github.com/arrrrny/zuraffa_ui/issues/448 — .workarounds/zfa-toast-barrel-export/workaround.md
// WORKAROUND(arrrrny/zuraffa_ui#448): ZfaToast is reached via zfa.dart until exported by zuraffa_ui.dart.

void registerReq01To08({void Function()? onPassed}) {
  testWidgets('REQ-01: Certified shell, theme, audit bus & violation chrome', (
    tester,
  ) async {
    final kit = SkinContractKit();
    addTearDown(kit.bus.dispose);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Brightness? resolvedBrightness;
    await tester.pumpWidget(
      ZuraffaApp(
        theme: ZfaThemeData(brightness: Brightness.light),
        darkTheme: ZfaThemeData(brightness: Brightness.dark),
        themeMode: ThemeMode.light,
        auditBus: kit.bus,
        home: Builder(
          builder: (context) {
            resolvedBrightness = ZfaTheme.of(context).brightness;
            // Verify ShadTheme is accessible from zuraffa_ui barrel.
            expect(ShadTheme.of(context).brightness, Brightness.light);
            return Column(
              children: [
                const SizedBox(height: 120),
                Text('brightness:${resolvedBrightness!.name}'),
                ZfaButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (_, _, _) => const Text('Unnamed route'),
                      ),
                    );
                  },
                  child: const Text('Push unnamed'),
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(resolvedBrightness, Brightness.light);
    expect(find.byType(ZuraffaApp), findsOneWidget);
    expect(find.byType(ZfaViolationChrome), findsOneWidget);

    // Consecutive violations with identical code increment history & display.
    kit.bus.report(
      ZfaContractViolation(
        code: 'contract.dup',
        message: 'First duplicate violation',
      ),
    );
    await tester.pump();
    expect(kit.bus.violations.value, hasLength(1));
    expect(find.textContaining('Zfa contract violation (1)'), findsOneWidget);

    kit.bus.report(
      ZfaContractViolation(
        code: 'contract.dup',
        message: 'Second duplicate violation',
      ),
    );
    await tester.pump();
    expect(kit.bus.violations.value, hasLength(2));
    expect(find.textContaining('Zfa contract violation (2)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Unnamed route triggers ZuraffaRouteObserver violation.
    await tester.tap(find.text('Push unnamed'));
    await tester.pumpAndSettle();
    expect(kit.bus.violations.value, hasLength(3));
    expect(
      kit.bus.violations.value.last.code,
      ZuraffaRouteObserver.unidentifiedRouteCode,
    );

    // SkinContractKit key convention & certified IDs.
    expect(
      SkinContractKit.contractIdOf(const ValueKey('zfa:button#login')),
      'zfa.button',
    );
    expect(
      SkinContractKit.contractIdOf(const ValueKey('zfa:zfa.input')),
      'zfa.input',
    );
    expect(
      SkinContractKit.contractIdOf(const ValueKey('zfa:')),
      isNull,
    );
    expect(SkinContractKit.certifiedIds, contains('zfa.app'));
    expect(
      tester.widget<ZuraffaApp>(find.byType(ZuraffaApp)).contractId,
      'zfa.app',
    );

    // Clear restores clean state and narrow 320px viewport has no overflow.
    kit.bus.clear();
    await tester.pump();
    expect(kit.bus.violations.value, isEmpty);
    expect(tester.takeException(), isNull);

    // Dark theme switch check via CertifiedShellDemoApp.
    await tester.pumpWidget(const CertifiedShellDemoApp(initialDark: true));
    await tester.pumpAndSettle();
    expect(find.text('Certified Shell (dark)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-01: Certified Shell, Theme & Contract Audit');
    onPassed?.call();
  });

  testWidgets('REQ-02: Certified action, input & overlay components', (
    tester,
  ) async {
    final kit = SkinContractKit();
    addTearDown(kit.bus.dispose);

    await tester.pumpWidget(CertifiedShellDemoApp(kit: kit));
    await tester.pumpAndSettle();

    // Every ZfaButtonVariant & ZfaButtonSize renders with contractId.
    final buttons = tester.widgetList<ZfaButton>(find.byType(ZfaButton));
    expect(
      buttons.length,
      greaterThanOrEqualTo(
        ZfaButtonVariant.values.length + ZfaButtonSize.values.length,
      ),
    );
    for (final button in buttons) {
      expect(button.contractId, 'zfa.button');
      expect(button.contractEnabled, isTrue);
    }

    final card = tester.widget<ZfaCard>(find.byType(ZfaCard));
    expect(card.contractId, 'zfa.card');
    final input = tester.widget<ZfaInput>(find.byType(ZfaInput));
    expect(input.contractId, 'zfa.input');

    // Input updates bound text.
    await tester.enterText(find.byType(EditableText).first, 'hello-zfa');
    await tester.pump();
    expect(find.textContaining('Input: hello-zfa'), findsOneWidget);

    // Tap variant button updates state.
    await tester.tap(find.text('secondary').first);
    await tester.pump();
    expect(find.textContaining('variant:secondary'), findsOneWidget);

    // Dialog opens and returns pop value without unidentified-route violation.
    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();
    expect(find.byType(ZfaDialog), findsOneWidget);
    expect(
      tester.widget<ZfaDialog>(find.byType(ZfaDialog)).contractId,
      'zfa.dialog',
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last action: dialog-ok'), findsOneWidget);

    // Sheet opens and returns pop value.
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();
    expect(find.byType(ZfaSheet), findsOneWidget);
    expect(
      tester.widget<ZfaSheet>(find.byType(ZfaSheet)).contractId,
      'zfa.sheet',
    );
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last action: sheet-ok'), findsOneWidget);

    // ZfaToaster works inside ZuraffaApp without a manual second ShadToaster.
    expect(find.byType(ZfaToaster), findsNothing);
    await tester.tap(find.text('Show Toast'));
    await tester.pumpAndSettle();
    expect(find.text('Certified Toast'), findsOneWidget);
    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.text('Certified Toast'), findsNothing);

    // Verify direct ZfaToaster wrapper contractId too.
    const directToaster = ZfaToaster(child: SizedBox.shrink());
    expect(directToaster.contractId, 'zfa.toaster');
    expect(tester.takeException(), isNull);
    print(
      '[WORKAROUND arrrrny/zuraffa_ui#448] REQ-02: Certified Action, Input & Overlay Components',
    );
    onPassed?.call();
  });

  testWidgets('REQ-03: Certified workspace & navigation chrome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final commandsRun = <String>[];
    await tester.pumpWidget(
      ZuraffaApp(
        theme: ZfaThemeData(brightness: Brightness.light),
        home: CertifiedWorkspaceDemo(onCommandExecuted: commandsRun.add),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<ZfaTitleBar>(find.byType(ZfaTitleBar)).contractId,
      'zfa.titleBar',
    );
    expect(
      tester.widget<ZfaSidebar>(find.byType(ZfaSidebar)).contractId,
      'zfa.sidebar',
    );
    expect(
      tester.widget<ZfaSplitPane>(find.byType(ZfaSplitPane)).contractId,
      'zfa.splitPane',
    );
    expect(
      tester.widget<ZfaTreeView>(find.byType(ZfaTreeView)).contractId,
      'zfa.treeView',
    );
    expect(
      tester.widget<ZfaTabStrip>(find.byType(ZfaTabStrip)).contractId,
      'zfa.tabStrip',
    );
    expect(
      tester
          .widget<ZfaContextMenuSurface>(find.byType(ZfaContextMenuSurface))
          .contractId,
      'zfa.contextMenu',
    );
    expect(
      tester
          .widget<ZfaCommandPalette>(find.byType(ZfaCommandPalette))
          .contractId,
      'zfa.commandPalette',
    );

    // Selecting README.md in the tree activates its tab.
    await tester.tap(find.text('README.md').first);
    await tester.pumpAndSettle();
    expect(find.text('Active: README.md'), findsOneWidget);

    // Deeply nested node expand probe.
    await tester.tap(find.text('Open button.dart'));
    await tester.pumpAndSettle();
    expect(find.text('Active: button.dart'), findsOneWidget);

    // Context menu surface renders entries when right-clicked (secondary tap).
    await tester.tapAt(
      tester.getCenter(find.text('Active: button.dart')),
      buttons: 2,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ZfaContextMenuEntry), findsNothing);
    expect(find.text('Run File'), findsOneWidget);
    await tester.tap(find.text('Run File'));
    await tester.pumpAndSettle();
    expect(find.text('ctx:run'), findsOneWidget);

    // Command palette opens, filters, and executes a command.
    await tester.tap(find.text('Palette'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'sidebar');
    await tester.pumpAndSettle();
    expect(find.text('Toggle Sidebar'), findsOneWidget);
    await tester.tap(find.text('Toggle Sidebar'));
    await tester.pumpAndSettle();
    expect(commandsRun, contains('toggle-sidebar'));

    // Verify TabStripShortcuts handles Ctrl+Tab without throwing.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    print(
      '[WORKAROUND arrrrny/zuraffa_ui#449] REQ-03: Certified Workspace & Navigation Chrome',
    );
    onPassed?.call();
  });

  testWidgets('REQ-04: Generated Zfa* alias layer & ShadApp shell', (
    tester,
  ) async {
    final zfaController = ZfaTextEditingController(text: 'alias-ok');
    addTearDown(zfaController.dispose);
    zfaController.text = 'updated';
    expect(zfaController.text, 'updated');

    final breakpoints = ZfaBreakpoints();
    expect(breakpoints.fromWidth(100), isA<ZfaBreakpointTN>());
    expect(breakpoints.fromWidth(700), isA<ZfaBreakpointSM>());
    expect(breakpoints.fromWidth(800), isA<ZfaBreakpointMD>());
    expect(breakpoints.fromWidth(1100), isA<ZfaBreakpointLG>());
    expect(breakpoints.fromWidth(1300), isA<ZfaBreakpointXL>());
    expect(breakpoints.fromWidth(1600), isA<ZfaBreakpointXXL>());

    final localizations = await GlobalZfaLocalizations.delegate.load(
      const Locale('en'),
    );
    expect(localizations, isNotNull);

    final tabsCtrl = RestorableZfaTabsController<String>(value: 'a');
    addTearDown(tabsCtrl.dispose);
    expect(tabsCtrl, isNotNull);

    // Offline applyGoogleFontToTextTheme check (using pure local TextStyle builder).
    final themedText = applyGoogleFontToTextTheme(
      const mui.TextTheme(),
      googleFontBuilder:
          ({
            textStyle,
            color,
            backgroundColor,
            fontSize,
            fontWeight,
            fontStyle,
            letterSpacing,
            wordSpacing,
            textBaseline,
            height,
            locale,
            foreground,
            background,
            shadows,
            fontFeatures,
            decoration,
            decorationColor,
            decorationStyle,
            decorationThickness,
          }) => const TextStyle(fontFamily: 'LocalOfflineTestFont'),
    );
    expect(themedText.displayLarge?.fontFamily, 'LocalOfflineTestFont');

    // Type references covering AnimateEffect and IntlTextDirection aliases.
    final AnimateEffect<double>? effectRef = null;
    const IntlTextDirection intlDir = IntlTextDirection.LTR;
    expect(effectRef, isNull);
    expect(intlDir, isNotNull);
    expect(ShadAppType.values, isNotEmpty);

    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(brightness: Brightness.light),
        darkTheme: ShadThemeData(brightness: Brightness.dark),
        themeMode: ThemeMode.dark,
        scrollBehavior: const ShadScrollBehavior(),
        builder: (context, child) => ShadAppBuilder(child: child!),
        home: const Text('ShadApp Dark OK'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ShadApp Dark OK'), findsOneWidget);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-04: Generated Zfa* Engine Alias Layer & App Shell');
    onPassed?.call();
  });

  testWidgets('REQ-05: Engine layout, disclosure & display widgets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final pages = <String, Widget>{
      'accordion': const AccordionPage(),
      'alert': const AlertPage(),
      'avatar': const AvatarPage(),
      'badge': const BadgePage(),
      'breadcrumb': const BreadcrumbPage(),
      'card': const CardPage(),
      'item': const ItemPage(),
      'progress': const ProgressPage(),
      'resizable': const ResizablePage(),
      'separator': const SeparatorPage(),
      'table': const TablePage(),
      'tabs': const TabsPage(),
      'tooltip': const TooltipPage(),
    };

    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final entry in pages.entries) {
        await tester.pumpWidget(
          ProviderScope(
            providers: [themeModeProvider, directionalityProvider],
            child: ShadApp(
              theme: ShadThemeData(brightness: brightness),
              home: entry.value,
            ),
          ),
        );
        await tester.pump();
        final err = tester.takeException();
        expect(
          err,
          isNull,
          reason: '${entry.key} (${brightness.name}) threw: $err',
        );
      }
    }

    // Programmatic ShadAccordionController & empty ShadTable probes.
    final accordionController = ShadAccordionController<String>();
    addTearDown(accordionController.dispose);
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: Column(
          children: [
            ShadAccordion<String>(
              controller: accordionController,
              children: const [
                ShadAccordionItem<String>(
                  value: 'one',
                  title: Text('Section One'),
                  child: Text('Body One'),
                ),
              ],
            ),
            SizedBox(
              height: 120,
              child: ShadTable(
                columnCount: 1,
                rowCount: 0,
                header: (_, _) => const ShadTableCell.header(
                  child: Text('Col'),
                ),
                builder: (_, _) =>
                    const ShadTableCell(child: SizedBox.shrink()),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    accordionController.toggle('one');
    await tester.pumpAndSettle();
    expect(find.text('Body One'), findsOneWidget);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-05: Engine Layout, Disclosure & Display Widgets');
    onPassed?.call();
  });

  testWidgets('REQ-06: Engine forms, inputs, overlays & feedback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final pages = <String, Widget>{
      'button': const ButtonPage(),
      'icon_button': const IconButtonPage(),
      'checkbox': const CheckboxPage(),
      'checkbox_form_field': const CheckboxFormFieldPage(),
      'date_picker': const DatePickerPage(),
      'date_picker_form_field': const DatePickerFormFieldPage(),
      'calendar': const CalendarPage(),
      'time_picker': const TimePickerPage(),
      'time_picker_form_field': const TimePickerFormFieldPage(),
      'dialog': const DialogPage(),
      'sheet': const SheetPage(),
      'input': const InputPage(),
      'input_form_field': const InputFormFieldPage(),
      'input_otp': const InputOTPPage(),
      'input_otp_form_field': const InputOTPFormFieldPage(),
      'textarea': const TextareaPage(),
      'textarea_form_field': const TextareaFormFieldPage(),
      'select': const SelectPage(),
      'select_form_field': const SelectFormFieldPage(),
      'radio_group': const RadioPage(),
      'radio_group_form_field': const RadioGroupFormFieldPage(),
      'slider': const SliderPage(),
      'switch': const SwitchPage(),
      'switch_form_field': const SwitchFormFieldPage(),
      'toggle': const TogglePage(),
      'toggle_group': const ToggleGroupPage(),
      'context_menu': const ContextMenuPage(),
      'menubar': const MenubarPage(),
      'popover': const PopoverPage(),
      'sonner': const SonnerPage(),
      'toast': const ToastPage(),
    };

    for (final entry in pages.entries) {
      await tester.pumpWidget(
        ProviderScope(
          providers: [themeModeProvider, directionalityProvider],
          child: ShadApp(
            theme: ShadThemeData(),
            home: entry.value,
          ),
        ),
      );
      await tester.pump();
      final err = tester.takeException();
      expect(err, isNull, reason: '${entry.key} threw: $err');
    }

    // ShadForm / ZfaForm validation, value transformers, showShadDialog, showShadSheet,
    // ShadStatesController, ShadSonner, ShadToast.
    final formKey = GlobalKey<ZfaFormState>();
    final statesController = ShadStatesController();
    addTearDown(statesController.dispose);
    statesController.update(ShadState.hovered, true);
    expect(statesController.value, contains(ShadState.hovered));

    String? dialogResult;
    String? sheetResult;
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: Builder(
          builder: (context) => ZfaForm(
            key: formKey,
            child: Column(
              children: [
                ShadInputFormField(
                  id: 'email',
                  initialValue: '',
                  toValueTransformer: (String? v) => v?.trim().toLowerCase(),
                  validator: (v) => v.contains('@') ? null : 'invalid email',
                ),
                ShadButton(
                  onPressed: () async {
                    dialogResult = await showShadDialog<String>(
                      context: context,
                      builder: (ctx) => ShadDialog(
                        title: const Text('Raw Dialog'),
                        actions: [
                          ShadButton(
                            onPressed: () => Navigator.of(ctx).pop('raw-d'),
                            child: const Text('OkD'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('OpenRawDialog'),
                ),
                ShadButton(
                  onPressed: () async {
                    sheetResult = await showShadSheet<String>(
                      context: context,
                      builder: (ctx) => ShadSheet(
                        title: const Text('Raw Sheet'),
                        actions: [
                          ShadButton(
                            onPressed: () => Navigator.of(ctx).pop('raw-s'),
                            child: const Text('OkS'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('OpenRawSheet'),
                ),
                ShadButton(
                  onPressed: () {
                    ShadSonner.of(context).show(
                      const ShadToast(
                        id: 'sonner-1',
                        title: Text('Queued Sonner'),
                      ),
                    );
                  },
                  child: const Text('PushSonner'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(formKey.currentState!.saveAndValidate(), isFalse);
    await tester.enterText(
      find.byType(EditableText).first,
      '  User@Test.COM  ',
    );
    await tester.pump();
    expect(formKey.currentState!.saveAndValidate(), isTrue);
    expect(formKey.currentState!.value['email'], 'user@test.com');

    await tester.tap(find.text('OpenRawDialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OkD'));
    await tester.pumpAndSettle();
    expect(dialogResult, 'raw-d');

    await tester.tap(find.text('OpenRawSheet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OkS'));
    await tester.pumpAndSettle();
    expect(sheetResult, 'raw-s');

    await tester.tap(find.text('PushSonner'));
    await tester.pumpAndSettle();
    expect(find.text('Queued Sonner'), findsOneWidget);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-06: Engine Forms, Inputs, Overlays & Feedback');
    onPassed?.call();
  });

  testWidgets('REQ-07: Engine themes, i18n, raw components & utils', (
    tester,
  ) async {
    const schemeNames = <String>[
      'blue',
      'gray',
      'green',
      'neutral',
      'orange',
      'red',
      'rose',
      'slate',
      'stone',
      'violet',
      'yellow',
      'zinc',
    ];
    for (final name in schemeNames) {
      for (final brightness in Brightness.values) {
        final scheme = ShadColorScheme.fromName(name, brightness: brightness);
        expect(scheme.background, isA<Color>());
        expect(scheme.foreground, isA<Color>());
        expect(scheme.primary, isA<Color>());
      }
    }

    // GoogleFontTextStyle & omitFamilyAndPackage extension.
    final gfStyle = GoogleFontTextStyle(
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      builder:
          ({
            textStyle,
            color,
            backgroundColor,
            fontSize,
            fontWeight,
            fontStyle,
            letterSpacing,
            wordSpacing,
            textBaseline,
            height,
            locale,
            foreground,
            background,
            shadows,
            fontFeatures,
            decoration,
            decorationColor,
            decorationStyle,
            decorationThickness,
          }) => const TextStyle(fontFamily: 'OfflineStubFont'),
    );
    expect(gfStyle.fontFamily, 'OfflineStubFont');
    expect(gfStyle.omitFamilyAndPackage.fontFamily, isNull);

    // Localizations & fallback locale lookup.
    final enData = ShadLocalizationsDataEn();
    expect(enData, isA<ShadLocalizationsData>());
    final fallbackLoaded = await GlobalShadLocalizations.delegate.load(
      const Locale('zz', 'ZZ'),
    );
    expect(fallbackLoaded, isA<ShadLocalizationsData>());
    expect(AppLocaleUtils.findDeviceLocale(), isA<ShadLocale>());

    // Borders & extensions.
    const side = ShadBorderSide(color: Color(0xFF112233), width: 2);
    expect(
      side.toBorderSide(),
      const BorderSide(color: Color(0xFF112233), width: 2),
    );
    final shadBorder = ShadBorder.fromBorderSide(side);
    expect(shadBorder.toBorder(), Border.fromBorderSide(side.toBorderSide()));
    final superBorder = ShadRoundedSuperellipseBorder(
      side: side,
      radius: BorderRadius.circular(8),
    );
    expect(superBorder.toBorder(), isA<RoundedSuperellipseBorder>());

    // Paste-files listeners add/remove idempotently.
    void onFiles(List<ShadClipboardItem> files) {}
    void onError(Object error) {}
    addPasteFilesListener(onFiles);
    removePasteFilesListener(onFiles);
    addPasteFilesErrorListener(onError);
    removePasteFilesErrorListener(onError);

    // DoubleToPrecision & animation effects.
    expect(3.14159.asFixed(2), 3.14);
    expect(const SizeEffect(begin: 0, end: 1), isA<AnimEffect<double>>());
    expect(
      const PaddingEffect(padding: EdgeInsets.all(4)),
      isA<AnimEffect<double>>(),
    );

    // Anchors, portal, focusable, keyboard toolbar, animate & animation builder.
    const ShadAnchorBase anchorAuto = ShadAnchorAuto();
    const ShadAnchorBase anchorManual = ShadAnchor();
    const ShadAnchorBase anchorGlobal = ShadGlobalAnchor(Offset(10, 20));
    expect([anchorAuto, anchorManual, anchorGlobal], hasLength(3));

    for (final page in const [ShadPortalPage(), KeyboardToolbarPage()]) {
      await tester.pumpWidget(
        ProviderScope(
          providers: [themeModeProvider, directionalityProvider],
          child: ShadApp(
            theme: ShadThemeData(),
            home: page,
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    final toolbarFocus = FocusNode();
    addTearDown(toolbarFocus.dispose);
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: Column(
          children: [
            ShadFocusable(
              builder: (_, focused, child) => child!,
              child: const Text('Focusable Child'),
            ),
            ShadAnimate(
              effects: const [SizeEffect()],
              child: const Text('Animated Child'),
            ),
            ShadAnimationBuilder(
              duration: const Duration(milliseconds: 50),
              builder: (_, _) => const Text('Builder Child'),
            ),
            ShadKeyboardToolbar(
              focusNode: toolbarFocus,
              toolbarBuilder: _noopToolbar,
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Focusable Child'), findsOneWidget);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-07: Engine Themes, i18n, Raw Components & Utils');
    onPassed?.call();
  });

  test('REQ-08: Binding expressions & fault diagnostics', () {
    final owner = Object();
    final flag = ZfaSignal<bool>(owner, true);
    final items = ZfaSignal<List<String>>(owner, ['a', 'b']);

    final evaluator = UiExpressionEvaluator(
      owner: owner,
      limits: const UiExpressionLimits(maxDepth: 4, maxEvaluations: 32),
      resolve: (ref) => switch (ref) {
        'ui:/enabled' => flag.value,
        'domain:/items' => items.value,
        'store:Product/sku-1/price' => 19.9,
        _ => null,
      },
    );

    final valid = evaluator.compile(
      'ui:/enabled && !domain:/items.isEmpty && domain:/items.length == 2 && store:Product/sku-1/price > 10',
    );
    expect(valid.isValid, isTrue);
    final eval1 = valid.evaluate();
    expect(eval1.value, isTrue);
    expect(eval1.diagnostic, isNull);

    // Reactive recomputation when signal changes.
    flag.value = false;
    expect(valid.evaluate().value, isFalse);

    // Missing optional reference resolves to null cleanly without throwing.
    final missingRef = evaluator.compile('local:/absent == null');
    expect(missingRef.evaluate().value, isTrue);

    // Syntax error returns typed diagnostic and fails closed to false.
    final syntaxBad = evaluator.compile('((ui:/enabled');
    expect(syntaxBad.isValid, isFalse);
    expect(syntaxBad.diagnostic?.fault, UiExpressionFault.syntax);
    expect(syntaxBad.evaluate().value, isFalse);

    // Nesting limit enforced.
    final tooDeep = evaluator.compile('((((((true))))))');
    expect(tooDeep.isValid, isFalse);
    expect(tooDeep.diagnostic?.fault, UiExpressionFault.limitExceeded);
    expect(tooDeep.evaluate().value, isFalse);

    // Binding resolver emits typed ZfaBindingFault for missing domain slice / unknown scheme.
    final store = ZfaStore(registry: ZfaTypeRegistry());
    final domainState = ZfaDomainState();
    final resolver = ZfaBindingResolver(
      owner: owner,
      store: store,
      domainState: domainState,
    );
    final unknownScheme = resolver.bind('bogus:/foo');
    expect(unknownScheme.diagnostic?.fault, ZfaBindingFault.unknownScheme);
    final missingSlice = resolver.bind('domain:/missing');
    expect(missingSlice.diagnostic?.fault, ZfaBindingFault.missingDomainSlice);

    unknownScheme.dispose();
    missingSlice.dispose();
    resolver.dispose();
    valid.dispose();
    missingRef.dispose();
    syntaxBad.dispose();
    tooDeep.dispose();
    store.dispose();
    print('[PASS] REQ-08: Binding Expressions & Fault Diagnostics');
    onPassed?.call();
  });
}

Widget _noopToolbar(BuildContext context) => const Text('Toolbar');
