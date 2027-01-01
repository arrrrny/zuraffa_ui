// The v8 async-boundary renderer (ZUI-013).
//
// A dynamic screen binds one subtree to an async data slice and supplies the
// three templates it may render. The slice arrives through the host's binding
// resolver (`domain:/listIds`), never as a raw property map, and the switch
// over the sealed `AsyncSlice` is exhaustive: idle/loading, ready and failed
// all have a named arm.
import 'package:flutter/widgets.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';

/// Registers the async-boundary renderer, replacing the plain
/// [AsyncBoundaryUiNode] branch default.
void registerAsyncBoundaryNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<AsyncBoundaryUiNode>(buildAsyncBoundaryNode);
}

/// Renders [node] through [ZfaAsyncBoundaryNode].
Widget buildAsyncBoundaryNode(
  UiRenderContext context,
  AsyncBoundaryUiNode node,
) => ZfaAsyncBoundaryNode(renderContext: context, node: node);

/// Renders one of the node's templates from the `AsyncSlice` behind [node].
///
/// The slice is read through a [ZfaBoundBuilder], so a store/signal update
/// rebuilds only this subtree. A binding that cannot resolve (a missing
/// domain slice, an unknown scheme) renders the diagnosed error card; a
/// plain domain value (a host that registered a list instead of a slice) is
/// treated as ready content, so the node stays useful without the wrapper.
class ZfaAsyncBoundaryNode extends StatelessWidget {
  /// Creates an async-boundary renderer.
  const ZfaAsyncBoundaryNode({
    super.key,
    required this.renderContext,
    required this.node,
  });

  /// The render context carrying the resolver, dispatcher and registry.
  final UiRenderContext renderContext;

  /// The node being rendered.
  final AsyncBoundaryUiNode node;

  @override
  Widget build(BuildContext context) {
    final resolver = renderContext.bindingResolverFor(node.bind);
    if (resolver == null) {
      // No resolver: the templates are static, so render the loading
      // template as the only honest state (nothing will ever resolve).
      return _template(renderContext, node.loadingNode) ??
          const _ZfaAsyncLoadingPlaceholder();
    }
    return ZfaBoundBuilder(
      binding: node.bind,
      resolver: resolver,
      builder: (context, value) => _slice(renderContext, value),
    );
  }

  Widget _slice(UiRenderContext context, Object? value) {
    if (value is AsyncSlice<Object?>) {
      return switch (value) {
        AsyncSliceIdle() || AsyncSliceLoading() =>
          _template(context, node.loadingNode) ??
              const _ZfaAsyncLoadingPlaceholder(),
        AsyncSliceReady(:final isRefreshing) => _ready(context, isRefreshing),
        AsyncSliceFailed(:final failure) => _failed(context, failure),
      };
    }
    if (value is ZfaBindingDiagnostic) {
      return _failed(
        context,
        AppFailure.network(message: value.message),
        diagnostic: value,
      );
    }
    return _ready(context, false);
  }

  Widget _ready(UiRenderContext context, bool isRefreshing) {
    final content = _template(context, node.contentNode);
    if (!isRefreshing) return content ?? const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const ShadProgress(minHeight: 2, semanticsLabel: 'Refreshing'),
        ?content,
      ],
    );
  }

  Widget _failed(
    UiRenderContext context,
    AppFailure failure, {
    ZfaBindingDiagnostic? diagnostic,
  }) {
    final template = _template(context, node.errorNode);
    final retry = node.retryIntent;
    if (template != null) {
      if (retry == null) return template;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          template,
          _RetryButton(
            context: context,
            retryIntent: retry,
            failure: failure,
            contractId: node.contractId,
          ),
        ],
      );
    }
    return _ZfaAsyncErrorCard(
      failure: failure,
      diagnostic: diagnostic,
      retryIntent: retry,
      context: context,
      contractId: node.contractId,
    );
  }

  Widget? _template(UiRenderContext context, UiNode? template) =>
      template == null ? null : context.render(template);
}

/// The default loading surface: one indeterminate progress bar.
class _ZfaAsyncLoadingPlaceholder extends StatelessWidget {
  const _ZfaAsyncLoadingPlaceholder();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(8),
    child: ShadProgress(minHeight: 4, semanticsLabel: 'Loading'),
  );
}

