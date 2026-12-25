import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/toggle.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/components/toggle.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/debug_check.dart';
import 'package:zuraffa_ui/src/utils/provider.dart';
import 'package:zuraffa_ui/src/utils/separated_iterable.dart';
part '../presentation/controllers/toggle_group_controller.dart';
part 'toggle_group/item.dart';
part 'toggle_group/state.dart';

/// The selection type of a [ShadToggleGroup].
enum ShadToggleGroupType { single, multiple }

/// {@template ShadToggleGroup}
/// A set of two-state toggles, styled according to the Shadcn UI design
/// system.
///
/// Use the default constructor to allow at most one pressed item, or
/// [ShadToggleGroup.multiple] to allow any number of pressed items.
///
/// The group is a single Tab stop, entered on the first pressed item (or the
/// last focused one). The arrow keys move the focus between the items and wrap
/// around: a horizontal group uses all four arrows, like shadcn/ui, while a
/// vertical group ignores Left and Right. Home/PageUp and End/PageDown move it
/// to the first and last item, and disabled items are skipped.
/// {@endtemplate}
class ShadToggleGroup<T> extends StatefulWidget {
  /// Creates a toggle group where at most one item can be pressed.
  ShadToggleGroup({
    super.key,
    required this.items,
    T? initialValue,
    this.onChanged,
    this.allowDeselection = true,
    this.enabled = true,
    this.variant,
    this.size,
    this.axis,
    this.spacing,
    this.controller,
  }) : type = ShadToggleGroupType.single,
       initialValues = {?initialValue},
       onMultipleChanged = null;

  /// Creates a toggle group where any number of items can be pressed.
  const ShadToggleGroup.multiple({
    super.key,
    required this.items,
    this.initialValues = const {},
    ValueChanged<Set<T>>? onChanged,
    this.enabled = true,
    this.variant,
    this.size,
    this.axis,
    this.spacing,
    this.controller,
  }) : type = ShadToggleGroupType.multiple,
       onMultipleChanged = onChanged,
       onChanged = null,
       allowDeselection = true;

  /// {@template ShadToggleGroup.type}
  /// Whether at most one item ([ShadToggleGroupType.single]) or any number of
  /// items ([ShadToggleGroupType.multiple]) can be pressed.
  /// {@endtemplate}
  final ShadToggleGroupType type;

  /// {@template ShadToggleGroup.items}
  /// The items of the toggle group.
  /// {@endtemplate}
  final List<ShadToggleGroupItem<T>> items;

  /// {@template ShadToggleGroup.initialValues}
  /// The values of the items that are initially pressed.
  /// {@endtemplate}
  final Set<T> initialValues;

  /// {@template ShadToggleGroup.onChanged}
  /// Called with the pressed value when it changes, or null when the pressed
  /// item is deselected. Only used by the single type.
  /// {@endtemplate}
  final ValueChanged<T?>? onChanged;

  /// {@template ShadToggleGroup.onMultipleChanged}
  /// Called with the pressed values when they change. Only used by the
  /// multiple type.
  /// {@endtemplate}
  final ValueChanged<Set<T>>? onMultipleChanged;

  /// {@template ShadToggleGroup.allowDeselection}
  /// Whether pressing the pressed item deselects it, defaults to true.
  /// Only used by the single type.
  /// {@endtemplate}
  final bool allowDeselection;

  /// {@template ShadToggleGroup.enabled}
  /// Whether the toggle group is enabled, defaults to true.
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadToggleGroup.variant}
  /// The variant of the items, defaults to [ShadToggleVariant.primary].
  /// {@endtemplate}
  final ShadToggleVariant? variant;

  /// {@template ShadToggleGroup.size}
  /// The size of the items, defaults to [ShadButtonSize.regular].
  /// {@endtemplate}
  final ShadButtonSize? size;

  /// {@template ShadToggleGroup.axis}
  /// The direction in which the items are laid out, defaults to
  /// [Axis.horizontal].
  /// {@endtemplate}
  final Axis? axis;

  /// {@template ShadToggleGroup.spacing}
  /// The space between the items, defaults to 0.
  ///
  /// When 0, the items are joined together, sharing their borders. Joined items
  /// draw the focus ring inside their bounds instead of around them, otherwise
  /// the next item would paint over it.
  /// {@endtemplate}
  final double? spacing;

  /// {@template ShadToggleGroup.controller}
  /// An optional controller to read or change the pressed values.
  ///
  /// With the single type, only the first pressed value (in the order of
  /// [items]) is used.
  /// {@endtemplate}
  final ShadToggleGroupController<T>? controller;

  @override
  State<ShadToggleGroup<T>> createState() => ShadToggleGroupState<T>();
}
