/// The zuraffa_ui package barrel: the skin lane's certified vocabulary.
///
/// Only identified `Zfa*` names are exported here — the app shell
/// (ZuraffaApp), the certified components, the theme aliases
/// (ZfaTheme/ZfaThemeData) and the contract kit. Raw `Shad*` engine names
/// are internal: they are reachable through the engine library
/// `package:zuraffa_ui/zfa.dart`, never through this barrel. Skins import
/// only this file.
library;

// Engine binding vocabulary, re-exported by name so a barrel-only skin can
// name them without importing the engine library. These types are defined in
// lib/src/binding/zfa_binding_resolver.dart and surfaced in public signatures
// (slice_preview.dart registerDomain, zfa.dart ZfaBindingResolver). This named
// re-export clears the primary-barrel "exposes unexported types" finding (#2)
// and makes the Zfa* binding types reachable from the certified barrel,
// matching the #360/#448 export pattern. The strict api_summary #1 finding for
// these concrete lib/src types is a tool limitation (api_summary does not credit
// re-exports for concrete src declarations; greening #1 needs a public
// declaration/alias or a maintainer allowlist), so it is reported to the pool
// per #448 rather than weakened with the blanket opt-out or polluted with
// redundant aliases. Named `show` keeps the re-export to exactly these types.
export 'src/binding/zfa_binding_resolver.dart'
    show
        ZfaBindingDiagnostic,
        ZfaBindingFault,
        ZfaBindingType,
        ZfaBoundSignal,
        ZfaDomainState;

export 'src/identified/app/zuraffa_app.dart';
export 'src/identified/components/zfa_button.dart';
export 'src/identified/components/zfa_card.dart';
export 'src/identified/components/zfa_command_palette.dart';
export 'src/identified/components/zfa_context_menu.dart';
export 'src/identified/components/zfa_dialog.dart';
export 'src/identified/components/zfa_input.dart';
export 'src/identified/components/zfa_sheet.dart';
export 'src/identified/components/zfa_split_pane.dart';
export 'src/identified/components/zfa_tab_strip.dart';
export 'src/identified/components/zfa_title_bar.dart';
export 'src/identified/components/zfa_toaster.dart';
export 'src/identified/components/zfa_tree_view.dart';
export 'src/identified/contract/skin_contract_kit.dart';
export 'src/identified/theme/zfa_theme.dart';
