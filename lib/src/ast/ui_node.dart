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
@ZorphyValue()
sealed class $DisplayUiNode implements $UiNode {
  String? get text;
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
