part of '../time_picker.dart';

class _ShadTimePickerState extends State<ShadTimePicker> {
  ShadTimePickerController? _controller;
  ShadTimePickerController get controller => widget.controller ?? _controller!;
  late final hourController = ShadTimePickerTextEditingController(
    max: widget.maxHour,
    min: widget.minHour,
    text: widget.initialValue?.hour == null && widget.controller?.hour == null
        ? null
        : (widget.initialValue?.hour ?? widget.controller?.hour)
              .toString()
              .padLeft(2, '0'),
    placeholderStyle: widget.placeholderStyle,
  );
  late final minuteController = ShadTimePickerTextEditingController(
    max: widget.maxMinute,
    min: widget.minMinute,
    text:
        widget.initialValue?.minute == null && widget.controller?.minute == null
        ? null
        : (widget.initialValue?.minute ?? widget.controller?.minute)
              .toString()
              .padLeft(2, '0'),
    placeholderStyle: widget.placeholderStyle,
  );
  late final secondController = ShadTimePickerTextEditingController(
    max: widget.maxSecond,
    min: widget.minSecond,
    text:
        widget.initialValue?.second == null && widget.controller?.second == null
        ? null
        : (widget.initialValue?.second ?? widget.controller?.second)
              .toString()
              .padLeft(2, '0'),
    placeholderStyle: widget.placeholderStyle,
  );

