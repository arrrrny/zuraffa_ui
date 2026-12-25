part of '../display_node_builders.dart';

/// A display leaf that renders static text, a bound value or a template.
///
/// `bind` wins over `template`, which wins over `text`; a binding with no
/// resolver in scope renders the static fallback instead of failing.
class ZfaTextDisplay extends StatelessWidget {
  /// Creates a text renderer for [node].
  const ZfaTextDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaTextNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    // `ZfaStyledNode` (the registry wraps every node in it) is the single
    // reader of `UiNode.style`, so the leaf itself renders plain text that
    // inherits the merged `DefaultTextStyle`.
    final binding = node.bind;
    if (binding != null) {
      return _bound(
        binding: binding,
        resolverFor: resolverFor,
        fallback: Text(node.text ?? ''),
        builder: (value) => _styledText('${value ?? ''}'),
      );
    }
    final template = node.template;
    if (template != null) {
      return ZfaTemplateText(
        template: template,
        resolverFor: resolverFor,
        item: ZfaItemScope.itemOf(context),
        style: _resolveStyle(context, node.style),
        maxLines: _maxLines(node.maxLines),
        overflow: node.overflow,
        textAlign: node.textAlign,
      );
    }
    return _styledText(node.text ?? '');
  }

  /// The node's text with its line limit, overflow and alignment applied.
  Widget _styledText(String text) => Text(
    text,
    maxLines: _maxLines(node.maxLines),
    overflow: _textOverflow(node.overflow),
    textAlign: _textAlign(node.textAlign),
  );
}

/// Renders a template string with every `${<binding uri>}` segment reactive.
///
/// Each placeholder is one bound signal observed by this element, so a patch
/// on one placeholder rebuilds this text only. `${item.<field>}` placeholders
/// resolve against the enclosing [ZfaItemScope] instead of a signal, keeping
/// an item template's row fields addressable. Without a resolver the binding
/// placeholders stay verbatim, exactly like an unbound text node.
class ZfaTemplateText extends StatefulWidget {
  /// Creates a template text renderer.
  const ZfaTemplateText({
    super.key,
    required this.template,
    this.resolverFor,
    this.item = const <String, Object?>{},
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  /// The template, e.g. `Total: ${store:Cart/main/total}`.
  final String template;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  /// The enclosing row, addressed by `${item.<field>}` placeholders.
  final Map<String, Object?> item;

  /// The resolved style of the owning text node, when the theme supplied one.
  final ZfaResolvedStyle? style;

  /// Maximum rendered lines, when the owning node limits them.
  final int? maxLines;

  /// How overflowing text is clipped, when the owning node sets it.
  final String? overflow;

  /// Horizontal alignment, when the owning node sets it.
  final String? textAlign;

  @override
  State<ZfaTemplateText> createState() => _ZfaTemplateTextState();
}

class _ZfaTemplateTextState extends State<ZfaTemplateText> {
  /// One entry per non-`item.` placeholder, in template order: the bound
  /// signal when a resolver served it, `null` when the placeholder stays
  /// verbatim. Keeping the null entries is what aligns [_render]'s positional
  /// read when only some placeholders resolve (a `local:` span beside a
  /// `store:` one without a host resolver).
  final List<ZfaBoundSignal?> _bounds = <ZfaBoundSignal?>[];
  final List<void Function()> _detachers = <void Function()>[];

  /// The listener handed to [ZfaBoundSignal.observe], kept in a field.
  ///
  /// `observe` holds its listener weakly (the owner is expected to keep it
  /// alive), so a freshly-minted tear-off passed inline is collectable while
  /// this state is still mounted: a GC then silently drops the binding's
  /// rebuild notification and the template stops reacting. The sibling
  /// builders ([ZfaBoundBuilder], the collection row builder) already keep
  /// their listener in a field for exactly this reason.
  late final void Function() _listener = _onChanged;

  /// Whether [source] addresses the enclosing row instead of a binding.
  static bool _isItemReference(String source) {
    final trimmed = source.trim();
    return trimmed == 'item' || trimmed.startsWith('item.');
  }

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(covariant ZfaTemplateText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.template != widget.template ||
        oldWidget.resolverFor != widget.resolverFor ||
        !identical(oldWidget.item, widget.item)) {
      _detach();
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _attach() {
    for (final match in templatePlaceholder.allMatches(widget.template)) {
      final source = match.group(1)!;
      if (_isItemReference(source)) continue;
      final resolver = widget.resolverFor?.call(source);
      if (resolver == null) {
        _bounds.add(null);
        continue;
      }
      final bound = resolver.bind(source);
      _bounds.add(bound);
      _detachers.add(bound.observe(this, _listener));
    }
  }

  void _detach() {
    for (final detach in _detachers) {
      detach();
    }
    _detachers.clear();
    for (final bound in _bounds) {
      bound?.dispose();
    }
    _bounds.clear();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  String _render() {
    final buffer = StringBuffer();
    var cursor = 0;
    var boundIndex = 0;
    for (final match in templatePlaceholder.allMatches(widget.template)) {
      buffer.write(widget.template.substring(cursor, match.start));
      final source = match.group(1)!.trim();
      final Object? value;
      if (_isItemReference(source)) {
        final path = source.length <= 4 ? '' : source.substring(5);
        value = readItemPath(widget.item, path);
      } else {
        value = boundIndex < _bounds.length ? _bounds[boundIndex]?.value : null;
        boundIndex++;
      }
      buffer.write(switch (value) {
        null => _isItemReference(source) ? '' : match.group(0),
        final ZfaBindingDiagnostic diagnostic => '⚠ ${diagnostic.message}',
        _ => '$value',
      });
      cursor = match.end;
    }
    buffer.write(widget.template.substring(cursor));
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) => Text(
    _render(),
    style: _mergedStyle(widget.style),
    maxLines: _maxLines(widget.maxLines),
    overflow: _textOverflow(widget.overflow),
    textAlign: _textAlign(widget.textAlign),
  );
}
