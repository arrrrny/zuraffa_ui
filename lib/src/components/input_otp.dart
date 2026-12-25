import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/components/disabled.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/text_theme/text_styles_default.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/provider.dart';
import 'package:zuraffa_ui/src/utils/separated_iterable.dart';
import 'package:zuraffa_ui/src/utils/text_editing_controller.dart';

const kInvisibleCharCode = '\u200b';

/// A customizable one-time password (OTP) input widget with multiple fields.
///
/// The [ShadInputOTP] widget provides a series of input fields for entering an
/// OTP, managing focus and input across multiple single-character inputs. It
/// integrates with [ShadTheme] for consistent styling and supports custom
/// formatting and behavior.
class ShadInputOTP extends StatefulWidget {
  /// Creates an OTP input widget with the specified number of fields and
  /// children.
  const ShadInputOTP({
    super.key,
    required this.maxLength,
    required this.children,
    this.enabled = true,
    this.gap,
    this.jumpToNextWhenFilled = true,
    this.onChanged,
    this.inputFormatters,
    this.keyboardType,
    this.initialValue,
  });

  /// {@template ShadInputOTP.maxLength}
  /// The maximum length of the OTP
  /// {@endtemplate}
  final int maxLength;

  /// {@template ShadInputOTP.enabled}
  /// Whether the input is enabled, defaults to true
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadInputOTP.gap}
  /// The gap between each slot, defaults to 8
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadInputOTP.children}
  /// The children of the input otp
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template ShadInputOTP.jumpToNextWhenFilled}
  /// Whether to jump to the next slot when the current slot is filled,
  /// defaults to true
  /// {@endtemplate}
  final bool jumpToNextWhenFilled;

  /// {@template ShadInputOTP.onChanged}
  /// Called when the value of the OTP changes
  /// {@endtemplate}
  final ValueChanged<String>? onChanged;

  /// {@template ShadInputOTP.inputFormatters}
  /// The input formatters for the input of each slot, unless overridden in the
  /// slot
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template ShadInputOTP.keyboardType}
  /// The keyboard type for the input of each slot, unless overridden in the
  /// slot
  /// {@endtemplate}
  final TextInputType? keyboardType;

  /// {@template ShadInputOTP.initialValue}
  /// The initial value of the OTP, to skip one slot pass an empty space
  /// {@endtemplate}
  final String? initialValue;

  @override
  State<ShadInputOTP> createState() => ShadInputOTPState();
}

/// One mounted OTP slot's wiring.
///
/// The list of registrations is the slot index space: an entry's position is
/// the OTP digit it renders. A slot
/// mounts before its predecessor is disposed, so positions are read live
/// (never captured) and a disposed entry is removed, which compacts the new
/// slots back onto the value space.
class _RegisteredOtp {
  _RegisteredOtp({required this.focusNode, required this.controller});

  FocusNode focusNode;
  TextEditingController controller;
  VoidCallback? listener;
}

class ShadInputOTPState extends State<ShadInputOTP> {
  final _registeredOTPs = <_RegisteredOtp>[];

  /// Number of live slot registrations (read-only).
  int get registeredSlotCount => _registeredOTPs.length;

  late Listenable listenable;

  late final values = List<String>.filled(widget.maxLength, '');

  late final ValueNotifier<String> result;

  int groups = 0;

  @override
  void initState() {
    super.initState();
    result = ValueNotifier(
      (widget.initialValue ?? '').padRight(widget.maxLength),
    );
    result.addListener(() {
      widget.onChanged?.call(result.value);
    });
  }

  @override
  void dispose() {
    result.dispose();
    super.dispose();
  }

