/// A short list of things to do with one object, raised from the bottom.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import 'sheet.dart';

/// One action of a [MinimalActionSheet].
@immutable
class MinimalActionSheetAction {
  /// An action in a [MinimalActionSheet].
  const MinimalActionSheetAction(
    this.label, {
    this.icon,
    this.onPressed,
    this.destructive = false,
  });

  /// What the action says.
  final Widget label;

  /// A glyph before the label.
  final Widget? icon;

  /// Null greys the action.
  final VoidCallback? onPressed;

  /// The action deletes or discards: its text takes the destructive colour.
  final bool destructive;
}

/// A short list of things to do with one object — a photo's Share, Save
/// and Delete; a message's Reply and Copy — raised from the bottom on a
/// phone: ONE card in the sheet's material holding an optional [title] and
/// [message], a row for each action (a glyph and the text, the destructive
/// one in the destructive colour) and, last, under a hairline like every row,
/// Cancel, centred in the muted text colour: the quiet way out, not a second card.
///
/// Each row is a cell of the card: its pressed overlay and focus ring take the
/// card's corners where it meets them and are square between rows. Raise it
/// with [showMinimalActionSheet], which closes the sheet before an action
/// runs. On a wide window an anchored `MinimalMenu` is the better answer.
///
/// ```dart
/// showMinimalActionSheet(context, title: const Text('Photo'), actions: [MinimalActionSheetAction(const Text('Share'), onPressed: share), MinimalActionSheetAction(const Text('Delete'), destructive: true, onPressed: delete)])
/// ```
class MinimalActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const MinimalActionSheet({
    super.key,
    required this.actions,
    this.title,
    this.message,
    this.onCancel,
    this.style,
  });

  /// The actions, top to bottom.
  final List<MinimalActionSheetAction> actions;

  /// What the actions act on.
  final Widget? title;

  /// A line under the title.
  final Widget? message;

  /// The Cancel row's action; null shows no Cancel.
  final VoidCallback? onCancel;

  /// The sheet's style, over `components.actionSheet` (itself over
  /// `components.bottomSheet` for the card): `fill`, `side` (or `edge`),
  /// `shape`, `borderRadius`, `corners`, `shadows` and `depth` the card
  /// (the rows' overlays follow its corners), `side` (or `edge`) also the
  /// rules between rows, and for each row (`disabled` when it has nothing
  /// to run) `padding` its space, `minimumSize`, `maximumSize` and
  /// `fixedSize` its height, `foreground` and `textStyle` the action's colour
  /// and type (a destructive action keeps the danger colour, Cancel the quiet
  /// one), `iconColor` and `iconSize` its glyph, and `tapTargetSize` its
  /// press target.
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
    final rows = <Widget>[
      if (header)
        Container(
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
        ),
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
      if (cancel != null)
        _Row(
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
        ),
    ];
    return MinimalBottomSheet.frame(
      t,
      floating: true,
      style: layered,
      child: Padding(
        padding: EdgeInsets.all(rim),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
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

  /// Cancel's register: centred in the muted text colour.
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

/// Raises a [MinimalActionSheet] over the app from the bottom, on a dimmed
/// page, with a Cancel row. An action's press closes the sheet first, then
/// runs; a tap on the scrim, a drag down, Escape or Cancel closes it with
/// nothing done, and focus goes back to the control that raised it. It
/// rises on a spring with no overshoot; the route is ui_core's
/// ([RawBottomSheetRoute]). On a wide window it stands centred at a
/// bottom sheet's width ([MinimalBottomSheet.widthCap]); a phone sees it
/// span the screen inside its margins. [style] dresses the sheet as
/// [MinimalActionSheet.style] does.
Future<void> showMinimalActionSheet(
  BuildContext context, {
  required List<MinimalActionSheetAction> actions,
  Widget? title,
  Widget? message,
  MinimalStyle? style,
}) {
  final t = context.minimalTheme;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<void>(
    RawBottomSheetRoute<void>(
      motion: const RawMotion.spring(
        dampingRatio: MinimalChromeMetrics.routeDamping,
        stiffness: MinimalChromeMetrics.sheetStiffness,
      ),
      barrierColor: t.overlay,
      barrierLabel: MinimalLocalizations.of(context).dismiss,
      semanticLabel: minimalSlotText(title),
      builder: (sheet, details) {
        void close() => Navigator.of(sheet).pop();
        return themes.wrap(
          Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: MinimalBottomSheet.widthCap(floating: true),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  MinimalChromeMetrics.sheetInset,
                  0,
                  MinimalChromeMetrics.sheetInset,
                  MinimalBottomSheet.bottomGap(sheet),
                ),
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
