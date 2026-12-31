part of '../dialog.dart';

/// Builds the [ShadDialog] widget tree for [dialogWidget].
///
/// Extracted verbatim from [ShadDialog.build] so the class declaration stays
/// under the 600-LOC ceiling; behaviour and effective-value resolution are
/// unchanged.
Widget _buildShadDialogContent(BuildContext context, ShadDialog dialogWidget) {
  final theme = ShadTheme.of(context);
  final effectiveDialogTheme = switch (dialogWidget.variant) {
    ShadDialogVariant.primary => theme.primaryDialogTheme,
    ShadDialogVariant.alert => theme.alertDialogTheme,
  };

  final effectiveBackgroundColor =
      dialogWidget.backgroundColor ??
      effectiveDialogTheme.backgroundColor ??
      theme.colorScheme.background;

  // Localized spoken label for the default close button, exposed to
  // semantics together with the button flag so the 20x20 ghost control is a
  // labeled, tappable target for screen readers (A5 of #527).
  final closeLabel = MaterialLocalizations.of(context).closeButtonLabel;

  final effectiveCloseIcon =
      dialogWidget.closeIcon ??
      (dialogWidget.closeIconData == null &&
              effectiveDialogTheme.closeIconData == null
          ? null
          : ShadIconButton.ghost(
                icon: Icon(
                  size: 16,
                  dialogWidget.closeIconData ??
                      effectiveDialogTheme.closeIconData ??
                      LucideIcons.x,
                ),
                // 44x44 logical hit target (>= 36 minimum; 44 on touch) so
                // the close control is not a 20x20 target (#527 A5).
                width: 44,
                height: 44,
                padding: EdgeInsets.zero,
                foregroundColor: theme.colorScheme.foreground.withValues(
                  alpha: .5,
                ),
                hoverBackgroundColor: const Color(0x00000000),
                hoverForegroundColor: theme.colorScheme.foreground,
                pressedForegroundColor: theme.colorScheme.foreground,
                semanticLabel: closeLabel,
                onPressed: () => Navigator.of(context).pop(),
              ));

  final effectiveCloseIconPosition =
      dialogWidget.closeIconPosition ??
      effectiveDialogTheme.closeIconPosition ??
      ShadPosition.directional(
        top: 8,
        end: 8,
        textDirection: Directionality.of(context),
      );

  final effectiveRadius =
      dialogWidget.radius ?? effectiveDialogTheme.radius ?? theme.radius;

  final effectiveExpandActionsWhenTiny =
      dialogWidget.expandActionsWhenTiny ??
      effectiveDialogTheme.expandActionsWhenTiny ??
      true;

  final effectiveConstraints =
      dialogWidget.constraints ??
      effectiveDialogTheme.constraints ??
      const BoxConstraints(maxWidth: 512);

  final effectiveBorder =
      dialogWidget.border ??
      effectiveDialogTheme.border ??
      Border.all(color: theme.colorScheme.border);

  final effectiveShadows =
      dialogWidget.shadows ?? effectiveDialogTheme.shadows ?? ShadShadows.lg;

  final effectiveRemoveBorderRadiusWhenTiny =
      dialogWidget.removeBorderRadiusWhenTiny ??
      effectiveDialogTheme.removeBorderRadiusWhenTiny ??
      true;
  final effectivePadding =
      dialogWidget.padding ??
      effectiveDialogTheme.padding ??
      const EdgeInsets.all(24);

  final effectiveGap = dialogWidget.gap ?? effectiveDialogTheme.gap ?? 8;

  final effectiveTitleStyle =
      (dialogWidget.titleStyle ??
              effectiveDialogTheme.titleStyle ??
              theme.textTheme.large)
          .fallback(color: theme.colorScheme.foreground);

  final effectiveDescriptionStyle =
      (dialogWidget.descriptionStyle ??
              effectiveDialogTheme.descriptionStyle ??
              theme.textTheme.muted)
          .fallback(
            color: theme.colorScheme.mutedForeground,
          );

  final effectiveAlignment =
      dialogWidget.alignment ??
      effectiveDialogTheme.alignment ??
      Alignment.center;

  final effectiveMainAxisAlignment =
      dialogWidget.mainAxisAlignment ??
      effectiveDialogTheme.mainAxisAlignment ??
      MainAxisAlignment.start;

  final effectiveCrossAxisAlignment =
      dialogWidget.crossAxisAlignment ??
      effectiveDialogTheme.crossAxisAlignment ??
      CrossAxisAlignment.start;

  final effectiveScrollable =
      dialogWidget.scrollable ?? effectiveDialogTheme.scrollable ?? true;

  final effectiveScrollPadding =
      dialogWidget.scrollPadding ?? effectiveDialogTheme.scrollPadding;

  final effectiveActionsGap =
      dialogWidget.actionsGap ?? effectiveDialogTheme.actionsGap ?? 8;

  final effectiveUseSafeArea =
      dialogWidget.useSafeArea ?? effectiveDialogTheme.useSafeArea ?? true;

  final effectiveTitlePinned =
      dialogWidget.titlePinned ?? effectiveDialogTheme.titlePinned ?? false;

  final effectiveDescriptionPinned =
      dialogWidget.descriptionPinned ??
      effectiveDialogTheme.descriptionPinned ??
      false;

  final effectiveActionsPinned =
      dialogWidget.actionsPinned ?? effectiveDialogTheme.actionsPinned ?? true;

  final dialog = ConstrainedBox(
    constraints: effectiveConstraints,
    child: ShadResponsiveBuilder(
      builder: (context, breakpoint) {
        final sm = breakpoint >= theme.breakpoints.sm;

        final effectiveActionsAxis =
            dialogWidget.actionsAxis ??
            effectiveDialogTheme.actionsAxis ??
            (sm ? Axis.horizontal : Axis.vertical);

        final effectiveActionsMainAxisSize =
            dialogWidget.actionsMainAxisSize ??
            effectiveDialogTheme.actionsMainAxisSize ??
            MainAxisSize.min;

        final effectiveActionsMainAxisAlignment =
            dialogWidget.actionsMainAxisAlignment ??
            effectiveDialogTheme.actionsMainAxisAlignment ??
            MainAxisAlignment.end;

        final effectiveActionsVerticalDirection =
            dialogWidget.actionsVerticalDirection ??
            effectiveDialogTheme.actionsVerticalDirection ??
            (sm ? VerticalDirection.down : VerticalDirection.up);

        final effectiveTitleTextAlign =
            dialogWidget.titleTextAlign ??
            effectiveDialogTheme.titleTextAlign ??
            (sm ? TextAlign.start : TextAlign.center);

        final effectiveDescriptionTextAlign =
            dialogWidget.descriptionTextAlign ??
            effectiveDialogTheme.descriptionTextAlign ??
            (sm ? TextAlign.start : TextAlign.center);

        Widget? effectiveActions = dialogWidget.actions.isEmpty
            ? null
            : BoxyFlexible.align(
                crossAxisAlignment: CrossAxisAlignment.end,
                child: Flex(
                  direction: effectiveActionsAxis,
                  mainAxisSize: effectiveActionsMainAxisSize,
                  mainAxisAlignment: effectiveActionsMainAxisAlignment,
                  verticalDirection: effectiveActionsVerticalDirection,
                  spacing: effectiveActionsGap,
                  children: dialogWidget.actions,
                ),
              );

        if (!sm && effectiveExpandActionsWhenTiny && effectiveActions != null) {
          effectiveActions = ShadTheme(
            data: theme.copyWith(
              primaryButtonTheme: theme.primaryButtonTheme.copyWith(
                width: double.infinity,
              ),
              secondaryButtonTheme: theme.secondaryButtonTheme.copyWith(
                width: double.infinity,
              ),
              outlineButtonTheme: theme.outlineButtonTheme.copyWith(
                width: double.infinity,
              ),
              ghostButtonTheme: theme.ghostButtonTheme.copyWith(
                width: double.infinity,
              ),
              destructiveButtonTheme: theme.destructiveButtonTheme.copyWith(
                width: double.infinity,
              ),
            ),
            child: effectiveActions,
          );
        }

        final effectiveTitle = dialogWidget.title != null
            ? DefaultTextStyle(
                style: effectiveTitleStyle,
                textAlign: effectiveTitleTextAlign,
                child: dialogWidget.title!,
              )
            : null;

        final effectiveDescription = dialogWidget.description != null
            ? DefaultTextStyle(
                style: effectiveDescriptionStyle,
                textAlign: effectiveDescriptionTextAlign,
                child: dialogWidget.description!,
              )
            : null;

        final effectiveChild = dialogWidget.child != null
            ? DefaultTextStyle(
                style: effectiveDescriptionStyle,
                child: dialogWidget.child!,
              )
            : null;

        Widget widget = BoxyColumn(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: effectiveMainAxisAlignment,
          crossAxisAlignment: effectiveCrossAxisAlignment,
          children: [
            // Only show title if not scrollable or scrollable but not pinned
            if (effectiveTitle != null &&
                (!effectiveScrollable || !effectiveTitlePinned))
              effectiveTitle,
            // Only show description if not scrollable or scrollable but not
            // pinned
            if (effectiveDescription != null &&
                (!effectiveScrollable || !effectiveDescriptionPinned))
              effectiveDescription,
            if (effectiveChild != null) Flexible(child: effectiveChild),
            // Only show actions if not scrollable or scrollable but not
            // pinned
            if (effectiveActions != null &&
                (!effectiveScrollable || !effectiveActionsPinned))
              effectiveActions,
          ].separatedBy(SizedBox(height: effectiveGap)),
        );

        if (effectiveScrollable) {
          widget = BoxyColumn(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: effectiveMainAxisAlignment,
            crossAxisAlignment: effectiveCrossAxisAlignment,
            children: [
              // Pinned title
              if (effectiveTitle != null && effectiveTitlePinned)
                effectiveTitle,
              // Pinned description
              if (effectiveDescription != null && effectiveDescriptionPinned)
                effectiveDescription,
              Flexible(
                child: SingleChildScrollView(
                  padding: effectiveScrollPadding,
                  child: widget,
                ),
              ),
              // Pinned actions
              if (effectiveActions != null && effectiveActionsPinned)
                effectiveActions,
            ].separatedBy(SizedBox(height: effectiveGap)),
          );
        }

        widget = Stack(
          children: [
            Padding(
              padding: effectivePadding,
              child: widget,
            ),
            if (effectiveCloseIcon != null)
              effectiveCloseIcon.positionedWith(effectiveCloseIconPosition),
          ],
        );

        return DecoratedBox(
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            borderRadius: (!sm && effectiveRemoveBorderRadiusWhenTiny)
                ? null
                : effectiveRadius,
            border: effectiveBorder,
            boxShadow: effectiveShadows,
          ),
          child: widget,
        );
      },
    ),
  );

  // Keyboard insets, so the dialog shifts clear of the keyboard. The iOS
  // keyboard-dismiss animation transiently reports NEGATIVE viewInsets
  // (overscroll/bounce); Padding and SafeArea both assert non-negative,
  // so clamp before use (#42).
  final rawViewInsets = MediaQuery.viewInsetsOf(context);
  final effectiveViewInsets = EdgeInsets.only(
    left: math.max(0, rawViewInsets.left),
    top: math.max(0, rawViewInsets.top),
    right: math.max(0, rawViewInsets.right),
    bottom: math.max(0, rawViewInsets.bottom),
  );

  final result = Align(
    alignment: effectiveAlignment,
    child: Padding(
      padding: effectiveViewInsets,
      child: dialog,
    ),
  );

  // Mask the clamped viewInsets for the whole dialog subtree, with and
  // without SafeArea: SafeArea itself derives its padding from
  // padding/viewPadding (copyWith touches neither), but any descendant
  // that reads viewInsets must never see the negative transient (#42).
  return MediaQuery(
    data: MediaQuery.of(context).copyWith(viewInsets: effectiveViewInsets),
    child: effectiveUseSafeArea ? SafeArea(child: result) : result,
  );
}
