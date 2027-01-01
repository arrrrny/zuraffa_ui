// NoopZfaController.dispose() must release the internal ZfaSignal it owns.
//
// ZfaSignal.dispose() is idempotent and makes reading `value` afterwards throw
// a StateError; NoopZfaController.dispose() must propagate that and stay safe
// when called twice.

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

void main() {
  test('dispose() releases the internal signal and is idempotent', () {
    final controller = NoopZfaController();

    // Before disposal the signal is live and readable.
    expect(controller.state.value, isA<Object>());

    controller.dispose();

    // The internal signal is released: reading it throws StateError.
    expect(() => controller.state.value, throwsStateError);

    // Idempotent: a second dispose() does not throw.
    expect(controller.dispose, returnsNormally);
  });
}
