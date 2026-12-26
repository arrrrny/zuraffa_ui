part of '../input.dart';

// Configuration fields of ShadInput, extracted so the widget stays under the
// 600-LOC ceiling. Public API is unchanged: the fields are inherited and
// the const constructor still forwards them.

abstract class _ShadInputBase extends StatefulWidget {
  const _ShadInputBase({
    super.key,
    this.placeholder,
    this.focusNode,
    this.decoration,
    this.undoController,
    this.textInputAction,
    this.style,
    this.strutStyle,
    this.textDirection,
    this.showCursor,
    this.minLines,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.onAppPrivateCommand,
    this.inputFormatters,
    this.cursorWidth,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorOpacityAnimates,
    this.cursorColor,
    this.keyboardAppearance,
    this.selectionControls,
    this.onPressed,
    this.onPressedOutside,
    this.mouseCursor,
    this.scrollController,
    this.scrollPhysics,
    this.contentInsertionConfiguration,
    this.restorationId,
    this.contextMenuBuilder,
    this.spellCheckConfiguration,
    this.selectionColor,
    this.padding,
    this.leading,
    this.trailing,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.placeholderStyle,
    this.alignment,
    this.placeholderAlignment,
    this.inputPadding,
    this.gap,
    this.constraints,
    this.groupId,
    this.scrollbarPadding,
    this.keyboardToolbarBuilder,
    this.top,
    this.bottom,
    this.onLineCountChange,
    this.editableTextSize,
    this.verticalGap,
    this.useBrowserContextMenu,
    this.onPasteFiles,
    this.onPasteFilesError,
  });

  /// {@template ShadInput.placeholder}
  /// The widget displayed when the input is empty.
  /// Typically a [Text] widget, styled with [placeholderStyle].
  /// {@endtemplate}
  final Widget? placeholder;

