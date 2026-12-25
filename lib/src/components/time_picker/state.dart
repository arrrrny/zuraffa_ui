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
