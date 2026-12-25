/// The declarative intent dispatcher (ZUI-007).
///
/// Dynamic nodes trigger typed commands through raw wire JSON. The pipeline
/// is one trust boundary wide:
///
/// 1. [UiActionTemplate.resolve] interpolates `${…}` references into typed
///    values;
/// 2. [ZfaIntentCodecRegistry] resolves the payload's `kind` to the
///    `@ZorphyIntent`'s generated `fromWire` decoder;
/// 3. [UiActionDispatcher] hands the decoded intent to the kernel
///    [ZfaController] with the node's `contractId` on the [ZfaContext].
///
/// The raw interpolated map never reaches the controller and never becomes a
/// renderer property model, and a duplicate tap while the same intent digest
/// is in flight dispatches nothing.
library;

import 'dart:collection';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';

part 'ui_action_dispatcher/types.dart';
part 'ui_action_dispatcher/dispatcher.dart';
