// The v8 polymorphic UI node AST (ZUI-001).
//
// ONE library by necessity: zorphy resolves a sealed hierarchy from the
// declarations in the same library, so every node branch lives here and the
// generator emits one shared part. Branch classes are `sealed` declarations
// implemented by their variants; `$UiNode` carries the wire discriminator
// `nodeType`.
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_style.dart';
part 'ui_node.zorphy.dart';

/// The polymorphic node root: every rendered element is a [UiNode].
@ZorphyValue(discriminator: 'nodeType')
sealed class $UiNode {
  /// Stable component-contract identity, mandatory on every node.
  String get contractId;

  /// Optional expression governing whether this node renders.
  String? get visibleWhen;

  /// Optional presentation overrides.
  $UiStyle? get style;
}

/// Nodes that arrange child nodes.
///
/// The sealed branch is implemented by the typed layout variants below, so a
/// renderer can switch over every layout kind exhaustively.
@ZorphyValue()
sealed class $LayoutUiNode implements $UiNode {
  List<$UiNode> get children;

  /// Spacing between visible children, in logical pixels.
  double? get gap;

  /// Flex factor when this node is a child of a [ZfaRowNode] or
  /// [ZfaColumnNode]; renders wrapped in a `Flexible`.
  int? get flex;

  /// Uniform inner padding, in logical pixels.
  double? get padding;
}

/// Arranges [children] vertically (ZUI-009).
@ZorphyValue()
abstract class $ZfaColumnNode implements $LayoutUiNode {
  /// Vertical arrangement, e.g. `start`, `center`, `spaceBetween`.
  String? get mainAxisAlignment;

  /// Horizontal arrangement, e.g. `start`, `center`, `stretch`.
  String? get crossAxisAlignment;
}

/// Arranges [children] horizontally (ZUI-009).
@ZorphyValue()
abstract class $ZfaRowNode implements $LayoutUiNode {
  /// Horizontal arrangement, e.g. `start`, `center`, `spaceBetween`.
  String? get mainAxisAlignment;

  /// Vertical arrangement, e.g. `start`, `center`, `stretch`.
  String? get crossAxisAlignment;
}

/// Overlays [children] on top of each other (ZUI-009).
@ZorphyValue()
abstract class $ZfaStackNode implements $LayoutUiNode {
  /// Alignment of non-positioned children, e.g. `center`, `topLeft`.
  String? get alignment;

  /// How non-positioned children are sized: `loose`, `expand` or
  /// `passthrough`.
  String? get fit;
}

/// Arranges [children] in a uniform grid (ZUI-009).
@ZorphyValue()
abstract class $ZfaGridNode implements $LayoutUiNode {
  /// Number of columns; defaults to 2.
  int? get crossAxisCount;

  /// Vertical spacing between rows, in logical pixels.
  double? get mainAxisSpacing;

  /// Horizontal spacing between columns, in logical pixels.
  double? get crossAxisSpacing;

  /// Width / height ratio of every cell; defaults to 1.
  double? get childAspectRatio;
}

/// Presents [children] on a themed card surface (ZUI-009).
@ZorphyValue()
abstract class $ZfaCardNode implements $LayoutUiNode {
  /// Shadow depth of the card surface.
  double? get elevation;

  /// The raw intent template dispatched when the whole card is tapped, so a
  /// card is a click target without wrapping its content in a button node.
  Map<String, Object?>? get onTapIntent;
}

/// Wraps [children] onto multiple runs (ZUI-009).
@ZorphyValue()
abstract class $ZfaWrapNode implements $LayoutUiNode {
  /// Main-axis alignment of each run: `start`, `center`, `end`,
  /// `spaceBetween`, `spaceAround` or `spaceEvenly`.
  String? get alignment;

  /// Cross-axis alignment of the children inside a run: `start`, `center`
  /// or `end`; any other value falls back to `start`.
  String? get crossAxisAlignment;

  /// Spacing between children of one run, in logical pixels.
  double? get spacing;

  /// Spacing between runs, in logical pixels.
  double? get runSpacing;
}

