part of '../../components/sheet.dart';

/// Controller for an expandable [ShadSheet].
///
/// Exposes the current [size] ratio (0..1) and imperative methods [animateTo]
/// and [jumpTo] that mirror [DraggableScrollableController] semantics.
class ShadSheetController extends ChangeNotifier {
  double _size = 0.5;

  /// The current size ratio of the sheet (0.0..1.0).
  double get size => _size;

  // Drives the animation; supplied by the sheet state while mounted.
  Future<void> Function(double size, Duration duration, Curve curve)?
  _animateDelegate;

  /// Animates the sheet to [size] using the provided [duration] and [curve].
  ///
  /// If no sheet is mounted yet (e.g. called before the sheet is built),
  /// falls back to [jumpTo] — the size is set immediately without animation.
  Future<void> animateTo(
    double size, {
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeInOut,
  }) async {
    final clamped = size.clamp(0.0, 1.0);
    final delegate = _animateDelegate;
    if (delegate == null) {
      jumpTo(clamped);
      return;
    }
    await delegate(clamped, duration, curve);
  }

  /// Jumps the sheet to [size] immediately, without animation.
  /// [size] is clamped to the allowed `[0.0, 1.0]` range.
  void jumpTo(double size) {
    final clamped = size.clamp(0.0, 1.0);
    if (_size == clamped) return;
    _size = clamped;
    notifyListeners();
  }

  // Internal setter used by the state during drag updates. Callers should
  // have already clamped to effectiveMinSize/effectiveMaxSize; this guards
  // against accidental out-of-range writes as a last line of defence.
  void _setSize(double size) {
    final clamped = size.clamp(0.0, 1.0);
    if (_size == clamped) return;
    _size = clamped;
    notifyListeners();
  }
}
