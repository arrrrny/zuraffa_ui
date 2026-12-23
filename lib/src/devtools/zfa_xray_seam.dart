/// The decoupled X-Ray hook seam between zuraffa_ui and a generated
/// `zfa_xray.dart`.
///
/// The app-side X-Ray seam is generated into the app as `zfa_xray.dart` (the
/// file suffix `zuraffa_codegen`'s `XrayVmBridge` looks for) and answers the
/// `zfaXrayTreeJson` / `zfaXrayDiffJson` probes, which the VM service exposes
/// as `ext.zuraffa.tree` / `ext.zuraffa.diff`.
///
/// zuraffa_ui must never import that generated file (and zuraffa_flutter must
/// never import zuraffa_ui): the dependency points the other way. The
/// generated file implements [ZfaXrayHook] and attaches it with
/// [ZfaXraySeam.attach]; a mounted `UiScreenRenderer` or
/// `ZfaContractInspectorOverlay` installs its [ZfaXrayProbe] into that seam and
/// removes it on dispose, so the generated probes read the live tree without
/// either package knowing the other.
library;

import 'dart:convert';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';

/// The UI surface a probe captures.
///
/// When several surfaces are mounted the higher [priority] wins: the
/// inspector overlay is the explicit X-Ray surface, the renderer is the
/// always-present fallback.
enum ZfaXraySurface {
  /// The root screen renderer.
  renderer(10),

  /// The contract inspector overlay.
  overlay(20);

  const ZfaXraySurface(this.priority);

  /// The surface's precedence in [ZfaXraySeam].
  final int priority;
}

/// The hook seam a generated `zfa_xray.dart` exposes.
///
/// The generated file implements it and forwards the installed providers to
/// its `zfaXrayTreeJson` / `zfaXrayDiffJson` probes (the `ext.zuraffa.tree` /
/// `ext.zuraffa.diff` service extensions). A `null` provider means no
/// mounted surface is capturing.
abstract interface class ZfaXrayHook {
  /// Installs (or clears, with `null`) the tree provider.
  void setTreeProvider(String? Function()? provider);

  /// Installs (or clears, with `null`) the diff provider.
  void setDiffProvider(String? Function()? provider);
}

/// The optional action surface of a [ZfaXrayHook].
///
/// It is a separate interface on purpose: implementers of [ZfaXrayHook] live
/// outside this package (the generated `zfa_xray.dart`), so a required member
/// on [ZfaXrayHook] would be source-breaking for every app whose generated
/// file predates it. The seam feature-detects this interface instead, and a
/// hook that does not implement it keeps compiling with the tree/diff probes.
abstract interface class ZfaXrayActionHook implements ZfaXrayHook {
  /// Installs (or clears, with `null`) the programmatic action handler.
  ///
  /// The hook forwards `act` / `query` requests to it; a `null` handler means
  /// no mounted surface can act on the live tree.
  void setActionHandler(ZfaXrayActionHandler? handler);
}

/// One mounted surface's capture: the tree and the diff between the two most
/// recent captures.
///
/// A probe is debug/profile-only: in [ZfaXrayBuildMode.release] it is not
/// enabled, answers `null`, and [ZfaXraySeam.install] refuses it. [retire] is
/// called when it leaves the seam, so an already-handed-out provider closure
/// answers `null` instead of reaching a disposed widget state.
final class ZfaXrayProbe {
  /// Creates a probe over [capture].
  ///
  /// [isVisible] is the live visibility evaluator this probe contributes to
  /// [ZfaXraySeam.visibilityEvaluator], when its surface has a render context
  /// that can evaluate `visibleWhen` exactly as the frame did.
  ZfaXrayProbe({
    required this.surface,
    required ZfaXrayTreeSnapshot Function() capture,
    ZfaXrayActionHandler? actions,
    bool Function(UiNode node)? isVisible,
    ZfaXrayBuildMode? mode,
  }) : _capture = capture,
       _actions = actions,
       _isVisible = isVisible,
       _mode = mode ?? ZfaXrayBuildMode.current;

  /// The surface this probe captures.
  final ZfaXraySurface surface;

  final ZfaXrayBuildMode _mode;
  final ZfaXrayTreeSnapshot Function() _capture;
  final ZfaXrayActionHandler? _actions;
  final bool Function(UiNode node)? _isVisible;

  /// The live visibility evaluator this probe contributes, or `null`.
  ///
  /// A retired probe contributes nothing: its evaluator may reach disposed
  /// widget state.
  bool Function(UiNode node)? get isVisible => isEnabled ? _isVisible : null;

  /// The action handler this probe contributes, or `null`.
  ///
  /// A retired probe contributes nothing: its handler reaches live elements.
  ZfaXrayActionHandler? get actionHandler => isEnabled ? _actions : null;
  ZfaXrayTreeSnapshot? _previous;
  ZfaXrayTreeSnapshot? _current;
  bool _retired = false;

  /// Whether this probe captures in the current build mode.
  bool get isEnabled => _mode.isEnabled && !_retired;

