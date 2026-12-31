import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_set_state_guard.dart';

/// A widget that rebuilds only its own subtree when a binding's value changes.
///
/// The binding is resolved once per URI and observed with the element as the
/// owner: the listener is held weakly and detached on deactivate and dispose,
/// so a deactivated element is never retained by the reactive island.
class ZfaBoundBuilder extends StatefulWidget {
  /// Creates a builder over [binding], resolved by [resolver].
  const ZfaBoundBuilder({
    required this.binding,
    required this.resolver,
    required this.builder,
    this.diagnosticBuilder,
    super.key,
  });

  /// The binding URI, e.g. `store:Product/sku-1/price`.
  final String binding;

  /// The resolver that owns the reactive island.
  final ZfaBindingResolver resolver;

  /// Builds the leaf from the current value.
  final Widget Function(BuildContext context, Object? value) builder;

  /// Builds the leaf for a broken binding; when absent the diagnostic is
  /// passed to [builder] as the value.
  final Widget Function(
    BuildContext context,
    ZfaBindingDiagnostic diagnostic,
  )?
  diagnosticBuilder;

  @override
  State<ZfaBoundBuilder> createState() => _ZfaBoundBuilderState();
}

class _ZfaBoundBuilderState extends State<ZfaBoundBuilder> {
  ZfaBoundSignal? _bound;
  void Function()? _detach;
  late final void Function() _listener = _onChanged;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(covariant ZfaBoundBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.binding != widget.binding ||
        oldWidget.resolver != widget.resolver) {
      _detachBinding();
      _attach();
    }
  }

  Object? _lastValue;

  @override
  void deactivate() {
    _lastValue = _bound?.value;
    _detach?.call();
    _detach = null;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    if (_bound != null && _detach == null) {
      _detach = _bound!.observe(this, _listener);
      if (_bound!.value != _lastValue) {
        zfaSafeSetState(this, () => setState(() {}));
      }
    }
  }

  @override
  void dispose() {
    _detachBinding();
    super.dispose();
  }

  void _attach() {
    final bound = widget.resolver.bind(widget.binding);
    _bound = bound;
    _detach = bound.observe(this, _listener);
  }

  void _detachBinding() {
    _detach?.call();
    _detach = null;
    _bound?.dispose();
    _bound = null;
  }

  void _onChanged() {
    zfaSafeSetState(this, () => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final value = _bound?.value;
    final diagnostic = _bound?.diagnostic;
    final diagnosticBuilder = widget.diagnosticBuilder;
    if (diagnostic != null && diagnosticBuilder != null) {
      return diagnosticBuilder(context, diagnostic);
    }
    return widget.builder(context, value);
  }
}