/// A tabbed layout (ZUI-009): [labels] title the [children] panels.
@ZorphyValue()
abstract class $ZfaTabsNode implements $LayoutUiNode {
  /// The tab titles, one per child; a missing entry falls back to the child's
  /// contract id.
  List<String>? get labels;

  /// The tab selected on first render; defaults to the first.
  int? get initialIndex;
}

/// A collapsible accordion (ZUI-009): [labels] title the [children] panels.
@ZorphyValue()
abstract class $ZfaAccordionNode implements $LayoutUiNode {
  /// The item headers, one per child; a missing entry falls back to the
  /// child's contract id.
  List<String>? get labels;

  /// Whether several items may be open at once.
  bool? get allowMultiple;

  /// The item indexes open on first render.
  List<int>? get initialOpen;
}

/// Scrolls [children] along [axis] (ZUI-009).
@ZorphyValue()
abstract class $ZfaScrollNode implements $LayoutUiNode {
  /// Scroll direction: `vertical` (default) or `horizontal`.
  String? get axis;
}

/// A responsive page shell: switches between bottom navigation on compact
/// widths and a navigation rail on medium/expanded widths (ZUI-009).
@ZorphyValue()
abstract class $ZfaResponsiveScaffoldNode implements $LayoutUiNode {
  /// Header slot rendered above the body.
  $UiNode? get appBar;

  /// Main content slot; falls back to [children].
  $UiNode? get body;

  /// Bottom navigation slot on compact widths, rail fallback otherwise.
  $UiNode? get bottomBar;

  /// Drawer slot.
  $UiNode? get drawer;

  /// Navigation rail slot on medium/expanded widths.
  $UiNode? get rail;
}

/// Nodes that present content.
///
/// The sealed branch is implemented by the typed display variants below, so a
/// renderer can switch over every display kind exhaustively and a variant
/// carries only the props its renderer reads. No prop is a raw widget,
/// closure or color (spec 1100 FR-4).
@ZorphyValue()
sealed class $DisplayUiNode implements $UiNode {
  /// The reactive binding URI for the node's primary value, e.g.
  /// `store:Product/sku-1/title`. Takes precedence over the static fallback.
  String? get bind;
}

/// A static text leaf, or a templated one (ZUI-010).
@ZorphyValue()
abstract class $ZfaTextNode implements $DisplayUiNode {
  /// The static text, or the fallback text of a templated node.
  String? get text;

  /// A template string whose `${<binding uri>}` segments are resolved
  /// reactively, e.g. `Total: ${store:Cart/main/total}`. Takes precedence
  /// over [text] when no [bind] is set.
  String? get template;

  /// Maximum rendered lines; the rest is clipped to [overflow].
  int? get maxLines;

  /// How overflowing text is clipped: `ellipsis`, `clip`, `fade`, `visible`.
  String? get overflow;

  /// Horizontal alignment of the text: `start`, `center`, `end`, `justify`.
  String? get textAlign;
}

/// A badge over the engine's badge surface (ZUI-010).
@ZorphyValue()
abstract class $ZfaBadgeNode implements $DisplayUiNode {
  /// The badge label.
  String? get text;

  /// The badge variant: `secondary`, `outline` or `destructive`.
  String? get variant;
}

/// An image (ZUI-010).
@ZorphyValue()
abstract class $ZfaImageNode implements $DisplayUiNode {
  /// The image source URL.
  String? get src;

  /// The image alternative text, also its semantics label.
  String? get alt;

  /// The image fit: `contain`, `cover`, `fill`, `fitWidth`, `fitHeight`,
  /// `none` or `scaleDown`.
  String? get fit;

  /// The image width in logical pixels.
  double? get width;

  /// The image height in logical pixels.
  double? get height;

  /// The image size in logical pixels, used when [width] or [height] is null.
  double? get size;
}

/// A price tag (ZUI-010).
@ZorphyValue()
abstract class $ZfaPriceTagNode implements $DisplayUiNode {
  /// The price tag's amount.
  double? get price;

  /// The price tag's struck-through "compare at" amount.
  double? get compareAtPrice;

  /// The price tag's ISO 4217 currency code, e.g. `USD`.
  String? get currency;

