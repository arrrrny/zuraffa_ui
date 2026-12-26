/// The zuraffa_ui package barrel: the skin lane's certified vocabulary.
///
/// Only identified `Zfa*` names are exported here — the app shell
/// (ZuraffaApp), the certified components, the theme aliases
/// (ZfaTheme/ZfaThemeData) and the contract kit. Raw `Shad*` engine names
/// are internal: reachable through the engine library
/// `package:zuraffa_ui/zfa.dart`, not through this barrel.
///
/// #360 adds the two leaf engine enums the identified `ZfaButton` signature
/// names (`ShadButtonSize`, `ShadButtonVariant`), which were flagged by
/// `api_summary --check` (a). The three other flagged types — `ShadTheme`,
/// `ShadThemeData`, `ShadToasterState` — are typedef targets of the
/// identified `ZfaTheme`/`ZfaThemeData`/`ZfaToasterState` aliases, so
/// `api_summary` flags their raw names; exporting them raw transitively
/// drags their entire public theme surface into the barrel as new (a) gaps
/// (measured: 5 → 47 → 15 → …). That widening is the dead end the repo
/// recorded (workflow note: "widening rejected as a dead end"; it would
/// also contradict the Zfa*-only barrel intent and #311), so they are
/// deliberately NOT exported here and tracked as a documented blocker
/// requiring a maintainer decision (out-of-scope widening vs the
/// issue-forbidden blanket opt-out). The eight hand-written private types
/// that leaked into public signatures were renamed public and are reachable
/// via `zfa.dart` (clears the hand-written half of (b)); the generated
/// `_$*Theme` mixin bases are the issue's policy/upstream item (see PR).
library;

// #360: the two leaf engine enums the identified ZfaButton signature names,
// re-exported from the primary barrel (no cascade — enums have no public
// package-transitive surface).
export 'src/components/button.dart' show ShadButtonSize, ShadButtonVariant;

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
