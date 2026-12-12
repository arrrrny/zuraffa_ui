import 'dart:convert';

import 'package:disco/disco.dart';
import 'package:example/catalog_intents.dart';
import 'package:example/draft_binding.dart';
import 'package:example/product.dart' as catalog;
import 'package:example/common/app_bar.dart';
import 'package:example/common/extensions.dart';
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
import 'package:example/pages/list_sheet.dart';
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
import 'package:example/pages/sticky_section_list.dart';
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
import 'package:example/pages/typography.dart';
import 'package:example/pages/ui_screen_migration.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  SolidartConfig.devToolsEnabled = false;
  runApp(const App());
}

// Maps the routes to the specific widget page.
final routes = <String, WidgetBuilder>{
  '/dynamic-catalog': (_) => const DynamicCatalogPage(),
  '/accordion': (_) => const AccordionPage(),
  '/alert': (_) => const AlertPage(),
  '/avatar': (_) => const AvatarPage(),
  '/badge': (_) => const BadgePage(),
  '/breadcrumb': (_) => const BreadcrumbPage(),
  '/button': (_) => const ButtonPage(),
  '/calendar': (_) => const CalendarPage(),
  '/card': (_) => const CardPage(),
  '/checkbox': (_) => const CheckboxPage(),
  '/checkbox-form-field': (_) => const CheckboxFormFieldPage(),
  '/context-menu': (_) => const ContextMenuPage(),
  '/date-picker': (_) => const DatePickerPage(),
  '/date-picker-form-field': (_) => const DatePickerFormFieldPage(),
  '/dialog': (_) => const DialogPage(),
  '/divider': (_) => const SeparatorPage(),
  '/icon-button': (_) => const IconButtonPage(),
  '/input': (_) => const InputPage(),
  '/input-OTP': (_) => const InputOTPPage(),
  '/input-OTP-form-field': (_) => const InputOTPFormFieldPage(),
  '/input-form-field': (_) => const InputFormFieldPage(),
  '/item': (_) => const ItemPage(),
  '/keyboard-toolbar': (_) => const KeyboardToolbarPage(),
  '/list-sheet': (_) => const ListSheetPage(),
  '/menubar': (_) => const MenubarPage(),
  '/popover': (_) => const PopoverPage(),
  '/portal': (_) => const ShadPortalPage(),
  '/progress': (_) => const ProgressPage(),
  '/radio-group': (_) => const RadioPage(),
  '/radio-group-form-field': (_) => const RadioGroupFormFieldPage(),
  '/resizable': (_) => const ResizablePage(),
  '/select': (_) => const SelectPage(),
  '/select-form-field': (_) => const SelectFormFieldPage(),
  '/sheet': (_) => const SheetPage(),
  '/slider': (_) => const SliderPage(),
  '/sonner': (_) => const SonnerPage(),
  '/sticky-section-list': (_) => const StickySectionListPage(),
  '/switch': (_) => const SwitchPage(),
  '/switch-form-field': (_) => const SwitchFormFieldPage(),
  '/table': (_) => const TablePage(),
  '/tabs': (_) => const TabsPage(),
  '/textarea': (_) => const TextareaPage(),
  '/textarea-form-field': (_) => const TextareaFormFieldPage(),
  '/time-picker': (_) => const TimePickerPage(),
  '/time-picker-form-field': (_) => const TimePickerFormFieldPage(),
  '/toast': (_) => const ToastPage(),
  '/toggle': (_) => const TogglePage(),
  '/toggle-group': (_) => const ToggleGroupPage(),
  '/tooltip': (_) => const TooltipPage(),
  '/typography': (_) => const TypographyPage(),
  '/ui-screen': (_) => const UiScreenMigrationPage(),
};
final routeToNameRegex = RegExp('(?:^/|-)([a-zA-Z])');

final themeModeProvider = Provider((_) => Signal(ThemeMode.light));

