part of '../input_otp.dart';

class _ShadInputOTPSlotState extends State<ShadInputOTPSlot> {
  late final otpProvider = context.read<ShadInputOTPState>();

  FocusNode? _focusNode;
  FocusNode get focusNode => widget.focusNode ?? _focusNode!;
  ShadTextEditingController? _controller;
  ShadTextEditingController get controller => widget.controller ?? _controller!;
  late final _RegisteredOtp _registration;

  /// This slot's current position in the OTP value space.
  ///
  /// Read live: a remount registers before its predecessor disposes, so the
  /// position shifts once the old entries are removed.
  int get index => otpProvider._registeredOTPs.indexOf(_registration);

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _focusNode = FocusNode(
        onKeyEvent: (node, event) {
          // Handle the arrow keys
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            otpProvider.jumpToPreviousSlot();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            otpProvider.jumpToNextSlot();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    }
    if (widget.controller == null) {
      _controller = ShadTextEditingController();
    }

    controller.text = widget.initialValue ?? kInvisibleCharCode;
    _registration = otpProvider._registerSlot(
      focusNode: focusNode,
      controller: controller,
    );
  }

  @override
  void dispose() {
    otpProvider._unregisterSlot(_registration);
    _focusNode?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    // Watching the OTP provider for changes
    final otpProvider = context.watch<ShadInputOTPState>();

    final defaultStyle =
        widget.style ??
        theme.inputOTPTheme.style ??
        theme.textTheme.muted.copyWith(
          color: theme.colorScheme.foreground,
          fontFamily: kDefaultFontFamilyMono,
        );

    final firstRadius =
        widget.firstRadius ??
        theme.inputOTPTheme.firstRadius ??
        BorderRadius.only(
          topLeft: theme.radius.topLeft,
          bottomLeft: theme.radius.bottomLeft,
        );

    final lastRadius =
        widget.lastRadius ??
        theme.inputOTPTheme.lastRadius ??
        BorderRadius.only(
          topRight: theme.radius.topRight,
          bottomRight: theme.radius.bottomRight,
        );

    final singleRadius =
        widget.singleRadius ?? theme.inputOTPTheme.singleRadius ?? theme.radius;

    final middleRadius =
        widget.middleRadius ??
        theme.inputOTPTheme.middleRadius ??
        BorderRadius.zero;

    final slotIndex = index < 0 ? 0 : index;
    final lastIndexForGroup = otpProvider.widget.maxLength / otpProvider.groups;
    final isLastInGroup = (slotIndex + 1) % lastIndexForGroup == 0;

    final isFirstInGroup = slotIndex % lastIndexForGroup == 0;

    final BorderRadius effectiveRadius;

    if (isFirstInGroup && isLastInGroup) {
      // Radius on all the sides
      effectiveRadius = singleRadius;
    } else {
      if (isFirstInGroup) {
        // only first side radius
        effectiveRadius = firstRadius;
      } else if (isLastInGroup) {
        // only last side radius
        effectiveRadius = lastRadius;
      } else {
        // middle radius
        effectiveRadius = middleRadius;
      }
    }
    final effectiveInputFormatters =
        widget.inputFormatters ?? otpProvider.widget.inputFormatters ?? [];

    final effectiveKeyboardType =
        widget.keyboardType ?? otpProvider.widget.keyboardType;

    final effectivePadding = widget.padding ?? theme.inputOTPTheme.padding;

    final effectiveWidth = widget.width ?? theme.inputOTPTheme.width ?? 40.0;
    final effectiveHeight = widget.height ?? theme.inputOTPTheme.height ?? 40.0;

    final defaultDecoration = ShadDecoration(
      disableSecondaryBorder: true,
      focusedBorder: ShadBorder.all(
        color: theme.colorScheme.ring,
        width: 2,
      ),
      border: ShadBorder(
        top: ShadBorderSide(color: theme.colorScheme.border, width: 1),
        bottom: ShadBorderSide(color: theme.colorScheme.border, width: 1),
        right: ShadBorderSide(color: theme.colorScheme.border, width: 1),
        padding: const EdgeInsets.all(1),
      ),
    );
    final effectiveDecoration = defaultDecoration
        .merge(theme.inputOTPTheme.decoration)
        .merge(widget.decoration)
        .merge(
          ShadDecoration(
            border: ShadBorder(
              radius: effectiveRadius,
              left: isFirstInGroup
                  ? ShadBorderSide(color: theme.colorScheme.border, width: 1)
                  : ShadBorderSide.none,
            ),
            focusedBorder: ShadBorder(radius: effectiveRadius),
          ),
        );

    return SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: Align(
        child: ShadInput(
          focusNode: focusNode,
          controller: controller,
          decoration: effectiveDecoration,
          textAlign: TextAlign.center,
          textInputAction: widget.textInputAction,
          onChanged: (v) {
            // sanitize the text and format it
            var sanitizedV = v.replaceAll(kInvisibleCharCode, '');
            final result = TextEditingValue(text: sanitizedV);
            final formattedValue = effectiveInputFormatters
                .fold<TextEditingValue>(
                  result,
                  (TextEditingValue newValue, TextInputFormatter formatter) =>
                      formatter.formatEditUpdate(result, newValue),
                );

            final hasBeenFormatted = formattedValue.text != sanitizedV;
            sanitizedV = formattedValue.text;

            // if the value is more than 1 and the slot is not the first
            // get the last character from the value
            if (index != 0 && sanitizedV.length > 1) {
              sanitizedV = sanitizedV[sanitizedV.length - 1];
            }
            // if the max length is entered, set the values
            // to all the slots
            // this condition happens only for the first slot
            if (sanitizedV.length > 1) {
              otpProvider
                ..setValues(sanitizedV)
                ..jumpToSlot(sanitizedV.length - 1);
            } else {
              if (sanitizedV.isEmpty) {
                final previousText = controller.previousValue?.text ?? '';
                controller.text = kInvisibleCharCode;
                // Jump to the previous slot only if the formatter was not
                // applied
                if (!hasBeenFormatted) {
                  otpProvider.jumpToPreviousSlot(
                    clear: previousText == kInvisibleCharCode,
                  );
                }
              } else {
                final newText = sanitizedV[sanitizedV.length - 1];
                controller.value = controller.value.copyWith(
                  text: newText,
                  selection: TextSelection.collapsed(offset: newText.length),
                  composing: TextRange.empty,
                );
                otpProvider.jumpToNextSlot();
              }
            }
          },
          maxLength: otpProvider.widget.maxLength + 1,
          maxLengthEnforcement:
              MaxLengthEnforcement.truncateAfterCompositionEnds,
          padding: effectivePadding,
          style: defaultStyle,
          keyboardType: effectiveKeyboardType,
          keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
        ),
      ),
    );
  }
}