  /// The probe's precedence in [ZfaXraySeam].
  int get priority => surface.priority;

  /// The current tree as JSON, capturing now.
  ///
  /// Each call shifts the capture ring, so the next [diffJson] compares this
  /// capture with the one before it.
  String? treeJson() {
    if (!isEnabled) return null;
    _shift(_capture());
    return jsonEncode(_current!.debugJson());
  }

  /// The diff between the two most recent captures as JSON, capturing now.
  String? diffJson() {
    if (!isEnabled) return null;
    _shift(_capture());
    return jsonEncode(
      ZfaXrayDiff.between(_previous ?? _current!, _current!).debugJson(),
    );
  }

  /// Drops the capture ring; the probe will never answer again.
  void retire() {
    _retired = true;
    _previous = null;
    _current = null;
  }

  void _shift(ZfaXrayTreeSnapshot next) {
    _previous = _current;
    _current = next;
  }
}

/// The process-wide registration point between mounted zuraffa_ui surfaces
/// and an attached [ZfaXrayHook].
///
/// Every mutation is debug-only in effect: a probe is refused unless it is
/// enabled, and in a release build no probe is ever created (the caller's
/// `!kReleaseMode` branch is const-folded away).
final class ZfaXraySeam {
  static final List<ZfaXrayProbe> _probes = <ZfaXrayProbe>[];
  static ZfaXrayHook? _hook;

  /// The probes installed by mounted surfaces.
  static List<ZfaXrayProbe> get probes => List.unmodifiable(_probes);

  /// Whether a generated `zfa_xray.dart` hook is attached.
  static bool get isAttached => _hook != null;

  /// The live visibility evaluator of the highest-priority mounted probe that
  /// has one, or `null` when no mounted surface can evaluate `visibleWhen`.
  ///
  /// The tree winner is not always the surface that can evaluate visibility:
  /// the inspector overlay owns the explicit X-Ray surface but has no render
  /// context, while the renderer beneath it evaluates the expression exactly
  /// as the frame did. A capture without its own evaluator reads this one, so
  /// a conditional node is never reported hidden just because the overlay won
  /// the seam.
  static bool Function(UiNode node)? get visibilityEvaluator {
    ZfaXrayProbe? best;
    for (final probe in _probes) {
      if (probe.isVisible == null) continue;
      if (best == null || probe.priority >= best.priority) best = probe;
    }
    return best?.isVisible;
  }

  /// The probe currently feeding the hook, or `null`.
  static ZfaXrayProbe? get activeProbe {
    if (_probes.isEmpty) return null;
    var best = _probes.first;
    for (final probe in _probes.skip(1)) {
      if (probe.priority >= best.priority) best = probe;
    }
    return best;
  }

  /// Attaches [hook], pushing the current winning probe into it.
  static void attach(ZfaXrayHook hook) {
    final previous = _hook;
    if (previous != null && !identical(previous, hook)) {
      previous
        ..setTreeProvider(null)
        ..setDiffProvider(null);
      _setActionHandler(previous, null);
    }
    _hook = hook;
    _sync();
  }

  /// Detaches [hook] and clears the providers it held.
  static void detach(ZfaXrayHook hook) {
    if (!identical(_hook, hook)) return;
    hook
      ..setTreeProvider(null)
      ..setDiffProvider(null);
    _setActionHandler(hook, null);
    _hook = null;
  }

  /// Installs [probe]; answers whether it was accepted.
  ///
  /// A release-mode (or retired) probe is refused and retains nothing.
  static bool install(ZfaXrayProbe probe) {
    if (!probe.isEnabled) return false;
    if (!_probes.contains(probe)) _probes.add(probe);
    _sync();
    return true;
  }

  /// Removes [probe] and retires it; answers whether it was installed.
  static bool uninstall(ZfaXrayProbe probe) {
    final removed = _probes.remove(probe);
    if (removed) {
      probe.retire();
      _sync();
    }
    return removed;
  }

  /// Clears every probe and the attached hook (tests, hot restart).
  static void reset() {
    for (final probe in _probes) {
      probe.retire();
    }
    _probes.clear();
    final hook = _hook;
    if (hook != null) {
      hook
        ..setTreeProvider(null)
        ..setDiffProvider(null);
      _setActionHandler(hook, null);
    }
    _hook = null;
  }

  /// Pushes [handler] only into a hook that implements [ZfaXrayActionHook].
  ///
  /// A generated hook that predates the action API implements only
  /// [ZfaXrayHook]; it keeps receiving the tree and diff providers.
  static void _setActionHandler(
    ZfaXrayHook hook,
    ZfaXrayActionHandler? handler,
  ) {
    if (hook is ZfaXrayActionHook) hook.setActionHandler(handler);
  }

  static void _sync() {
    final hook = _hook;
    if (hook == null) return;
    final winner = activeProbe;
    hook
      ..setTreeProvider(winner?.treeJson)
      ..setDiffProvider(winner?.diffJson);
    _setActionHandler(hook, winner?.actionHandler);
  }
}
