// ZUI-014: live incremental SDUI / AI UI morphing.
//
// A screen lives in the reactive store as one `UiScreenDocument`; patches
// arriving over a `ZfaLink` are validated (protocol version, revision gaps,
// duplicates, contract-id uniqueness) and applied through the store, and the
// widget tree reconciles only the changed branches because every node is keyed
// by its stable contract id.
//
// This file is the public entry: it re-exports the decomposition under
// `lib/src/widgets/live_ui/` so callers and the primary barrel keep working
// with zero import changes.
export 'live_ui/live_ui_screen_renderer.dart';
