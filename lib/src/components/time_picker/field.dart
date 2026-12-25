part of '../time_picker.dart';

/// {@template ShadTimePickerField}
/// A single input field for [ShadTimePicker], used for hour, minute, or second
/// input.
/// {@endtemplate}
class ShadTimePickerField extends StatefulWidget {
  /// {@macro ShadTimePickerField}
  const ShadTimePickerField({
    super.key,
    this.label,
    this.placeholder,
    this.controller,
    this.gap,
    this.style,
    this.labelStyle,
    this.onChanged,
    this.focusNode,
    this.width,
    this.padding,
    this.decoration,
    this.enabled = true,
    this.keyboardToolbarBuilder,
  });

  /// {@template ShadTimePickerField.label}
  /// The label widget to display above the input field.
  ///
  /// Typically a [Text] widget describing the field.
  /// {@endtemplate}
  final Widget? label;

  /// {@template ShadTimePickerField.placeholder}
  /// The placeholder widget to display when the input field is empty.
  ///
  /// Typically a [Text] widget providing a hint of the expected input.
  /// {@endtemplate}
  final Widget? placeholder;

  /// {@template ShadTimePickerField.controller}
  /// The text editing controller for the input field.
  ///
  /// Manages the text input and selection for the time picker field. Uses
  /// [ShadTimePickerTextEditingController].
  /// {@endtemplate}
  final ShadTimePickerTextEditingController? controller;

  /// {@template ShadTimePickerField.gap}
  /// The vertical gap between the label and the input field.
  ///
  /// Defaults to `2`.
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadTimePickerField.style}
  /// The text style for the input field's text.
  ///
  /// Defines the appearance of the entered time value.
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template ShadTimePickerField.labelStyle}
  /// The text style for the label widget.
  ///
  /// Defines the appearance of the field's label.
  /// {@endtemplate}
  final TextStyle? labelStyle;

  /// {@template ShadTimePickerField.onChanged}
  /// Callback function invoked when the text in the input field changes.
  ///
  /// Provides the current text value as an argument.
  /// {@endtemplate}
  final ValueChanged<String>? onChanged;

  /// {@template ShadTimePickerField.focusNode}
  /// Focus node to control the focus state of the input field.
  ///
  /// If null, a default [FocusNode] will be created internally.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template ShadTimePickerField.width}
  /// The width of the input field.
  ///
  /// Defaults to `58`.
  /// {@endtemplate}
  final double? width;

  /// {@template ShadTimePickerField.padding}
  /// Padding around the input field's content area.
  ///
  /// Defaults to `EdgeInsets.symmetric(horizontal: 12, vertical: 8)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadTimePickerField.decoration}
  /// The visual decoration of the input field.
  ///
  /// Uses [ShadDecoration] to define borders, colors, and more.
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadTimePickerField.enabled}
  /// Whether the input field is enabled.
  ///
  /// When disabled, the field cannot be interacted with and visually appears
  /// disabled. Defaults to `true`.
  /// {@endtemplate}
  final bool enabled;

  /// {@macro ShadKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<ShadTimePickerField> createState() => _ShadTimePickerFieldState();
}

class _ShadTimePickerFieldState extends State<ShadTimePickerField> {
  ShadTimePickerTextEditingController? _controller;
  ShadTimePickerTextEditingController get controller =>
      widget.controller ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = ShadTimePickerTextEditingController();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveGap = widget.gap ?? 2;

    final defaultStyle = theme.textTheme.muted.copyWith(
      color: theme.colorScheme.foreground,
      fontSize: 16,
      height: 24 / 16,
    );

    final effectiveStyle = defaultStyle.merge(widget.style);

    final defaultPlaceholderStyle = theme.textTheme.muted.copyWith(
      fontSize: 16,
      height: 24 / 16,
    );

    final effectivePlaceholderStyle = defaultPlaceholderStyle
        .merge(theme.timePickerTheme.placeholderStyle)
        .merge(controller.placeholderStyle);

