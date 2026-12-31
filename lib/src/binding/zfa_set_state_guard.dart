import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/widgets.dart';

/// Runs [rebuild] as a state rebuild for [state], deferring it out of the
/// frame when a build/layout/paint pass is in progress.
///
/// A synchronous `setState` during a frame phase throws
/// `setState() or markNeedsBuild() called during build` when the rebuild target
/// is outside the current build root. Reactive callbacks (binding observers
/// and effects) can fire while a frame is being built — a patch or store write
/// landing mid-frame — so the rebuild is deferred to a post-frame callback
/// instead of throwing. Outside a frame phase it runs [rebuild] immediately.
///
/// [rebuild] is a closure the [State] supplies (it is the only holder that may
/// call the protected `setState`); the guard runs it only while [state] is
/// mounted, both now and inside the deferred callback.
void zfaSafeSetState(State state, VoidCallback rebuild) {
  if (!state.mounted) return;
  if (WidgetsBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.mounted) rebuild();
    });
  } else {
    rebuild();
  }
}
