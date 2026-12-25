part of '../input.dart';

class ShadInput extends _ShadInputBase {
  /// Creates a text input widget with customizable properties.
  const ShadInput({
    super.key,
    this.initialValue,
    super.placeholder,
    this.controller,
    super.focusNode,
    super.decoration,
    super.undoController,
    TextInputType? keyboardType,
    super.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    super.style,
    super.strutStyle,
    this.textAlign = TextAlign.start,
    super.textDirection,
    this.readOnly = false,
    super.showCursor,
    this.autofocus = false,
    this.obscuringCharacter = '•',
    this.obscureText = false,
    this.autocorrect = true,
    SmartDashesType? smartDashesType,
    SmartQuotesType? smartQuotesType,
    this.enableSuggestions = true,
    this.maxLines = 1,
    super.minLines,
    this.expands = false,
    super.maxLength,
    super.maxLengthEnforcement,
    super.onChanged,
    super.onEditingComplete,
    super.onSubmitted,
    super.onAppPrivateCommand,
    super.inputFormatters,
    this.enabled = true,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorOpacityAnimates,
    super.cursorColor,
    this.selectionHeightStyle = ui.BoxHeightStyle.tight,
    this.selectionWidthStyle = ui.BoxWidthStyle.tight,
    super.keyboardAppearance,
    this.scrollPadding = const EdgeInsets.all(20),
    this.dragStartBehavior = DragStartBehavior.start,
    bool? enableInteractiveSelection,
    super.selectionControls,
    super.onPressed,
    this.onPressedAlwaysCalled = false,
    super.onPressedOutside,
    super.mouseCursor,
    super.scrollController,
    super.scrollPhysics,
    this.autofillHints = const <String>[],
    super.contentInsertionConfiguration,
    this.clipBehavior = Clip.hardEdge,
    super.restorationId,
    this.scribbleEnabled = true,
    this.enableIMEPersonalizedLearning = true,
    super.contextMenuBuilder,
    super.spellCheckConfiguration,
    this.magnifierConfiguration = TextMagnifierConfiguration.disabled,
    super.selectionColor,
    super.padding,
    super.leading,
    super.trailing,
    super.mainAxisAlignment,
    super.crossAxisAlignment,
    super.placeholderStyle,
    super.alignment,
    super.placeholderAlignment,
    super.inputPadding,
    super.gap,
    super.constraints,
    this.stylusHandwritingEnabled =
        EditableText.defaultStylusHandwritingEnabled,
    super.groupId,
    super.scrollbarPadding,
    super.keyboardToolbarBuilder,
    super.top,
    super.bottom,
    super.onLineCountChange,
    super.editableTextSize,
    super.verticalGap,
    super.useBrowserContextMenu,
    super.onPasteFiles,
    super.onPasteFilesError,
  }) : smartDashesType =
           smartDashesType ??
           (obscureText ? SmartDashesType.disabled : SmartDashesType.enabled),
       smartQuotesType =
           smartQuotesType ??
           (obscureText ? SmartQuotesType.disabled : SmartQuotesType.enabled),
       keyboardType =
           keyboardType ??
           (maxLines == 1 ? TextInputType.text : TextInputType.multiline),
       enableInteractiveSelection =
           enableInteractiveSelection ?? (!readOnly || !obscureText),
       assert(
         initialValue == null || controller == null,
         'Either initialValue or controller must be specified',
       );

  /// {@template ShadInput.initialValue}
  /// The initial text value of the input.
  /// Used if [controller] is null; cannot be used with [controller].
  /// {@endtemplate}
  final String? initialValue;


  /// {@template ShadInput.controller}
  /// The controller for managing the text input’s value and selection.
  /// If null, an internal controller is created with [initialValue].
  /// {@endtemplate}
  final TextEditingController? controller;

  /// {@template ShadInput.keyboardType}
  /// The type of keyboard to display for the input.
  /// Defaults to [TextInputType.text] for single-line,
  /// [TextInputType.multiline] otherwise.
  /// {@endtemplate}
  final TextInputType keyboardType;


  /// {@template ShadInput.textCapitalization}
  /// The capitalization behavior for the input text.
  /// Defaults to [TextCapitalization.none].
  /// {@endtemplate}
  final TextCapitalization textCapitalization;

  /// {@template ShadInput.textAlign}
  /// The horizontal alignment of the text within the input.
  /// Defaults to [TextAlign.start].
  /// {@endtemplate}
  final TextAlign textAlign;


  /// {@template ShadInput.readOnly}
  /// Whether the input is read-only.
  /// Defaults to false; if true, editing is disabled but selection may still be
  /// enabled.
  /// {@endtemplate}
  final bool readOnly;


  /// {@template ShadInput.autofocus}
  /// Whether the input automatically receives focus when built.
  /// Defaults to false.
  /// {@endtemplate}
  final bool autofocus;