final directionalityProvider = Provider((context) => Signal(TextDirection.ltr));

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      providers: [themeModeProvider, directionalityProvider],
      child: SignalBuilder(
        builder: (context, _) {
          final themeMode = themeModeProvider.of(context).value;
          final directionality = directionalityProvider.of(context).value;
          // Custom App example
          // return ShadApp.custom(
          //   themeMode: themeMode,
          //   darkTheme: ShadThemeData(
          //     brightness: Brightness.dark,
          //     colorScheme: const ShadSlateColorScheme.dark(),
          //   ),
          //   appBuilder: (context) {
          //     return MaterialApp(
          //       routes: routes,
          //       theme: Theme.of(context),
          //       home: const MainPage(),
          //       localizationsDelegates: const [
          //         GlobalShadLocalizations.delegate,
          //       ],
          //       builder: (context, child) {
          //         return Directionality(
          //           textDirection: directionality,
          //           child: ShadAppBuilder(child: child!),
          //         );
          //       },
          //     );
          //   },
          // );
          return ShadApp(
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            routes: routes,
            theme: ShadThemeData(
              brightness: Brightness.light,
              colorScheme: const ShadZincColorScheme.light(
                // Example of adding a custom color to the color scheme
                /* 
                  custom: {
                     'myCustomColor': Color.fromARGB(255, 177, 4, 196),
                   },
                  */
              ),
              // Example with google fonts
              // textTheme: ShadTextTheme.fromGoogleFont(
              //   GoogleFonts.lavishlyYours,
              // ),

              // Example of custom font family
              // textTheme: ShadTextTheme(family: 'UbuntuMono'),

              // Example to disable the secondary border
              // disableSecondaryBorder: true,

              // Example of extending the ShadTextTheme with a new custom style and name (see `/typography` page for usage example).
              textTheme: ShadTextTheme(
                custom: {
                  'myCustomStyle': const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.blue,
                  ),
                },
              ),
            ),
            darkTheme: ShadThemeData(
              brightness: Brightness.dark,
              colorScheme: const ShadZincColorScheme.dark(),
              // Example of custom font family
              // textTheme: ShadTextTheme(family: 'UbuntuMono'),

              // Example of extending the ShadTextTheme with a new custom style and name (see `/typography` page for usage example).
              textTheme: ShadTextTheme(
                custom: {
                  'myCustomStyle': const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.green,
                  ),
                },
              ),
            ),
            home: const MainPage(),
            builder: (context, child) {
              return Directionality(
                textDirection: directionality,
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final search = Signal('');

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        titleWidget: ShadInput(
          placeholder: const Text('Search Zuraffa UI component'),
          onChanged: search.set,
        ),
      ),
      body: SignalBuilder(
        builder: (context, child) {
          final filteredRoutes = {
            for (final k in routes.keys.where(
              (k) => k.toLowerCase().contains(search().toLowerCase()),
            ))
              k: routes[k]!,
          };

          return ListView.builder(
            itemCount: filteredRoutes.length,
            itemBuilder: (BuildContext context, int index) {
              final route = filteredRoutes.keys.elementAt(index);

              final name = route.replaceAllMapped(
                routeToNameRegex,
                (match) => match.group(0)!.substring(1).toUpperCase(),
              );

              return Material(
                child: ListTile(
                  title: Text(name),
                  onTap: () {
                    Navigator.of(context).pushNamed(route);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// The end-to-end dynamic catalog showcase (ZUI-017).
///
/// Loads the committed [UiScreenDocument] JSON, seeds a [ZfaStore] with the
/// generated product entities, and renders the document through
/// [UiScreenRenderer] with a two-way [ZfaUiStateBinder] for the draft editor.
class DynamicCatalogPage extends StatefulWidget {
  const DynamicCatalogPage({super.key});

  @override
  State<DynamicCatalogPage> createState() => _DynamicCatalogPageState();
}

class _DynamicCatalogPageState extends State<DynamicCatalogPage> {
  final Object _owner = Object();
  late final ZfaStore _store;
  late final ZfaDomainState _domainState;
  late final ZfaSignal<Object?> _products;
  late final ZfaSignal<String> _status;
  late final CatalogController _catalogController;
  late final UiActionDispatcher _actions;
  late final ZfaBindingResolver _resolver;

  DraftBinding? _draft;
  UiScreenDocument? _document;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        catalog.Product.descriptor,
        UiScreenDocument.descriptor,
      ]),
    );
    for (final product in catalog.ProductMockData.list(count: 6)) {
      _store.upsert(catalog.Product.descriptor, product);
    }
    // The entity the draft editor edits: not part of the listed catalog.
    _store.upsert(
      catalog.Product.descriptor,
      catalog.Product.fromTrusted(
        sku: 'draft-1',
        name: 'Draft product',
        price: 29.90,
        inStock: false,
      ),
    );
    _domainState = ZfaDomainState();
    _products = ZfaSignal<Object?>(
      _owner,
      AsyncSlice<Object?>.ready(data: const <Object?>[], isRefreshing: false),
    );
    _domainState.register('/products', _products);
    // The intent handlers publish what they did here; the bottom bar binds it.
    _status = ZfaSignal<String>(_owner, 'Draft dirty');
    _domainState.register('/catalogStatus', _status);
    _resolver =
        ZfaBindingResolver(
            owner: _owner,
            store: _store,
            domainState: _domainState,
          )
          ..registerType(
            catalog.Product.descriptor,
            resolvePath: catalog.Product.resolvePath,
          )
          ..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );
    _catalogController = CatalogController(owner: _owner);
    _actions = catalogActionDispatcher(onIntent: _handleIntent);
    _load();
  }

  /// Executes one decoded intent from the document.
  void _handleIntent(CatalogIntent intent, String sourceContractId) {
    switch (intent.kind) {
      case 'reload_products':
        _products.value = const AsyncSlice<Object?>.loading();
        _products.value = const AsyncSlice<Object?>.ready(
          data: <Object?>[],
          isRefreshing: false,
        );
        _status.value = 'Products reloaded';
      case 'save_draft':
        // The draft-to-entity mirror has already written the entity; saving
        // is the acknowledgement the document's buttons ask for.
        _status.value = 'Draft saved';
      case 'apply_filters':
        _status.value = 'Filters applied';
      case 'select_product':
        _status.value = 'Selected ${intent.payload['sku']}';
      case 'sort_products':
        _status.value =
            'Sorted ${intent.payload['field']} ${intent.payload['direction']}';
      default:
        _status.value = 'Unhandled ${intent.kind}';
    }
  }

  /// Mirrors the draft editor into the entity its price tag binds to.
  ///
  /// Runs from the lens write, not a `ZfaEffect`: an effect that writes to the
  /// store subscribes itself to the store revision and loops (see
  /// [DraftBinding]).
  void _syncDraftEntity(Map<String, Object?> values) {
    _store.upsert(
      catalog.Product.descriptor,
      catalog.Product.fromTrusted(
        sku: 'draft-1',
        name: values['name'] as String? ?? '',
        price: (values['price'] as num?)?.toDouble() ?? 0,
        inStock: values['inStock'] as bool? ?? false,
      ),
    );
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString(
        'lib/dynamic_catalog_screen.json',
      );
      final decoded = UiScreenDocument.fromWire(
        jsonDecode(raw) as Map<String, Object?>,
      );
      final document = switch (decoded) {
        BoundaryOk<UiScreenDocument>(:final value) => value,
        BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
          '${violations.first.path}: expected ${violations.first.expected}, '
          'got ${violations.first.actual}',
        ),
      };
      // The document's initialLocalParams IS the draft seed: the page and the
      // e2e harness both read it, so they cannot drift.
      final seed = document.initialLocalParams['draft'];
      final draft = DraftBinding(
        owner: _owner,
        draft: seed is Map
            ? Map<String, Object?>.from(seed)
            : const <String, Object?>{},
        onDraftChanged: _syncDraftEntity,
      );
      if (!mounted) return;
      setState(() {
        _document = document;
        _draft = draft;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _catalogController.dispose();
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final document = _document;
    final error = _error;
    if (error != null) {
      return Center(child: Text('Catalog failed to load: $error'));
    }
    if (document == null) {
      return const Center(child: ShadProgress(semanticsLabel: 'Loading'));
    }
    return UiScreenRenderer.fromDocument(
      document,
      controller: _catalogController,
      store: _store,
      resolver: _resolver,
      uiState: _draft?.binder,
      actions: _actions,
    );
  }
}