  // Registers a mounted slot. Its index is its live position in
  // [_registeredOTPs], never a captured number: a remount registers before the
  // predecessor disposes, and the removal of the old entries shifts the new
  // ones back onto the value space.
  _RegisteredOtp _registerSlot({
    required FocusNode focusNode,
    required TextEditingController controller,
  }) {
    final slot = _RegisteredOtp(
      focusNode: focusNode,
      controller: controller,
    );
    _registeredOTPs.add(slot);
    _listenToSlot(slot);

    // The slot's final position is only known after the frame settles (its
    // predecessor disposes at the end of this frame), so the initial value is
    // restored then, not at registration time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index = _registeredOTPs.indexOf(slot);
      if (index < 0 || index >= values.length || index >= result.value.length) {
        return;
      }
      if (slot.controller.text == kInvisibleCharCode &&
          result.value[index] != ' ') {
        slot.controller.text = result.value[index];
      }
    });
    return slot;
  }

  // Detaches an unmounting slot: removes its listener and its entry, so the
  // entries mounted after it shift down onto the values it occupied.
  void _unregisterSlot(_RegisteredOtp slot) {
    final listener = slot.listener;
    if (listener != null) slot.controller.removeListener(listener);
    slot.listener = null;
    _registeredOTPs.remove(slot);
  }

  @override
  void didUpdateWidget(covariant ShadInputOTP oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      final value = (widget.initialValue ?? '').padRight(widget.maxLength);
      for (var index = 0; index < _registeredOTPs.length; index++) {
        if (index >= value.length) break;
        final slot = _registeredOTPs[index];
        // Set the initial value of the slot
        if (slot.controller.text == kInvisibleCharCode && value[index] != ' ') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            slot.controller.text = value[index];
          });
        }
      }
    }
  }

  // Call this method to register a group, returns the index of the group
  int registerGroup() {
    groups++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
    });
    return groups - 1;
  }

  void _listenToSlot(_RegisteredOtp slot) {
    void listener() {
      final index = _registeredOTPs.indexOf(slot);
      if (index < 0) return;
      final text =
          (slot.controller.text.split('').lastOrNull ?? kInvisibleCharCode)
              .replaceAll(kInvisibleCharCode, ' ');
      if (index < values.length) values[index] = text;

      final wholeValue = values.reduce((value, element) {
        final parsedElement = element.isEmpty ? ' ' : element;
        return value + parsedElement;
      });
      result.value = wholeValue;
    }

    slot.listener = listener;
    slot.controller.addListener(listener);
  }

  void jumpToSlot(int index, {bool clear = false}) {
    if (!widget.jumpToNextWhenFilled) return;
    if (index >= 0 && index < _registeredOTPs.length) {
      final nextSlot = _registeredOTPs[index];
      nextSlot.focusNode.requestFocus();
      if (clear) nextSlot.controller.text = kInvisibleCharCode;
    }
  }

  void jumpToNextSlot() {
    final focusedSlotIndex = _registeredOTPs.indexWhere(
      (slot) => slot.focusNode.hasFocus,
    );
    if (focusedSlotIndex == -1 ||
        focusedSlotIndex == _registeredOTPs.length - 1) {
      return;
    }
    jumpToSlot(focusedSlotIndex + 1);
  }

  void jumpToPreviousSlot({bool clear = false}) {
    final focusedSlotIndex = _registeredOTPs.indexWhere(
      (slot) => slot.focusNode.hasFocus,
    );
    if (focusedSlotIndex <= 0) return;
    jumpToSlot(focusedSlotIndex - 1, clear: clear);
  }

  void setValues(String values) {
    final length = values.length < _registeredOTPs.length
        ? values.length
        : _registeredOTPs.length;
    for (var i = 0; i < length; i++) {
      _registeredOTPs[i].controller.text = values[i];
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveGap = widget.gap ?? 8;
    return ShadProvider(
      data: this,
      child: ShadDisabled(
        disabled: !widget.enabled,
        child: Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          children: widget.children.separatedBy(SizedBox(width: effectiveGap)),
        ),
      ),
      notifyUpdate: (_) => true,
    );
  }
}

class ShadInputOTPGroup extends StatefulWidget {
  const ShadInputOTPGroup({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  State<ShadInputOTPGroup> createState() => _ShadInputOTPGroupState();
}

class _ShadInputOTPGroupState extends State<ShadInputOTPGroup> {
  late final otpProvider = context.read<ShadInputOTPState>();

  @override
  void initState() {
    super.initState();
    otpProvider.registerGroup();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisSize: MainAxisSize.min,
      children: widget.children,
    );
  }
}

class ShadInputOTPSlot extends StatefulWidget {
  const ShadInputOTPSlot({
    super.key,
    this.focusNode,
    this.controller,
    this.inputFormatters,
    this.keyboardType,
    this.style,
    this.width,
    this.height,
    this.padding,
    this.decoration,
    this.firstRadius,
    this.lastRadius,
    this.singleRadius,
    this.middleRadius,
    this.initialValue,
    this.textInputAction,
    this.keyboardToolbarBuilder,
  });

  /// {@template ShadInputOTPSlot.focusNode}
  /// The focus node for the input of the slot
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template ShadInputOTPSlot.controller}
  /// The controller for the input of the slot
  /// {@endtemplate}
  final ShadTextEditingController? controller;

  /// {@template ShadInputOTPSlot.inputFormatters}
  /// The input formatters for the input of the slot
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template ShadInputOTPSlot.keyboardType}
  /// The keyboard type for the input of the slot
  /// {@endtemplate}
  final TextInputType? keyboardType;

  /// {@template ShadInputOTPSlot.style}
  /// The style for the input of the slot, defaults to
  /// ```dart
  /// textTheme.muted.copyWith(
  ///    color: theme.colorScheme.foreground,
  ///    fontFamily: kDefaultFontFamilyMono,
  ///  )
  /// ```
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template ShadInputOTPSlot.width}
  /// The width of the slot, defaults to 40
  /// {@endtemplate}
  final double? width;

  /// {@template ShadInputOTPSlot.height}
  /// The height of the slot, defaults to 40
  /// {@endtemplate}
  final double? height;

  /// {@template ShadInputOTPSlot.padding}
  /// The padding of the slot, defaults to `null`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadInputOTPSlot.decoration}
  /// The decoration of the slot
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadInputOTPSlot.firstRadius}
  /// The radius applied to the first slot of each group
  /// {@endtemplate}
  final BorderRadius? firstRadius;

  /// {@template ShadInputOTPSlot.lastRadius}
  /// The radius applied to the last slot of each group
  /// {@endtemplate}
  final BorderRadius? lastRadius;

  /// {@template ShadInputOTPSlot.singleRadius}
  /// The radius applied to the single slot of each group.
  /// Used only if the group has only one slot
  /// {@endtemplate}
  final BorderRadius? singleRadius;

  /// {@template ShadInputOTPSlot.middleRadius}
  /// The radius applied to the middle slots of each group.
  /// If there are 4 slots in a group, the middle slots are the 2nd and 3rd
  /// {@endtemplate}
  final BorderRadius? middleRadius;

  /// {@template ShadInputOTPSlot.initialValue}
  /// The initial value of the slot.
  /// {@endtemplate}
  final String? initialValue;

  /// {@template ShadInputOTPSlot.textInputAction}
  /// The text input action for the slot, defaults to null
  /// {@endtemplate}
  final TextInputAction? textInputAction;

  /// {@macro ShadKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<ShadInputOTPSlot> createState() => _ShadInputOTPSlotState();
}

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