  /// The reactive binding URI for [compareAtPrice].
  String? get compareAtBind;
}

/// An icon over the curated Lucide vocabulary (ZUI-010).
@ZorphyValue()
abstract class $ZfaIconNode implements $DisplayUiNode {
  /// The icon name (kebab or snake case, e.g. `shopping-cart`).
  String? get icon;

  /// Fallback text when [icon] is absent.
  String? get text;

  /// The icon color token.
  String? get variant;

  /// The icon size in logical pixels.
  double? get size;

  /// The icon's semantics label.
  String? get alt;
}

/// A progress bar (ZUI-010).
@ZorphyValue()
abstract class $ZfaProgressNode implements $DisplayUiNode {
  /// The progress value in `0.0..1.0`; absent with [indeterminate] renders
  /// an indeterminate bar.
  double? get value;

  /// Whether the bar animates without a value.
  bool? get indeterminate;

  /// The bar's semantics label.
  String? get alt;
}

/// A horizontal or vertical rule (ZUI-010).
@ZorphyValue()
abstract class $ZfaDividerNode implements $DisplayUiNode {
  /// Orientation: `horizontal` (default) or `vertical`.
  String? get orientation;

  /// The rule's thickness in logical pixels.
  double? get thickness;
}

/// Empty space that pushes siblings apart (ZUI-010).
///
/// A null [size] collapses to zero, so the space is filled by a `flex` style
/// factor inside a row or column instead.
@ZorphyValue()
abstract class $ZfaSpacerNode implements $DisplayUiNode {
  /// The space in logical pixels, on both axes.
  double? get size;
}

/// A user or entity avatar (ZUI-010).
@ZorphyValue()
abstract class $ZfaAvatarNode implements $DisplayUiNode {
  /// The image source URL.
  String? get src;

  /// Text shown when the image is absent or fails to load (initials).
  String? get fallback;

  /// The avatar size in logical pixels; defaults to the theme's size.
  double? get size;
}

/// An inline callout over the engine's alert surface (ZUI-010).
@ZorphyValue()
abstract class $ZfaAlertNode implements $DisplayUiNode {
  /// The alert heading.
  String? get title;

  /// The alert body.
  String? get text;

  /// The alert variant: `primary` (default) or `destructive`.
  String? get variant;

  /// The leading icon name from the Lucide vocabulary.
  String? get icon;
}

/// A numeric KPI: a caption, a value, a delta and a trend direction
/// (ZUI-010).
@ZorphyValue()
abstract class $ZfaMetricNode implements $DisplayUiNode {
  /// The metric caption, e.g. `Conversion`.
  String? get label;

  /// The metric value, e.g. `12.4%`.
  String? get value;

  /// The change since the previous period, e.g. `+2.1%`.
  String? get delta;

  /// The trend direction: `up`, `down` or `flat`.
  String? get trend;
}

/// A star rating: [score] out of [maxScore], with an optional review
/// [count] (ZUI-010).
@ZorphyValue()
abstract class $ZfaRatingNode implements $DisplayUiNode {
  /// The awarded score.
  double? get score;

  /// The maximum score; defaults to 5.
  double? get maxScore;

  /// The number of ratings behind the score.
  int? get count;
}

/// Nodes the user can act on.
///
/// One branch carries the whole interactive vocabulary (ZUI-011):
/// [interactiveType] selects the renderer and every kind-specific prop is an
/// optional, typed field. No prop is a raw widget, closure or color: an action
/// is a wire intent template, dispatched through the host's
/// `UiActionDispatcher`, and a value is addressed by its `ui:` pointer.
@ZorphyValue()
sealed class $InteractiveUiNode implements $UiNode {
  bool get enabled;

  /// Optional expression governing [enabled].
  String? get enabledWhen;

  /// Which interactive renderer renders this node: `button`, `input`,
  /// `toggle`, `select` or `slider`. Absent renders the plain placeholder.
  String? get interactiveType;

  /// The visible label: button text, field label, or toggle/slider label.
  String? get label;

  /// The `ui:<jsonPointer>` two-way binding URI for the node's value, e.g.
  /// `ui:/editDraft/price`.
  String? get bind;

