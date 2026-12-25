/// The zuraffa_ui package barrel: the skin lane's certified vocabulary.
///
/// The identified `Zfa*` names — the app shell (ZuraffaApp), the certified
/// components, the theme aliases (ZfaTheme/ZfaThemeData) and the contract kit
/// — are the primary surface; skins import only this file. A small curated
/// set of engine `Shad*` types the certified API touches (button size/variant,
/// the theme base, toast variants, toaster state, border, position, and the
/// live-UI issue types) is re-exported so barrel consumers can name them;
/// the rest of the raw `Shad*` engine surface stays internal and is reachable
/// through `package:zuraffa_ui/zfa.dart`.
library;

export 'src/components/button.dart' show ShadButtonSize, ShadButtonVariant;
export 'src/components/toast.dart'
    show ShadToast, ShadToastVariant, ShadToaster, ShadToasterState;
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
export 'src/theme/theme.dart' show ShadTheme;
export 'src/utils/border.dart' show ShadBorder, ShadBorderSide;
export 'src/utils/position.dart' show ShadPosition;
export 'src/widgets/live_ui_screen_renderer.dart'
    show UiScreenLiveIssue, UiScreenLiveIssueKind;
