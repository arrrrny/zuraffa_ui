/// The zuraffa_ui package barrel: the skin lane's certified vocabulary.
///
/// The certified surface is the identified `Zfa*` names — the app shell
/// (ZuraffaApp), the certified components, the theme aliases
/// (ZfaTheme/ZfaThemeData) and the contract kit — plus the handful of
/// engine types that appear in this barrel's public API signatures, which
/// are re-exported so a caller importing only this barrel can name them
/// (the primary barrel must stay self-contained for its own signatures).
/// All other raw `Shad*` engine names are internal to the engine library
/// `package:zuraffa_ui/zfa.dart`. Skins import only this file.
library;

export 'src/components/button.dart' show ShadButtonSize, ShadButtonVariant;
export 'src/components/toast.dart' show ShadToasterState;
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
export 'src/theme/data.dart' show ShadThemeData;
export 'src/theme/theme.dart' show ShadTheme;
