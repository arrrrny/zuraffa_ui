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
