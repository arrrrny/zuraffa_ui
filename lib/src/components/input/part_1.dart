part of '../input.dart';

String? _localizedLabel(
  ContextMenuButtonType type,
  ShadLocalizationsData l,
) {
  return switch (type) {
    ContextMenuButtonType.cut => l.input.cut,
    ContextMenuButtonType.copy => l.input.copy,
    ContextMenuButtonType.paste => l.input.paste,
    ContextMenuButtonType.selectAll => l.input.selectAll,
    _ => null,
  };
}

/// A customizable text input field with optional leading and trailing widgets.
///
/// The [ShadInput] widget provides a styled text field with support for
/// placeholders, leading/trailing decorations, and extensive text editing
/// features. It integrates
/// with [ShadTheme] for consistent styling and supports advanced interactions
/// like selection, context menus, and autofill.