    final defaultLabelStyle = theme.textTheme.small.copyWith(fontSize: 12);
    final effectiveLabelStyle = defaultLabelStyle.merge(widget.labelStyle);
    final effectiveWidth = widget.width ?? 58;
    final effectivePadding =
        widget.padding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    final effectiveDecoration = ShadDecoration(
      border: ShadBorder.all(
        color: theme.colorScheme.border,
        radius: theme.radius,
      ),
    ).merge(widget.decoration);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null)
          DefaultTextStyle(
            style: effectiveLabelStyle,
            child: widget.label!,
          ),
        SizedBox(
          width: effectiveWidth,
          child: ShadInput(
            enabled: widget.enabled,
            focusNode: widget.focusNode,
            style: effectiveStyle,
            placeholderStyle: effectivePlaceholderStyle,
            controller: controller,
            decoration: effectiveDecoration,
            placeholder: widget.placeholder,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            maxLength: 2,
            showCursor: false,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            padding: effectivePadding,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (value) {
              widget.onChanged?.call(value);
            },
            keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
          ),
        ),
      ].separatedBy(SizedBox(height: effectiveGap)),
    );
  }
}

/// {@template ShadTimePickerTextEditingController}
/// Custom [TextEditingController] for [ShadTimePickerField] to handle time
/// input formatting and validation.
/// {@endtemplate}
class ShadTimePickerTextEditingController extends TextEditingController {
  /// Creates a [ShadTimePickerTextEditingController].
  ShadTimePickerTextEditingController({
    super.text,
    this.placeholderStyle,
    this.min = 0,
    this.max = 59,
  });

  /// Creates a [ShadTimePickerTextEditingController] from a [TextEditingValue].
  ShadTimePickerTextEditingController.fromValue(
    TextEditingValue? value, {
    this.placeholderStyle,
    this.min = 0,
    this.max = 59,
  }) : assert(
         value == null ||
             !value.composing.isValid ||
             value.isComposingRangeValid,
         '''
          New TextEditingValue $value has an invalid non-empty composing range
          ${value.composing}. It is recommended to use a valid composing range,
          even for readonly text fields.''',
       ),
       super.fromValue(value ?? TextEditingValue.empty);

  /// {@template ShadTimePickerTextEditingController.placeholderStyle}
  /// The style of the placeholder text.
  /// {@endtemplate}
  final TextStyle? placeholderStyle;

  /// {@template ShadTimePickerTextEditingController.min}
  /// Minimum allowed value for the input field.
  /// {@endtemplate}
  final int min;

  /// {@template ShadTimePickerTextEditingController.max}
  /// Maximum allowed value for the input field.
  /// {@endtemplate}
  final int max;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    assert(
      !value.composing.isValid || !withComposing || value.isComposingRangeValid,
    );

    final intValue = int.tryParse(value.text);
    if (intValue == null) return const TextSpan();

    return TextSpan(
      style: style,
      children: [
        if (value.text.length == 1 && intValue < 10) const TextSpan(text: '0'),
        TextSpan(text: text),
      ],
    );
  }

  /// Setting this will notify all the listeners of this [TextEditingController]
  /// that they need to update (it calls [notifyListeners]). For this reason,
  /// this value should only be set between frames, e.g. in response to user
  /// actions, not during the build, layout, or paint phases.
  ///
  /// This property can be set from a listener added to this
  /// [TextEditingController]; **however, one should not also set [selection]
  /// in a separate statement. To change both the [text] and the [selection]
  /// change the controller's [value].** Setting this here will clear
  /// the current selection and composing range, so avoid using it directly
  /// unless that is the desired behavior.
  @override
  set text(String newText) {
    final effectiveText = adjustText(newText);

    value = value.copyWith(
      text: effectiveText,
      selection: const TextSelection.collapsed(offset: -1),
      composing: TextRange.empty,
    );
  }

  @override
  set value(TextEditingValue newValue) {
    assert(
      !newValue.composing.isValid || newValue.isComposingRangeValid,
      'New TextEditingValue $newValue has an invalid non-empty composing range '
      '${newValue.composing}. It is recommended to use a valid composing range,'
      ' even for readonly text fields.',
    );
    final newText = adjustText(newValue.text);
    // super.value = newValue;
    super.value = TextEditingValue(
      text: adjustText(newValue.text),
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }

  String adjustText(String newText) {
    var effectiveText = newText;
    if (effectiveText.length == 3) {
      effectiveText = effectiveText.substring(2);
    }

    final intValue = int.tryParse(effectiveText);
    if (intValue == null) return '';
    if (intValue < min) return min.toString();
    if (intValue > max) return max.toString();
    return effectiveText;
  }

  ShadTimePickerTextEditingController copyWith({
    String? text,
    int? min,
    int? max,
    TextStyle? placeholderStyle,
  }) {
    return ShadTimePickerTextEditingController(
      text: text ?? this.text,
      min: min ?? this.min,
      max: max ?? this.max,
      placeholderStyle: placeholderStyle ?? this.placeholderStyle,
    );
  }
}