/// The default failure surface: the failure message plus a retry action.
///
/// It is accessible by construction: a live-region semantics node announces
/// the failure, and the retry button keeps a 48dp target with keyboard focus.
class _ZfaAsyncErrorCard extends StatelessWidget {
  const _ZfaAsyncErrorCard({
    required this.failure,
    required this.context,
    required this.contractId,
    this.diagnostic,
    this.retryIntent,
  });

  final AppFailure failure;
  final ZfaBindingDiagnostic? diagnostic;
  final Map<String, Object?>? retryIntent;
  final UiRenderContext context;
  final String contractId;

  @override
  Widget build(BuildContext buildContext) {
    final retry = retryIntent;
    return Semantics(
      container: true,
      liveRegion: true,
      label: failure.message,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(failure.message, maxLines: 3, overflow: TextOverflow.ellipsis),
            if (diagnostic != null)
              Text(
                diagnostic!.fault.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            if (retry != null)
              _RetryButton(
                context: context,
                retryIntent: retry,
                failure: failure,
                contractId: contractId,
              ),
          ],
        ),
      ),
    );
  }
}

/// The retry affordance shared by the default and templated error surfaces.
///
/// It dispatches like the interactive button does: the outcome is awaited,
/// a rejected intent surfaces its violations instead of disappearing, a
/// throwing controller is reported rather than escaping as an unhandled
/// async error, and the template resolves against the same `ui`/`param`
/// namespaces the rest of the tree uses.
class _RetryButton extends StatefulWidget {
  const _RetryButton({
    required this.context,
    required this.retryIntent,
    required this.failure,
    required this.contractId,
  });

  final UiRenderContext context;
  final Map<String, Object?> retryIntent;
  final AppFailure failure;
  final String contractId;

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton> {
  bool _pending = false;
  List<String> _violations = const <String>[];

  UiActionContext _actionContext() => UiActionContext(
    item: <String, Object?>{'message': widget.failure.message},
    ui: widget.context.uiState?.snapshot() ?? const <String, Object?>{},
    param: widget.context.localParams,
  );

  Future<void> _dispatch() async {
    final actions = widget.context.actions;
    if (actions == null) return;
    setState(() {
      _pending = true;
      _violations = const <String>[];
    });
    try {
      final outcome = await actions.dispatch(
        widget.retryIntent,
        context: _actionContext(),
        sourceContractId: widget.contractId,
        navigation: widget.context.navigation,
      );
      if (!mounted) return;
      setState(() => _violations = _messagesFor(outcome));
    } on Object catch (error) {
      if (mounted) {
        setState(() => _violations = <String>['retry failed: $error']);
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  /// The lines to show for [outcome]: real failures surface; the blocked and
  /// successful variants stay quiet (a duplicate is already suppressed, so
  /// there is nothing new to report). Keeps the rejected-violation format the
  /// affordance has always used.
  List<String> _messagesFor(UiActionOutcome outcome) => switch (outcome) {
    UiActionFailed(:final failure) ||
    UiActionNavigationFailed(:final failure) => <String>[failure.message],
    UiActionRejected(:final violations) =>
      violations
          .map((violation) {
            final path = violation.path;
            final expected = violation.expected;
            final actual = violation.actual;
            return '$path: expected $expected, got $actual';
          })
          .toList(growable: false),
    UiActionBlockedInFlight() ||
    UiActionNavigationBlockedInFlight() ||
    UiActionDispatched() ||
    UiActionNavigated() => const <String>[],
  };

  @override
  Widget build(BuildContext buildContext) {
    final enabled = widget.context.actions != null && !_pending;
    final button = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
      child: ShadButton(
        onPressed: enabled ? _dispatch : null,
        enabled: enabled,
        child: _pending
            ? const SizedBox.square(
                dimension: 16,
                child: ShadProgress(minHeight: 16),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (_violations.isNotEmpty) const Text('⚠ '),
                  const Text('Retry'),
                ],
              ),
      ),
    );
    if (_violations.isEmpty) return button;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        button,
        for (final violation in _violations)
          Text(violation, maxLines: 2, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
