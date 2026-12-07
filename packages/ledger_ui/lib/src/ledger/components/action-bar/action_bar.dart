import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/footer_band.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A page's commit strip: what is about to happen on the leading side (a
/// total in the engraved serif, over its line in the mono) and the page's one
/// action on the trailing side, the green button. Stood as a
/// `LedgerScreen(footer:)` it leaves the band's hairline and space to the
/// screen; anywhere else it stands its own band on the paper (a hairline over
/// it, the gutter at its sides, the device's inset under), and with
/// [floating] it is a card of the raised paper that keeps a body's edges.
/// Without a summary the action takes the whole width. At large text, or in a
/// space narrower than [stackBelow], the summary stacks over the action rather
/// than squeezing it. A busy action shows [busyLabel] and takes no press.
///
/// ```dart
/// LedgerActionBar(summary: Text('\$1,240.00'), detail: Text('Due Nov 1'), label: Text('Pay now'), onTap: pay)
/// ```
class LedgerActionBar extends StatelessWidget {
  /// A commit strip: what will happen, and the action that does it.
  const LedgerActionBar({
    this.label,
    this.summary,
    this.detail,
    this.summaryContent,
    this.action,
    this.onTap,
    this.icon,
    this.busy = false,
    this.busyLabel,
    this.floating = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         label != null || action != null,
         'An action bar needs the words of its act (label) or a composed act (action).',
       );

  /// The built-in action's text; null only where [action] composes the action.
  final Widget? label;

  /// The figure on the leading side (a total, a count), in the serif.
  final Widget? summary;

  /// The line under it, in the mono capitals.
  final Widget? detail;

  /// A composed summary in place of [summary] and [detail].
  final Widget? summaryContent;

  /// A composed action in place of the built-in button.
  final Widget? action;

  /// What the action does; null disables it.
  final VoidCallback? onTap;

  /// The built-in button's focus; null keeps one of its own. The caller
  /// disposes the node it gives.
  final FocusNode? focusNode;

  /// Whether the built-in button takes focus when it first appears.
  final bool autofocus;

  /// A glyph before the action's text.
  final Widget? icon;

  /// Whether the action is working: it shows [busyLabel] and takes no press.
  final bool busy;

  /// The action's text while it is busy.
  /// Null says `LedgerLocalizations.working` ("Working…" in English).
  final Widget? busyLabel;

  /// Whether it stands as a card of its own rather than a band.
  final bool floating;

  /// The space under which the summary stacks over the action.
  static const double stackBelow = 320;

  /// Its look, over `components.actionBar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(ledgerSlotProperty('summary', summary, defaultValue: null))
      ..add(ledgerSlotProperty('detail', detail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(ledgerSlotProperty('busyLabel', busyLabel, defaultValue: null))
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.actionBar], const {});
    final room = so.padding(Directionality.of(context));
    final summary = summaryContent ?? _summary(context, so);
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= _bigText ||
        MediaQuery.sizeOf(context).width < stackBelow;
    final button =
        action ??
        LedgerButton.filled(
          busy
              ? busyLabel ?? Text(LedgerLocalizations.of(context).working)
              : label ?? const Text(''),
          onPressed: busy ? null : onTap,
          icon: icon,
          focusNode: focusNode,
          autofocus: autofocus,
          expand: summary == null || stacked,
        );
    final row = summary == null
        ? so.bounded(button)
        : so.bounded(
            stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _gap,
                    children: [summary, button],
                  )
                : Row(
                    spacing: _gap,
                    children: [
                      Expanded(child: summary),
                      button,
                    ],
                  ),
          );
    if (LedgerFooterBand.around(context)) return row;
    final safePadding = MediaQuery.paddingOf(context);
    return LedgerBottomStand(
      child: floating
          ? DecoratedBox(
              decoration: so.paper(
                BoxDecoration(
                  color: t.surface,
                  borderRadius: ledgerStep(t, RawCorner.medium),
                  border: Border.all(color: t.border),
                  boxShadow: t.paperShadow,
                ),
              ),
              child: Padding(
                padding: room ?? const EdgeInsets.all(_card),
                child: row,
              ),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: so.backgroundColor ?? t.background,
                borderRadius: ledgerGivesCorners(so)
                    ? ledgerRadius(t, so, RawCorner.none)
                    : null,
                border: Border(
                  top: so.side ?? BorderSide(color: so.sideColor ?? t.hairline),
                ),
                boxShadow: so.lift(null),
              ),
              child: Padding(
                // A room the style gives still clears the home indicator.
                padding:
                    room?.add(EdgeInsets.only(bottom: safePadding.bottom)) ??
                    EdgeInsets.fromLTRB(
                      LedgerChromeMetrics.gutter,
                      LedgerChromeMetrics.footerTop,
                      LedgerChromeMetrics.gutter,
                      math.max(
                        LedgerChromeMetrics.footerFoot,
                        safePadding.bottom,
                      ),
                    ),
                child: row,
              ),
            ),
    );
  }

  Widget? _summary(BuildContext context, RawStyleOf so) {
    final t = context.ledgerTheme;
    final figure = summary;
    final line = detail;
    if (figure == null && line == null) return null;
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (figure != null)
            ledgerText(
              figure,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: so.textStyleOver(t.figureSmall.colored(t.textPrimary)),
            ),
          if (line != null)
            ledgerText(
              line,
              upper: true,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.meta.colored(t.textTertiary),
            ),
        ],
      ),
    );
  }

  // The summary and the act
  // 16 apart, a floating card padded 16, the text scale at which it stacks.
  static const double _gap = 16;
  static const double _card = 16;
  static const double _bigText = 1.3;
}
