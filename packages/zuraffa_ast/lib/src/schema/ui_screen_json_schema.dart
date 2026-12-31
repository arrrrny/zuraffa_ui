// The machine-readable UI vocabulary an agent tool prompt can carry (#267).
//
// `uiScreenJsonSchema()` is the same draft 2020-12 schema published as
// `schema/ui_screen_document.schema.json`, exposed from the pure-Dart AST so a
// headless producer (an LLM tool prompt, an MCP server) can generate valid
// wire JSON without the Flutter package. The two catalogs beside it are the
// closed vocabularies the schema's style and icon fields reference.
import 'dart:convert';

import 'package:zuraffa_ast/src/schema/ui_screen_json_schema_payload.dart';

/// The UiScreenDocument JSON Schema (draft 2020-12), as a decoded map.
///
/// It covers the document envelope, every `UiNode` variant with its fields
/// and `nodeType` discriminator, and the binding URI grammar (including
/// `local:`). Deterministic: the same document always decodes to an equal
/// map. Every call decodes fresh, so a caller may edit the returned map
/// without corrupting the next reader.
Map<String, Object?> uiScreenJsonSchema() =>
    jsonDecode(uiScreenJsonSchemaJson) as Map<String, Object?>;

/// The semantic design-token names a `UiStyle` may reference.
///
/// A style never carries a raw color: `background`, `foreground` and `border`
/// name one of these tokens and the renderer resolves it against the ambient
/// theme (`ZfaThemeTokens` in `zuraffa_ui`). Names are dotted
/// `<surface>.<role>` and listed in the theme's grouping order.
const List<String> uiDesignTokenNames = <String>[
  // Surfaces.
  'surface.primary',
  'surface.card',
  'surface.popover',
  'surface.muted',
  'surface.secondary',
  // Text.
  'text.primary',
  'text.headline',
  'text.body',
  'text.muted',
  'text.onPrimary',
  'text.onAccent',
  'text.onDestructive',
  // Accents.
  'accent.primary',
  'accent.secondary',
  'accent.deal',
  'accent.foreground',
  'accent.muted',
  // Lines and focus.
  'border.default',
  'input.default',
  'ring.focus',
  'destructive.primary',
  'selection.primary',
  'card.foreground',
  'popover.foreground',
];

/// The curated icon wire names a `ZfaIconNode` may carry.
///
/// Kebab-case Lucide names: the renderer splits on `-`/`_` and resolves the
/// camel-case glyph, falling back to `circle-alert` for anything outside this
/// vocabulary. Extending the list is additive.
const List<String> uiSupportedIcons = <String>[
  'plus',
  'minus',
  'check',
  'x',
  'search',
  'settings',
  'user',
  'users',
  'home',
  'menu',
  'chevron-right',
  'chevron-left',
  'chevron-down',
  'chevron-up',
  'circle-alert',
  'circle-check',
  'info',
  'trash',
  'pencil',
  'download',
  'upload',
  'star',
  'heart',
  'bell',
  'calendar',
  'clock',
  'mail',
  'phone',
  'image',
  'camera',
  'arrow-right',
  'arrow-left',
  'arrow-up',
  'arrow-down',
  'log-out',
  'filter',
  'eye',
  'eye-off',
  'lock',
  'copy',
  'share',
  'play',
  'pause',
  'loader-circle',
  'shopping-cart',
];