  final focusNodes = [FocusNode(), FocusNode(), FocusNode()];
  final periodFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = ShadTimePickerController(
        hour: widget.initialValue?.hour,
        minute: widget.initialValue?.minute,
        second: widget.initialValue?.second,
        period: widget.initialDayPeriod,
      );
    }
    controller.addListener(onChanged);
  }

  @override
  void dispose() {
    _controller?.dispose();
    controller.removeListener(onChanged);
    for (final node in focusNodes) {
      node.dispose();
    }
    focusNodes.clear();
    periodFocusNode.dispose();
    super.dispose();
  }

  void onChanged() {
    if (controller.hour == null ||
        controller.minute == null ||
        controller.second == null) {
      return;
    }
    if (widget.variant == ShadTimePickerVariant.period &&
        controller.period == null) {
      return;
    }
    widget.onChanged?.call(
      ShadTimeOfDay(
        hour: controller.hour!,
        minute: controller.minute!,
        second: controller.second!,
        period: controller.period,
      ),
    );
  }

  void focusNextField(int currentIndex) {
    final nextIndex = currentIndex + 1;
    if (nextIndex < 3) {
      final shouldShow = [
        widget.showHours ?? true,
        widget.showMinutes ?? true,
        widget.showSeconds ?? true,
      ];

      for (var i = nextIndex; i < 3; i++) {
        if (shouldShow[i]) {
          focusNodes[i].requestFocus();
          return;
        }
      }
    }

    // Handle period focus for period variant
    if (widget.variant == ShadTimePickerVariant.period) {
      periodFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l = ShadLocalizations.of(context);
    final effectiveAxis =
        widget.axis ?? theme.timePickerTheme.axis ?? Axis.horizontal;
    final effectiveSpacing =
        widget.spacing ?? theme.timePickerTheme.spacing ?? 8;
    final effectiveRunSpacing =
        widget.runSpacing ?? theme.timePickerTheme.runSpacing ?? 4;
    final effectiveJumpToNextField =
        widget.jumpToNextFieldWhenFilled ??
        theme.timePickerTheme.jumpToNextFieldWhenFilled ??
        true;
    final effectiveHourLabel =
        widget.hourLabel ??
        theme.timePickerTheme.hourLabel ??
        Text(l.timePicker.hours);
    final effectiveMinuteLabel =
        widget.minuteLabel ??
        theme.timePickerTheme.minuteLabel ??
        Text(l.timePicker.minutes);
    final effectiveSecondLabel =
        widget.secondLabel ??
        theme.timePickerTheme.secondLabel ??
        Text(l.timePicker.seconds);
    final effectivePeriodLabel =
        widget.periodLabel ??
        theme.timePickerTheme.periodLabel ??
        Text(l.timePicker.period);

    const defaultPlaceholder = Text('00');
    final effectiveHourPlaceholder =
        widget.hourPlaceholder ??
        theme.timePickerTheme.hourPlaceholder ??
        defaultPlaceholder;
    final effectiveMinutePlaceholder =
        widget.minutePlaceholder ??
        theme.timePickerTheme.minutePlaceholder ??
        defaultPlaceholder;
    final effectiveSecondPlaceholder =
        widget.secondPlaceholder ??
        theme.timePickerTheme.secondPlaceholder ??
        defaultPlaceholder;
    final effectivePeriodPlaceholder =
        widget.periodPlaceholder ??
        theme.timePickerTheme.periodPlaceholder ??
        Text(l.timePicker.periodPlaceholder, style: theme.textTheme.muted);

    final effectiveAlignment =
        widget.alignment ??
        theme.timePickerTheme.alignment ??
        WrapAlignment.center;
    final effectiveRunAlignment =
        widget.runAlignment ??
        theme.timePickerTheme.runAlignment ??
        WrapAlignment.center;
    final effectiveCrossAxisAlignment =
        widget.crossAxisAlignment ??
        theme.timePickerTheme.crossAxisAlignment ??
        WrapCrossAlignment.center;

    final effectivePeriodHeight =
        widget.periodHeight ?? theme.timePickerTheme.periodHeight ?? 42;
    final effectivePeriodMinWidth =
        widget.periodMinWidth ?? theme.timePickerTheme.periodMinWidth ?? 65;
    final effectiveGap = widget.gap ?? theme.timePickerTheme.gap ?? 4;
    final effectiveFieldWidth =
        widget.fieldWidth ?? theme.timePickerTheme.fieldWidth ?? 48;
    final effectiveFieldPadding =
        widget.fieldPadding ??
        theme.timePickerTheme.fieldPadding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    final effectiveStyle = theme.textTheme.muted
        .copyWith(
          color: theme.colorScheme.foreground,
          fontSize: 16,
          height: 24 / 16,
        )
        .merge(theme.timePickerTheme.style)
        .merge(widget.style);

    final effectiveLabelStyle = theme.textTheme.small
        .copyWith(fontSize: 12)
        .merge(theme.timePickerTheme.labelStyle)
        .merge(widget.labelStyle)
        .fallback(color: theme.colorScheme.foreground);

    final effectiveFieldDecoration =
        ShadDecoration(
              border: ShadBorder.all(
                color: theme.colorScheme.border,
                radius: theme.radius,
              ),
            )
            .merge(theme.timePickerTheme.fieldDecoration)
            .merge(widget.fieldDecoration);

    final effectivePeriodDecoration =
        (theme.timePickerTheme.periodDecoration ?? const ShadDecoration())
            .merge(widget.periodDecoration);

    return Wrap(
      direction: effectiveAxis,
      spacing: effectiveSpacing,
      runSpacing: effectiveRunSpacing,
      alignment: effectiveAlignment,
      runAlignment: effectiveRunAlignment,
      crossAxisAlignment: effectiveCrossAxisAlignment,
      textDirection: TextDirection.ltr,
      children: [
        if (widget.leading != null) widget.leading!,
        if (widget.showHours ?? true)
          ShadTimePickerField(
            focusNode: focusNodes[0],
            label: effectiveHourLabel,
            controller: hourController,
            gap: effectiveGap,
            placeholder: effectiveHourPlaceholder,
            style: effectiveStyle,
            labelStyle: effectiveLabelStyle,
            width: effectiveFieldWidth,
            padding: effectiveFieldPadding,
            decoration: effectiveFieldDecoration,
            enabled: widget.enabled,
            keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
            onChanged: (v) {
              if (v.isNotEmpty) {
                controller.setHour(int.tryParse(v));
                if (v.length == 2 && effectiveJumpToNextField) {
                  focusNextField(0);
                }
              }
            },
          ),
        if (widget.showMinutes ?? true)
          ShadTimePickerField(
            focusNode: focusNodes[1],
            label: effectiveMinuteLabel,
            controller: minuteController,
            placeholder: effectiveMinutePlaceholder,
            gap: effectiveGap,
            style: effectiveStyle,
            labelStyle: effectiveLabelStyle,
            width: effectiveFieldWidth,
            padding: effectiveFieldPadding,
            decoration: effectiveFieldDecoration,
            enabled: widget.enabled,
            keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
            onChanged: (v) {
              if (v.isNotEmpty) {
                controller.setMinute(int.tryParse(v));
                if (v.length == 2 && effectiveJumpToNextField) {
                  focusNextField(1);
                }
              }
            },
          ),
        if (widget.showSeconds ?? true)
          ShadTimePickerField(
            focusNode: focusNodes[2],
            label: effectiveSecondLabel,
            controller: secondController,
            gap: effectiveGap,
            placeholder: effectiveSecondPlaceholder,
            style: effectiveStyle,
            labelStyle: effectiveLabelStyle,
            width: effectiveFieldWidth,
            padding: effectiveFieldPadding,
            decoration: effectiveFieldDecoration,
            enabled: widget.enabled,
            keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
            onChanged: (v) {
              if (v.isNotEmpty) {
                controller.setSecond(int.tryParse(v));
                if (v.length == 2 &&
                    effectiveJumpToNextField &&
                    widget.variant == ShadTimePickerVariant.period) {
                  focusNextField(2);
                }
              }
            },
          ),
        if (widget.variant == ShadTimePickerVariant.period)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultTextStyle(
                style: effectiveLabelStyle,
                child: effectivePeriodLabel,
              ),
              SizedBox(height: effectiveGap),
              SizedBox(
                height: effectivePeriodHeight,
                child: ShadSelect(
                  focusNode: periodFocusNode,
                  minWidth: effectivePeriodMinWidth,
                  placeholder: effectivePeriodPlaceholder,
                  initialValue: controller.period,
                  decoration: effectivePeriodDecoration,
                  enabled: widget.enabled,
                  options: ShadDayPeriod.values
                      .map(
                        (v) => ShadOption(
                          value: v,
                          child: Text(v.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  selectedOptionBuilder: (context, value) {
                    return Text(value.name.toUpperCase());
                  },
                  onChanged: (value) {
                    controller.setDayPeriod(value);
                  },
                ),
              ),
            ],
          ),
        if (widget.trailing != null) widget.trailing!,
      ],
    );
  }
}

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
