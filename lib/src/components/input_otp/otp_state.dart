part of '../input_otp.dart';

/// One mounted OTP slot's wiring.
///
/// The list of registrations is the slot index space: an entry's position in
/// [ShadInputOTPState._registeredOTPs] is the OTP digit it renders. A slot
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