  /// {@template ShadInput.focusNode}
  /// The focus node for controlling focus behavior.
  /// If null, an internal focus node is created.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template ShadInput.decoration}
  /// The decoration applied to the input field.
  /// Merged with the theme’s default decoration if provided.
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadInput.undoController}
  /// The controller for managing undo/redo history.
  /// If null, undo functionality is not provided.
  /// {@endtemplate}
  final UndoHistoryController? undoController;

  /// {@template ShadInput.textInputAction}
  /// The action to perform when the user submits the input.
  /// Defaults to null, relying on platform behavior.
  /// {@endtemplate}
  final TextInputAction? textInputAction;

  /// {@template ShadInput.style}
  /// The text style for the input content.
  /// Defaults to the theme’s muted style with foreground color if not
  /// specified.
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template ShadInput.strutStyle}
  /// The strut style for controlling line spacing.
  /// Defaults to null, relying on the text style.
  /// {@endtemplate}
  final StrutStyle? strutStyle;

  /// {@template ShadInput.textDirection}
  /// The directionality of the text (e.g., LTR or RTL).
  /// Defaults to null, inheriting from the context.
  /// {@endtemplate}
  final TextDirection? textDirection;

  /// {@template ShadInput.showCursor}
  /// Whether to display the cursor in the input.
  /// Defaults to null, relying on Flutter’s default behavior.
  /// {@endtemplate}
  final bool? showCursor;

  /// {@template ShadInput.minLines}
  /// The minimum number of lines the input should display.
  /// Defaults to null; must be less than or equal to maxLines.
  /// {@endtemplate}
  final int? minLines;

  /// {@template ShadInput.maxLength}
  /// The maximum length of the input text.
  /// Defaults to null (no limit); enforced by [maxLengthEnforcement].
  /// {@endtemplate}
  final int? maxLength;

  /// {@template ShadInput.maxLengthEnforcement}
  /// How the [maxLength] is enforced.
  /// Defaults to platform-specific behavior if not specified.
  /// {@endtemplate}
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// {@template ShadInput.onChanged}
  /// Callback invoked when the input text changes.
  /// Provides the new text value.
  /// {@endtemplate}
  final ValueChanged<String>? onChanged;

  /// {@template ShadInput.onEditingComplete}
  /// Callback invoked when editing is completed (e.g., via keyboard action).
  /// Does not provide the text value.
  /// {@endtemplate}
  final VoidCallback? onEditingComplete;

  /// {@template ShadInput.onSubmitted}
  /// Callback invoked when the user submits the input (e.g., pressing Enter).
  /// Provides the submitted text value.
  /// {@endtemplate}
  final ValueChanged<String>? onSubmitted;

  /// {@template ShadInput.onAppPrivateCommand}
  /// Callback for handling private app commands.
  /// Provides action and data for platform-specific features.
  /// {@endtemplate}
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// {@template ShadInput.inputFormatters}
  /// The list of formatters to apply to the input text.
  /// Controls text transformation (e.g., masking, filtering).
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template ShadInput.cursorWidth}
  /// The width of the cursor.
  /// Defaults to 2.0 pixels.
  /// {@endtemplate}
  final double? cursorWidth;

  /// {@template ShadInput.cursorHeight}
  /// The height of the cursor.
  /// Defaults to null, matching the text height.
  /// {@endtemplate}
  final double? cursorHeight;

  /// {@template ShadInput.cursorRadius}
  /// The radius of the cursor’s corners.
  /// Defaults to null (sharp edges).
  /// {@endtemplate}
  final Radius? cursorRadius;

  /// {@template ShadInput.cursorOpacityAnimates}
  /// Whether the cursor opacity animates when blinking.
  /// Defaults to false, relying on EditableText default value.
  /// {@endtemplate}
  final bool? cursorOpacityAnimates;

  /// {@template ShadInput.cursorColor}
  /// The color of the cursor.
  /// Defaults to the theme’s primary color if not specified.
  /// {@endtemplate}
  final Color? cursorColor;

  /// {@template ShadInput.keyboardAppearance}
  /// The appearance (brightness) of the keyboard.
  /// Defaults to the theme’s brightness if not specified.
  /// {@endtemplate}
  final Brightness? keyboardAppearance;

  /// {@template ShadInput.selectionControls}
  /// Custom controls for text selection handles.
  /// Defaults to platform-specific controls if not specified.
  /// {@endtemplate}
  final TextSelectionControls? selectionControls;

  /// {@template ShadInput.onPressed}
  /// Callback invoked when the input field is tapped.
  /// Useful for custom tap handling, e.g., in read-only mode.
  /// {@endtemplate}
  final GestureTapCallback? onPressed;

  /// {@template ShadInput.onPressedOutside}
  /// Callback invoked when tapping outside the input field.
  /// Useful for handling focus dismissal or other actions.
  /// {@endtemplate}
  final TapRegionCallback? onPressedOutside;

  /// {@template ShadInput.mouseCursor}
  /// The cursor displayed when hovering over the input.
  /// Defaults to [WidgetStateMouseCursor.textable].
  /// {@endtemplate}
  final MouseCursor? mouseCursor;

  /// {@template ShadInput.scrollController}
  /// The controller for managing scrolling within the input.
  /// Defaults to null (no custom scrolling).
  /// {@endtemplate}
  final ScrollController? scrollController;

  /// {@template ShadInput.scrollPhysics}
  /// The physics applied to scrolling within the input.
  /// Defaults to null, relying on platform defaults.
  /// {@endtemplate}
  final ScrollPhysics? scrollPhysics;

  /// {@template ShadInput.contentInsertionConfiguration}
  /// Configuration for content insertion (e.g., paste handling).
  /// Defaults to null, using default behavior.
  /// {@endtemplate}
  final ContentInsertionConfiguration? contentInsertionConfiguration;

  /// {@template ShadInput.restorationId}
  /// The ID for restoring the input’s state across sessions.
  /// Defaults to null (no restoration).
  /// {@endtemplate}
  final String? restorationId;

  /// {@template ShadInput.contextMenuBuilder}
  /// Custom builder for the context menu (e.g., copy/paste).
  /// Defaults to a simple toolbar with copy/cut/paste buttons styled with
  /// [ShadTheme].
  /// {@endtemplate}
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// {@template ShadInput.spellCheckConfiguration}
  /// Configuration for spell checking in the input.
  /// Defaults to null (no spell checking).
  /// {@endtemplate}
  final SpellCheckConfiguration? spellCheckConfiguration;

  /// {@template ShadInput.selectionColor}
  /// The color of the text selection highlight.
  /// Defaults to the theme’s selection color when focused.
  /// {@endtemplate}
  final Color? selectionColor;

  /// {@template ShadInput.padding}
  /// The padding around the entire input, including decorations.
  /// Defaults to theme’s input padding if not specified.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadInput.leading}
  /// The widget displayed before the input field.
  /// Typically an icon or small graphic.
  /// {@endtemplate}
  final Widget? leading;

  /// {@template ShadInput.trailing}
  /// The widget displayed after the input field.
  /// Typically an icon or small graphic.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template ShadInput.mainAxisAlignment}
  /// The main axis alignment of the input’s row (horizontal).
  /// Defaults to [MainAxisAlignment.start] if not specified.
  /// {@endtemplate}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@template ShadInput.crossAxisAlignment}
  /// The cross axis alignment of the input’s row (vertical).
  /// Defaults to [CrossAxisAlignment.center] if not specified.
  /// {@endtemplate}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@template ShadInput.placeholderStyle}
  /// The text style for the placeholder when the input is empty.
  /// Defaults to the theme’s muted style if not specified.
  /// {@endtemplate}
  final TextStyle? placeholderStyle;

  /// {@template ShadInput.alignment}
  /// The alignment of the input field.
  /// Defaults to [Alignment.topLeft] if not specified.
  /// {@endtemplate}
  final AlignmentGeometry? alignment;

  /// {@template ShadInput.placeholderAlignment}
  /// The alignment of the placeholder within the input field.
  /// Defaults to [Alignment.topLeft] if not specified.
  /// {@endtemplate}
  final AlignmentGeometry? placeholderAlignment;

  /// {@template ShadInput.inputPadding}
  /// The padding around the editable text within the input field.
  /// Defaults to [EdgeInsets.zero] if not specified.
  /// {@endtemplate}
  final EdgeInsetsGeometry? inputPadding;

  /// {@template ShadInput.gap}
  /// The gap between the input field and its leading/trailing widgets.
  /// Defaults to 8 if not specified.
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadInput.constraints}
  /// The constraints of the input field.
  ///
  /// By default only minHeight is set, based on the [style] and
  /// [placeholderStyle].
  /// {@endtemplate}
  final BoxConstraints? constraints;

  /// {@macro flutter.widgets.editableText.groupId}
  final Object? groupId;

  /// {@template ShadInput.scrollbarPadding}
  /// The padding around the scrollbar.
  ///
  /// Defaults to null if not specified.
  /// {@endtemplate}
  final EdgeInsetsGeometry? scrollbarPadding;

  /// {@macro ShadKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  /// {@template ShadInput.top}
  /// The widget displayed above the input field.
  /// {@endtemplate}
  final Widget? top;

  /// {@template ShadInput.bottom}
  /// The widget displayed below the input field.
  /// {@endtemplate}
  final Widget? bottom;

  /// {@template ShadInput.onLineCountChange}
  /// The callback that is called when the line count changes.
  /// The current line count is passed as an argument.
  ///
  /// **NOTE**: If the input doesn't get an higher height, this callback
  /// won't be called.
  /// For example, if the maxLines limit has been reached.
  /// {@endtemplate}
  final ValueChanged<int>? onLineCountChange;

  /// {@template ShadInput.editableTextSize}
  /// The size of the EditableText widget.
  ///
  /// Defaults to null if not specified.
  /// {@endtemplate}
  final Size? editableTextSize;

  /// {@template ShadInput.verticalGap}
  /// The gap between the input field and its top/bottom widgets.
  ///
  /// Defaults to 0 if not specified.
  /// {@endtemplate}
  final double? verticalGap;

  /// {@template ShadInput.useBrowserContextMenu}
  /// Whether to use the browser's native context menu on web.
  ///
  /// When `true` on web, the native browser context menu is shown instead of
  /// the custom [ShadContextMenu]. This enables native paste (including file
  /// paste), spellcheck, and browser accessibility features.
  ///
  /// Has no effect on non-web platforms.
  ///
  /// Defaults to `true` on web, `false` otherwise.
  /// {@endtemplate}
  final bool? useBrowserContextMenu;

  /// {@template ShadInput.onPasteFiles}
  /// Called when files are pasted from the clipboard on web.
  ///
  /// Invoked on Ctrl+V / Cmd+V when the input is focused and the clipboard
  /// contains file data. Normal text paste still proceeds regardless.
  ///
  /// Only works on web. On other platforms, this callback is never invoked.
  /// {@endtemplate}
  final ValueChanged<List<ShadClipboardItem>>? onPasteFiles;

  /// {@template ShadInput.onPasteFilesError}
  /// Called when an error occurs while extracting files from the clipboard.
  ///
  /// Only works on web. On other platforms, this callback is never invoked.
  /// {@endtemplate}
  final ValueChanged<Object>? onPasteFilesError;
}
