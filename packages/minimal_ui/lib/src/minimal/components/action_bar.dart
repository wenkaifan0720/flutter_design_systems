import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';

/// A page's persistent commit strip: a summary of what is about to happen
/// on the leading side (a total, a count, the one line that matters) and
/// the primary action on the trailing side. In `MinimalScaffold(footer:)` leave
/// [floating] false — the screen owns the background, the hairline and the
/// insets; `floating: true` stands it on its own bordered card for a body
/// that keeps its edges.
///
/// Without a summary the action takes the whole width. At large text
/// scales, or narrower than [stackBelow], the summary stacks over the
/// action rather than squeezing it.
///
/// ```dart
/// MinimalActionBar(summary: Text('3 of 5 kept'), detail: Text('Two to go'), label: Text('Log all'), onPressed: logAll)
/// ```
class MinimalActionBar extends StatelessWidget {
  /// A bar holding the page's one action, [label].
  const MinimalActionBar({
    super.key,
    this.label,
    this.summary,
    this.detail,
    this.summaryContent,
    this.action,
    this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.floating = false,
    this.style,
  }) : assert(action != null || label != null);

  /// What the action says; null with [action].
  final Widget? label;

  /// The summary's figure — a total, a count, a time — printed in the mono
  /// [MinimalThemeData.figure].
  final Widget? summary;

  /// The quiet prose line under the [summary].
  final Widget? detail;

  /// A composed summary in place of [summary] and [detail].
  final Widget? summaryContent;

  /// A composed action in place of the built-in button.
  final Widget? action;

  /// Runs the action; null disables it.
  final VoidCallback? onPressed;

  /// Busy state for the built-in button; a custom action owns its state.
  final bool busy;

  /// Set while the action runs: the button says it, with a spinner, and takes
  /// no presses.
  final Widget? busyLabel;

  /// Whether it stands on its own bordered card over the body, rather than on
  /// the screen's footer band.
  final bool floating;

  /// The bar's style, over `components.actionBar` (`disabled` when the
  /// built-in action has nothing to run): `fill` its surface, `side` (or
  /// `edge`) its border, `shape`, `borderRadius` and `corners` its outline,
  /// `shadows` and `depth` a lift, `padding` its space, `minimumSize`,
  /// `maximumSize` and `fixedSize` its size, and `foreground` and
  /// `textStyle` the summary's figure. Floating, they restyle its card; on
  /// the footer band they draw a band of its own only when given. It draws
  /// no glyph of its own: `iconColor` and `iconSize` do not apply (the
  /// button reads `components.button`).
  final MinimalStyle? style;

  /// The width under which the summary stacks over the action.
  static const double stackBelow = 320;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.actionBar],
      {if (action == null && onPressed == null) WidgetState.disabled},
    );
    final summaryWidget =
        summaryContent ??
        (summary == null
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  minimalText(
                    summary!,
                    style: so.textStyle == null && so.foregroundColor == null
                        ? t.figure
                        : so.text(
                            t.figure,
                            so.foregroundColor ??
                                t.figure.color ??
                                t.foreground,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (detail != null)
                    minimalText(
                      detail!,
                      style: t.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ));
    final button =
        action ??
        // A busy button is its own live region: its spinner and words are
        // announced as they change.
        MinimalButton(
          size: MinimalButtonSize.large,
          expand: summaryWidget == null,
          busy: busy,
          onPressed: onPressed,
          child: busy
              ? busyLabel ?? Text(MinimalLocalizations.of(context).working)
              : label!,
        );
    final body = LayoutBuilder(
      builder: (context, constraints) {
        if (summaryWidget == null) return button;
        if (MediaQuery.textScalerOf(context).scale(1) >
                MinimalChromeMetrics.actionBarStackScale ||
            constraints.maxWidth < stackBelow) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              summaryWidget,
              const SizedBox.square(dimension: MinimalSpacing.s12),
              button,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: summaryWidget),
            const SizedBox.square(dimension: MinimalSpacing.s12),
            button,
          ],
        );
      },
    );
    if (!floating) {
      final fill = so.backgroundColor;
      final lift = so.lift(t, null);
      final rim = so.borderSide(null, t.hairline);
      final room = so.paddingIn(context);
      if (fill == null &&
          lift == null &&
          rim == BorderSide.none &&
          room == null &&
          !so.shaped) {
        return so.sized(body);
      }
      return Container(
        padding: room,
        decoration: minimalFrame(
          so.outline(t, RawCorner.none),
          fill: fill,
          side: rim,
          shadows: lift,
        ),
        constraints: so.boxConstraints(),
        child: body,
      );
    }
    return Container(
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(
            horizontal: MinimalSpacing.s12,
            vertical: MinimalChromeMetrics.actionBarPad,
          ),
      decoration: minimalFrame(
        so.outlineOr(t, RawCorner.medium, t.shapes.medium),
        fill: so.backgroundColor ?? t.card,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
        shadows: so.lift(t, t.shadowMd),
      ),
      constraints: so.boxConstraints(
        const BoxConstraints(
          minHeight:
              MinimalChromeMetrics.controlLg +
              2 * MinimalChromeMetrics.actionBarPad,
        ),
      ),
      child: body,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: ''))
      ..add(DiagnosticsProperty<Widget>('summary', summary, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        DiagnosticsProperty<Widget>('busyLabel', busyLabel, defaultValue: null),
      )
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