  /// The value type an input coerces its text to: `string`, `double`, `int`,
  /// `bool` or `dateTime`.
  String? get valueType;

  /// The button variant: `primary`, `secondary` or `destructive`.
  String? get variant;

  /// The input's placeholder text.
  String? get placeholder;

  /// The helper text shown under an input when it has no validation error.
  String? get helperText;

  /// The select's options; each entry is both the label and the value.
  List<String>? get options;

  /// The slider's minimum value.
  double? get min;

  /// The slider's maximum value.
  double? get max;

  /// The slider's step; a positive step divides `[min], [max]` into stops.
  double? get step;

  /// The raw intent template dispatched when the node is tapped.
  Map<String, Object?>? get onTapIntent;

  /// The raw intent template dispatched when an input is submitted.
  Map<String, Object?>? get onSubmittedIntent;
}

/// Nodes that render a collection of child nodes.
///
/// One branch carries the whole collection vocabulary (ZUI-012):
/// [collectionType] selects the renderer (`listView` or `dataTable`), and the
/// remaining fields describe the row source, the row template and the table's
/// columns. A node with no type keeps the plain column of [items].
@ZorphyValue()
sealed class $CollectionUiNode implements $UiNode {
  List<$UiNode> get items;

  /// Which collection renderer renders this node: `listView` or `dataTable`.
  /// Absent renders [items] as a plain column.
  String? get collectionType;

  /// The row-source binding URI: a `store-query:` over an entity type, or a
  /// `domain:` pointer to a slice of principal keys.
  String? get bind;

  /// The entity type rows are read as, e.g. `Product`.
  ///
  /// A `store-query:` binding carries its own type; this field is what a
  /// `domain:` slice of principal keys needs to resolve each key in the store.
  String? get entityType;

  /// The template instantiated once per row.
  ///
  /// Inside it, `${item.<field>}` references the row's entity fields and
  /// `${item}` the whole row map.
  $UiNode? get itemTemplate;

  /// Data-table column field paths, RFC 6901 pointers such as `/title` or
  /// `/address/city`, each resolved through the entity's `resolvePath`.
  List<String>? get columns;

  /// The intent template a sortable table header dispatches.
  ///
  /// `${sort.field}` carries the column's field path and `${sort.direction}`
  /// the `asc` / `desc` direction of the SortSpec.
  Map<String, Object?>? get sortIntent;

  /// The intent template a table row dispatches when selected; the row is
  /// available as the `${item.<field>}` reference.
  Map<String, Object?>? get onRowTapIntent;
}

/// Nodes that fill a named host slot.
@ZorphyValue()
sealed class $SlotUiNode implements $UiNode {
  /// The registered slot id, e.g. `zikzak.webview`.
  String get slotName;

  /// Typed parameters handed to the registered slot builder verbatim.
  ///
  /// The allowlist resolves [slotName] to native code; these params are the
  /// node's payload for that builder (a URL, a height, …), never a widget or
  /// a closure. Read them through the typed accessors of
  /// `ZfaSlotParams` so a mistyped value is null, not a cast error.
  Map<String, Object?>? get slotParams;
}

/// Nodes that render one of several template subtrees from an async slice.
///
/// [bind] is a `domain:` binding URI resolving to a zuraffa v8 `AsyncSlice`
/// (e.g. `domain:/listIds`): idle and loading render [loadingNode], a failure
/// renders [errorNode] (or a diagnosed default card), and ready renders
/// [contentNode] with a top refresh indicator while the slice reports
/// `isRefreshing`. [retryIntent] is the raw intent template the error
/// affordance dispatches through the host's `UiActionDispatcher`.
@ZorphyValue()
sealed class $AsyncBoundaryUiNode implements $UiNode {
  /// Binding URI resolving to an `AsyncSlice`.
  String get bind;

  /// Template rendered while the slice is idle or loading.
  $UiNode? get loadingNode;

  /// Template rendered when the slice failed.
  $UiNode? get errorNode;

  /// Template rendered when the slice is ready.
  $UiNode? get contentNode;

  /// Raw intent template dispatched by the error retry affordance.
  Map<String, Object?>? get retryIntent;
}
