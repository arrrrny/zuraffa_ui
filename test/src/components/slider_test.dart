import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/slider.dart';

/// A slider controller that records whether it was disposed, so ownership
/// transitions can be asserted instead of inferred from rendered output.
/// Issue #517: the slider state must dispose an externally-owned controller
/// never, and must not keep rendering a stale controller after a swap.
class _TrackingSliderController extends ShadSliderController {
  _TrackingSliderController({required super.initialValue});

  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

Widget _sliderHost(
  ShadSliderController? controller, {
  double initialValue = 0.5,
  ValueChanged<double>? onChanged,
}) {
  // ShadSlider requires exactly one of controller/initialValue (XOR), so an
  // external controller is passed without initialValue and an internal one
  // without a controller.
  return ShadApp(
    home: Scaffold(
      body: ShadSlider(
        controller: controller,
        initialValue: controller == null ? initialValue : null,
        min: 0,
        max: 100,
        onChanged: onChanged,
      ),
    ),
  );
}

void main() {
  // Helper method to create a test widget wrapped in ShadApp and Scaffold
  Widget createTestWidget(Widget child) {
    return ShadApp(home: Scaffold(body: child));
  }

  group('ShadSlider', () {
    testWidgets('ShadSlider matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const ShadSlider(initialValue: 33, max: 100)),
      );

      expect(
        find.byType(ShadSlider),
        matchesGoldenFile('goldens/slider.png'),
      );
    });
  });

  group('ShadSlider controller ownership (#517)', () {
    testWidgets('external controller is not disposed after switching to null '
        'and unmounting (issue #517)', (tester) async {
      final external = _TrackingSliderController(initialValue: 0.5);

      await tester.pumpWidget(_sliderHost(external));
      await tester.pumpWidget(_sliderHost(null));
      await tester.pumpWidget(const SizedBox());

      expect(
        external.disposed,
        isFalse,
        reason:
            'the caller-owned external controller must outlive the slider '
            'when rebuilt with controller: null (issue #517)',
      );
      external.dispose();
    });

    testWidgets('switching between external controllers rebinds the slider '
        '(issue #517)', (tester) async {
      final first = _TrackingSliderController(initialValue: 0.2);
      final second = _TrackingSliderController(initialValue: 0.8);
      final changed = <double>[];

      await tester.pumpWidget(_sliderHost(first, onChanged: changed.add));
      await tester.pumpWidget(_sliderHost(second, onChanged: changed.add));
      await tester.pump();

      final rect = tester.getRect(find.byType(ShadSlider));
      await tester.tapAt(rect.center);
      await tester.pump();

      expect(
        first.value,
        0.2,
        reason:
            'writes must not hit the previous external controller '
            '(issue #517)',
      );
      expect(
        second.value,
        closeTo(50, 2),
        reason:
            'writes must hit the newly attached external controller '
            '(issue #517)',
      );
      expect(changed, isNotEmpty);
      first.dispose();
      second.dispose();
    });

    testWidgets('external controller untouched when never swapped '
        '(issue #517 negative control)', (tester) async {
      final external = _TrackingSliderController(initialValue: 0.5);

      await tester.pumpWidget(_sliderHost(external));
      await tester.pumpWidget(const SizedBox());

      expect(external.disposed, isFalse);
      external.dispose();
    });
  });
}
