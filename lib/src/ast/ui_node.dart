// The v8 polymorphic UI node AST (ZUI-001).
//
// ONE library by necessity: zorphy resolves a sealed hierarchy from the
// declarations in the same library, so every node branch lives here and the
// generator emits one shared part. Branch classes are `sealed` declarations
// implemented by their variants; `$UiNode` carries the wire discriminator
// `nodeType`.
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ui/src/ast/ui_style.dart';
part 'ui_node.g.dart';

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
@ZorphyValue()
sealed class $LayoutUiNode implements $UiNode {
  List<$UiNode> get children;
}

/// Nodes that present content.
///
/// One branch carries the whole display vocabulary (ZUI-010): [displayType]
/// selects the renderer and every kind-specific prop is an optional, typed
/// field. All props are optional so a plain text node stays the smallest
/// possible document, and no prop is a raw widget, closure or color (spec 1100
/// FR-4).
@ZorphyValue()
sealed class $DisplayUiNode implements $UiNode {
  /// The static text, or the fallback text of a bound/templated node.
  String? get text;

  /// Which display renderer renders this node: `text`, `badge`, `image`,
  /// `priceTag`, `icon` or `progress`. Absent means `text`.
  String? get displayType;

  /// The reactive binding URI for the node's primary value, e.g.
  /// `store:Product/sku-1/title`. Takes precedence over [text].
  String? get bind;

  /// A template string whose `${<binding uri>}` segments are resolved
  /// reactively, e.g. `Total: ${store:Cart/main/total}`. Takes precedence
  /// over [text] when no [bind] is set.
  String? get template;

  /// The badge variant (`secondary`, `outline`, `destructive`) or the icon
  /// color token.
  String? get variant;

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

  /// The icon name (kebab or snake case, e.g. `shopping-cart`).
  String? get icon;

  /// The icon or image size in logical pixels.
  double? get size;

  /// The progress value in `0.0..1.0`; absent with [indeterminate] renders
  /// an indeterminate bar.
  double? get value;

  /// Whether a progress node animates without a value.
  bool? get indeterminate;

  /// The price tag's amount.
  double? get price;

  /// The price tag's struck-through "compare at" amount.
  double? get compareAtPrice;

  /// The price tag's ISO 4217 currency code, e.g. `USD`.
  String? get currency;

  /// The reactive binding URI for [compareAtPrice].
  String? get compareAtBind;
}

/// Nodes the user can act on.
@ZorphyValue()
sealed class $InteractiveUiNode implements $UiNode {
  bool get enabled;

  /// Optional expression governing [enabled].
  String? get enabledWhen;
}

/// Nodes that render a collection of child nodes.
@ZorphyValue()
sealed class $CollectionUiNode implements $UiNode {
  List<$UiNode> get items;
}

/// Nodes that fill a named host slot.
@ZorphyValue()
sealed class $SlotUiNode implements $UiNode {
  String get slotName;
}
