/// The debug/profile-only UiNode X-Ray tree serializer and structural diff.
///
/// X-Ray answers "what is the app rendering right now?", and the follow-up
/// "what changed between two renders?". This library turns a rendered [UiNode]
/// tree into deterministic JSON keyed by [UiNode.contractId] and diffs two
/// captures by the same key, so an E2E driver (`zfa_xray.dart`) can assert a UI
/// state transition instead of a pixel or a widget-key query.
///
/// Everything here is a debug surface: the entry points are gated on
/// [ZfaXrayBuildMode.isEnabled] (`kDebugMode || kProfileMode`), and a release
/// build gets [ZfaXrayTreeSnapshot]'s disabled payload with no node captured.
library;

import 'dart:ui' show Offset, TextDirection;

import 'package:collection/collection.dart' show DeepCollectionEquality;
import 'package:flutter/foundation.dart';

import 'package:zuraffa_ui/ast.dart' show uiNodeChildren;
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';

part 'zfa_xray_tree/model.dart';
part 'zfa_xray_tree/capture.dart';
part 'zfa_xray_tree/diff.dart';
