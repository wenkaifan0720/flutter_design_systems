/// A list of actions that opens from the bottom.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/field_room.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import 'sheet.dart';

/// An action in a [MinimalActionSheet].
@immutable
class MinimalActionSheetAction {
  /// An action labelled [label].
  const MinimalActionSheetAction(
    this.label, {
    this.icon,
    this.onPressed,
    this.destructive = false,
  });

  /// The label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it deletes or discards something: its text is red.
  final bool destructive;
}

/// A list of actions for one thing, such as a photo, with a cancel button last.
/// Open it with [showMinimalActionSheet]. On a wide window, use a
/// `MinimalMenu`.
///
/// ```dart
/// showMinimalActionSheet(context, title: const Text('Photo'), actions: [MinimalActionSheetAction(const Text('Share'), onPressed: share), MinimalActionSheetAction(const Text('Delete'), destructive: true, onPressed: delete)])
/// ```
class MinimalActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const MinimalActionSheet({
    super.key,
    required this.actions,
    this.title,
    this.message,
    this.onCancel,
    this.style,
  });

  /// The actions.
  final List<MinimalActionSheetAction> actions;

  /// What the actions are for.
  final Widget? title;

  /// A second line under [title].
  final Widget? message;

  /// Called by the cancel button; null leaves the button out.
  final VoidCallback? onCancel;

  /// Its style, over [MinimalComponentThemes.actionSheet] and
  /// [MinimalComponentThemes.bottomSheet]. The padding, the size, the text and
  /// the icon are those of each action, the rest is the card's; `side` is also
  /// the line between two actions.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final layered = minimalLayered([style, t.components.actionSheet]);
    final so = RawStyleOf([style, t.components.actionSheet], const {});
    final shape = MinimalBottomSheet.shapeOf(t, floating: true, style: layered);
    // The rows stand inside the card's rim, so a row's corners are the
    // card's moved in by it: concentric.
    final rim = so.side?.width ?? t.borderWidth;
    final title = this.title;
    final message = this.message;
    final header = title != null || message != null;
    final cancel = onCancel;
    final count = actions.length + (header ? 1 : 0) + (cancel != null ? 1 : 0);
    final modal = ModalRoute.of(context) is RawBottomSheetRoute<void>;
    final firstEnabled = actions.indexWhere(
      (action) => action.onPressed != null,
    );
    final Widget? top = !header
        ? null
        : Container(
            padding: const EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s16,
              vertical: MinimalSpacing.s12,
            ),
            decoration: BoxDecoration(border: Border(bottom: so.rule(t.rule))),
            child: Column(
              children: [
                if (title != null)
                  minimalText(
                    title,
                    textAlign: TextAlign.center,
                    style: t.bodySmall.medium.c(t.foreground),
                  ),
                if (message != null)
                  minimalText(
                    message,
                    textAlign: TextAlign.center,
                    style: t.bodySmall.c(t.mutedForeground),
                  ),
              ],
            ),
          );
    final rows = <Widget>[
      for (var i = 0; i < actions.length; i++)
        _Row(
          action: actions[i],
          style: layered,
          autofocus: modal && firstEnabled == i,
          shape: minimalCell(
            shape,
            index: i + (header ? 1 : 0),
            count: count,
            inset: rim,
            axis: Axis.vertical,
          ),
          last: i == actions.length - 1 && cancel == null,
        ),
    ];
    final Widget? bottom = cancel == null
        ? null
        : _Row(
            action: MinimalActionSheetAction(
              Text(MinimalLocalizations.of(context).cancel),
              onPressed: cancel,
            ),
            style: layered,
            shape: minimalCell(
              shape,
              index: count - 1,
              count: count,
              inset: rim,
              axis: Axis.vertical,
            ),
            last: true,
            quiet: true,
            autofocus: modal && firstEnabled == -1,
          );
    return MinimalBottomSheet.frame(
      t,
      floating: true,
      style: layered,
      child: Padding(
        padding: EdgeInsets.all(rim),
        // More actions than fit scroll between the title and Cancel.
        child: RawScrollingBody(
          minChildHeight: minimalFieldRoom(context),
          top: top,
          bottom: bottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalActionSheetAction>('actions', actions))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.action,
    required this.shape,
    required this.last,
    this.quiet = false,
    required this.autofocus,
    required this.style,
  });

  final MinimalActionSheetAction action;
  final MinimalStyle? style;
  final OutlinedBorder shape;
  final bool last;
  final bool autofocus;

  /// Whether it is the cancel button: in the middle, in grey.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style],
      {if (action.onPressed == null) WidgetState.disabled},
    );
    final ink = action.destructive
        ? t.destructiveText
        : (quiet ? t.mutedForeground : so.foregroundColor ?? t.foreground);
    final icon = action.icon;
    return MinimalPressable(
      onPressed: action.onPressed,
      autofocus: autofocus,
      enabled: action.onPressed != null,
      shape: shape,
      style: so.pressStyle,
      focusInside: true,
      child: Container(
        constraints: so.boxConstraints(
          BoxConstraints(minHeight: t.density.height(48)),
        ),
        padding:
            so.paddingIn(context) ??
            const EdgeInsets.symmetric(horizontal: MinimalSpacing.s16),
        // Painted over the row's foot: the action is centred on the whole
        // row, the rule's pixel with it.
        foregroundDecoration: last
            ? null
            : BoxDecoration(border: Border(bottom: so.rule(t.rule))),
        child: Row(
          mainAxisAlignment: icon == null
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            if (icon != null) ...[
              minimalGlyph(
                icon,
                size: so.iconSize ?? MinimalIconSize.i18,
                color: so.iconColor ?? ink,
              ),
              const SizedBox.square(
                dimension: MinimalChromeMetrics.rowIconGap + 2,
              ),
            ],
            Flexible(
              child: minimalCapLabel(
                minimalText(action.label, style: so.text(t.body, ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens a [MinimalActionSheet] with a cancel button. Pressing an action closes
/// the sheet first and then calls the action.
///
/// In a window at least [dialogFrom] wide it stands in the middle; null keeps
/// it at the bottom.
Future<void> showMinimalActionSheet(
  BuildContext context, {
  required List<MinimalActionSheetAction> actions,
  Widget? title,
  Widget? message,
  MinimalStyle? style,
  double? dialogFrom = 600,
}) {
  final t = context.minimalTheme;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<void>(
    RawBottomSheetRoute<void>(
      // No wider than what it shows: a press beside it is one on the page.
      constraints: const BoxConstraints(),
      dialogFrom: dialogFrom,
      motion: const RawMotion.spring(
        dampingRatio: MinimalChromeMetrics.routeDamping,
        stiffness: MinimalChromeMetrics.sheetStiffness,
      ),
      barrierColor: t.overlay,
      barrierLabel: MinimalLocalizations.of(context).dismiss,
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      semanticLabel: minimalSlotText(title),
      builder: (sheet, details) {
        void close() => Navigator.of(sheet).pop();
        return themes.wrap(
          ConstrainedBox(
            constraints: MinimalBottomSheet.widthCap(
              floating: !details.isDialog,
            ),
            child: Padding(
              // Round a dialog the route leaves the room.
              padding: details.isDialog
                  ? EdgeInsets.zero
                  : EdgeInsets.fromLTRB(
                      MinimalChromeMetrics.sheetInset,
                      0,
                      MinimalChromeMetrics.sheetInset,
                      // Its rows run to the card's edge: it stands clear of
                      // a phone's home bar.
                      math.max(
                        MinimalChromeMetrics.sheetInset,
                        MediaQuery.paddingOf(sheet).bottom,
                      ),
                    ),
              // The actions hand a drag at their top to the sheet.
              child: PrimaryScrollController(
                controller: details.scrollController,
                automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
                child: MinimalActionSheet(
                  title: title,
                  message: message,
                  onCancel: close,
                  style: style,
                  actions: [
                    for (final a in actions)
                      MinimalActionSheetAction(
                        a.label,
                        icon: a.icon,
                        destructive: a.destructive,
                        onPressed: a.onPressed == null
                            ? null
                            : () {
                                close();
                                a.onPressed!();
                              },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