  /// {@template ShadInput.obscuringCharacter}
  /// The character used to obscure text when [obscureText] is true.
  /// Defaults to '•'.
  /// {@endtemplate}
  final String obscuringCharacter;

  /// {@template ShadInput.obscureText}
  /// Whether the input text is obscured (e.g., for passwords).
  /// Defaults to false; affects [smartDashesType] and [smartQuotesType].
  /// {@endtemplate}
  final bool obscureText;

  /// {@template ShadInput.autocorrect}
  /// Whether autocorrect is enabled for the input.
  /// Defaults to true.
  /// {@endtemplate}
  final bool autocorrect;

  /// {@template ShadInput.smartDashesType}
  /// The smart dashes behavior for the input.
  /// Defaults to enabled if not obscured, disabled if obscured.
  /// {@endtemplate}
  final SmartDashesType smartDashesType;

  /// {@template ShadInput.smartQuotesType}
  /// The smart quotes behavior for the input.
  /// Defaults to enabled if not obscured, disabled if obscured.
  /// {@endtemplate}
  final SmartQuotesType smartQuotesType;

  /// {@template ShadInput.enableSuggestions}
  /// Whether text suggestions are enabled for the input.
  /// Defaults to true.
  /// {@endtemplate}
  final bool enableSuggestions;

  /// {@template ShadInput.maxLines}
  /// The maximum number of lines the input can span.
  /// Defaults to 1; affects [keyboardType].
  /// {@endtemplate}
  final int? maxLines;


  /// {@template ShadInput.expands}
  /// Whether the input expands to fill available vertical space.
  /// Defaults to false; requires [maxLines] and [minLines] to be null.
  /// {@endtemplate}
  final bool expands;

  /// {@template ShadInput.enabled}
  /// Whether the input is interactive.
  /// Defaults to true; if false, the input is disabled and visually dimmed.
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadInput.selectionHeightStyle}
  /// The height style of the selection highlight.
  /// Defaults to [ui.BoxHeightStyle.tight].
  /// {@endtemplate}
  final ui.BoxHeightStyle selectionHeightStyle;

  /// {@template ShadInput.selectionWidthStyle}
  /// The width style of the selection highlight.
  /// Defaults to [ui.BoxWidthStyle.tight].
  /// {@endtemplate}
  final ui.BoxWidthStyle selectionWidthStyle;


  /// {@template ShadInput.scrollPadding}
  /// The padding applied around the input when scrolling to keep it visible.
  /// Defaults to EdgeInsets.all(20).
  /// {@endtemplate}
  final EdgeInsets scrollPadding;

  /// {@template ShadInput.dragStartBehavior}
  /// The behavior for starting a drag gesture.
  /// Defaults to [DragStartBehavior.start].
  /// {@endtemplate}
  final DragStartBehavior dragStartBehavior;

  /// {@template ShadInput.enableInteractiveSelection}
  /// Whether interactive text selection is enabled.
  /// Defaults to true unless [readOnly] or [obscureText] is true.
  /// {@endtemplate}
  final bool enableInteractiveSelection;

  /// {@template ShadInput.onPressedAlwaysCalled}
  /// Whether [onPressed] is called even when selection is active.
  /// Defaults to false; if true, always triggers on tap.
  /// {@endtemplate}
  final bool onPressedAlwaysCalled;

  /// {@template ShadInput.autofillHints}
  /// Hints for autofill services to suggest values.
  /// Defaults to an empty list.
  /// {@endtemplate}
  final Iterable<String>? autofillHints;


  /// {@template ShadInput.clipBehavior}
  /// The clip behavior for the input’s content.
  /// Defaults to [Clip.hardEdge].
  /// {@endtemplate}
  final Clip clipBehavior;


  /// {@template ShadInput.scribbleEnabled}
  /// Whether scribble (handwriting) input is enabled.
  /// Defaults to true.
  /// {@endtemplate}
  final bool scribbleEnabled;

  /// {@macro flutter.widgets.editableText.stylusHandwritingEnabled}
  final bool stylusHandwritingEnabled;

  /// {@template ShadInput.enableIMEPersonalizedLearning}
  /// Whether the IME can use personalized learning data.
  /// Defaults to true.
  /// {@endtemplate}
  final bool enableIMEPersonalizedLearning;

  /// {@template ShadInput.magnifierConfiguration}
  /// Configuration for the text magnifier.
  /// Defaults to [TextMagnifierConfiguration.disabled].
  /// {@endtemplate}
  final TextMagnifierConfiguration magnifierConfiguration;

  /// A constant representing no maximum length for the input.
  static const int noMaxLength = -1;

  /// Whether text selection is enabled, based on [enableInteractiveSelection].
  bool get selectionEnabled => enableInteractiveSelection;

  @override
  State<ShadInput> createState() => ShadInputState();
}
