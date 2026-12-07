/// Frosted's cards: the pearl credit card with its orbits, glow and frost,
/// the debit card, a card's number for the person alone, a goal's card and
/// row, the new-goal card, and the mosaic of tinted panes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../localizations.dart';
import '../../parts/css_gradient.dart';
import '../../parts/ellipse.dart';
import '../../parts/face.dart';
import '../../theme.dart';
import '../meters/meters.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

// The geometry the CSS names in place; its whites, the debit card's blue and
// the frost are the theme's sheens (FrostedSheens), so the dark appearance has
// its own.
// metric: the card's specular band at 46% between nothing at 32 and 60%,
// 118deg (`.kcard`); the debit card's at 46% between 30 and 62%; a wide
// pane's at 50% between 34 and 66%, 122deg.
const List<double> _paneSpecularStops = [0.34, 0.5, 0.66];
const double _paneSpecularAngle = 122;
// metric: the pearl's base runs at 135deg, its rim and glow at 120deg.

// The reflection a lit card's face catches, at full light, and where it
// crosses the face.
// How much of the pearl's milk a full clearing (focus) takes away, so more
// of what is behind the card shows through; a resting pointer takes less.
// metric: the blush inside the rings, 90% x 120% at the top end corner,
// gone at 60% (`.kcard` radial).
// metric: the frost's streaks one px wide every 23 at 118deg; its haze at
// the centre, 70% x 90%; its wash at 160deg, stops at 0, 55% and 100%; its
// inner glow 32 in (`.frost`).
// metric: the orbits' SVG: a 360 box, rings at 66/104/142/179 round its
// centre, stroke 1 of 8D96EB to E592B6 to 6FBFDC along (40,40)-(320,320),
// at .42/.34/.26/.18 (`.kcard-orbits`).
// metric: the glow stands at .7 (`.kc-glow`).
// metric: a pane's haze at its top start corner, 120% x 70%, gone at 70%
// (`.cell` radial); its share and its meta in the hue's quiet and note inks.
const double _paneHazeEnd = 0.7;

/// The pane head's line: 12 point words on a 15 line.
const double _paneHeadLine = 15;
// metric: the new-goal card's inset ring is the CSS's 1.5 drawn 1
// (`.new-goal`).
// metric: the sheet form's gap between the number's well and its facts
// (`.sheet-b--form`).
// metric: the facts' columns, 1 : 1 : 1.6 (`.cnum-3`).
// metric: the width a card lays itself across when its parent sets none.
// metric: from 600 up a card is at most as wide as on the source's desktop
// Home (`.kc` 464 at 1440 less its 28 each side), rather than drawn across
// a page.

// The narrowest the credit card's face lays its words out in: a phone's
// card (390 less its gutters). On the desktop's 300 stage the face is drawn
// at this size and its picture scaled down.

/// A single line of words that clips instead of wrapping: a [Text] set in
/// [style], any other widget as given.
Widget _lineOf(BuildContext context, Widget words, TextStyle style) =>
    frostedText(
      context,
      words,
      style,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.clip,
    );

/// A single line of words that clips instead of wrapping.
Widget _line(String text, TextStyle style, {TextAlign? align}) => Text(
  text,
  style: style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.clip,
  textAlign: align,
);

/// A CSS specular band: nothing, [color], nothing at [stops], at [angle].
LinearGradient _band(Color color, List<double> stops, double angle) =>
    LinearGradient(
      colors: [color.withValues(alpha: 0), color, color.withValues(alpha: 0)],
      stops: stops,
      transform: FrostedCssAngle(angle),
    );

/// A CSS radial of [color] fading to nothing at [end], [rx] x [ry] of the
/// box round ([cx], [cy]).
RadialGradient _radial(
  Color color, {
  required double rx,
  required double ry,
  required double cx,
  required double cy,
  required double end,
}) {
  final ellipse = FrostedEllipse(rx: rx, ry: ry, cx: cx, cy: cy);
  return RadialGradient(
    center: ellipse.center,
    radius: 1,
    colors: [color, color.withValues(alpha: 0)],
    stops: [0, end],
    transform: ellipse,
  );
}

// ---------------------------------------------------------------------------
// The pearl credit card
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The debit card, the card number
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Goals
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The spend mosaic
// ---------------------------------------------------------------------------

/// What a [FrostedPane] is in the mosaic.
enum FrostedPaneVariant {
  /// The band across the top: the rent, its figure 40 over its ticket, the due
  /// line on its base.
  wide,

  /// A column's first pane: its figure 28 over a meter.
  featured,

  /// A pane under another: its figure 20 over a meter.
  regular,

  /// A pane in the block of four: its figure 16 over a 3 tall meter, its share
  /// hidden on a phone and on the desktop its percent alone (`head(cid,
  /// full=False)`: "72%").
  small,
}

/// One pane of tinted glass in a budget mosaic: the category's name and its
/// share of budget on one line, the figure under them in the text colour, and on its base
/// a meter with a note under it (or the rent's due line). A link to the
/// category when [onPressed].
///
/// ```dart
/// FrostedPane(name: Text('Groceries'), hue: t.hues.orchid, spent: 412.36, budget: 450, variant: FrostedPaneVariant.featured, meta: Text('8% less than Sep'), onPressed: open)
/// ```
class FrostedPane extends StatelessWidget {
  /// Creates a [FrostedPane].
  const FrostedPane({
    required this.name,
    required this.hue,
    required this.spent,
    required this.budget,
    this.variant = FrostedPaneVariant.regular,
    this.meta,
    this.alert,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : ticket = null,
       paid = null,
       nextDue = null;

  /// The rent band: its one payment as a [ticket] (a FrostedTicket) beside
  /// the figure, and the month between two due days on its base.
  const FrostedPane.rent({
    required this.name,
    required this.hue,
    required this.spent,
    required this.budget,
    required this.ticket,
    required this.paid,
    required this.nextDue,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : variant = FrostedPaneVariant.wide,
       meta = null,
       alert = null;

  /// The category's name.
  final Widget name;

  /// The category's hue.
  final FrostedHue hue;

  /// What was spent.
  final num spent;

  /// The category's budget.
  final num budget;

  /// What the pane is in the mosaic.
  final FrostedPaneVariant variant;

  /// The note on the base ("8% less than Sep").
  final Widget? meta;

  /// The alert on the base, in bold ("Over by $36.40"); over [meta].
  final Widget? alert;

  /// Opens the category; null makes the pane inert.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The rent's ticket, beside its figure.
  final Widget? ticket;

  /// The text under the rent's first due dot.
  final Widget? paid;

  /// The text under the rent's second due dot.
  final Widget? nextDue;

  /// The pane's share of the whole it is laid by.
  double get weight => math.max(0, spent.toDouble());

  /// The pane's padding (10, 12 on the desktop; a small pane 8, 10 by 12),
  /// also the least a slot of the mosaic gives it: a pane is never smaller
  /// than its padding.
  EdgeInsets _inset(bool wide) => variant == FrostedPaneVariant.small
      ? wide
            ? FrostedChromeMetrics.paneSmallInsetWide
            : const EdgeInsets.all(FrostedChromeMetrics.paneSmallInset)
      : EdgeInsets.all(
          wide
              ? FrostedChromeMetrics.paneInsetWide
              : FrostedChromeMetrics.paneInset,
        );

  /// This part's style, over the theme's `components.pane`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.pane],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    final small = variant == FrostedPaneVariant.small;
    final over = spent > budget;
    final pct = budget > 0 ? FrostedFormat.percent(spent, budget) : 0;
    final share = FrostedLocalizations.of(context).partOf(
      RawWidgetsLocalizations.of(context).formatPercent(pct / 100),
      FrostedFormat.money(budget, cents: budget % 1 != 0),
    );
    final floorNote = alert ?? meta;
    final words = [
      ?frostedPlainText(name),
      FrostedFormat.money(spent),
      share,
      ?frostedPlainText(floorNote),
      ?frostedPlainText(paid),
      ?frostedPlainText(nextDue),
    ].join(', ');
    final inset = _inset(wide);
    final line = t.textTheme.labelSmall.line(_paneHeadLine).c(hue.foreground);
    // The name and the share each keep their width (`white-space: nowrap`),
    // spread between the ends; a head wider than the pane runs past its end
    // under the face's clip (`overflow: hidden`), never shrinking a word and
    // never a layout error: the row is laid unbounded, at least the width.
    Widget headOf(double? width) {
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: FrostedSpacing.s8,
        children: [
          _lineOf(context, name, line),
          if (!small || wide) _line(small ? '$pct%' : share, line.c(hue.quiet)),
        ],
      );
      if (width == null) return row;
      return SizedBox(
        height: MediaQuery.textScalerOf(context).scale(_paneHeadLine),
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minWidth: width,
          maxWidth: double.infinity,
          child: row,
        ),
      );
    }

    final rentMoney = variant == FrostedPaneVariant.wide
        ? FrostedMoney(
            spent,
            size: FrostedMoneySize.regular,
            color: t.colorScheme.textPrimary,
          )
        : null;
    final Widget figure;
    switch (variant) {
      case FrostedPaneVariant.wide:
        final money = rentMoney!;
        figure = wide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FrostedChromeMetrics.rentGap,
                children: [
                  Flexible(child: money),
                  if (ticket != null)
                    SizedBox(
                      width: FrostedChromeMetrics.rentTicketWide,
                      child: ticket,
                    ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: FrostedChromeMetrics.rentGap,
                children: [money, ?ticket],
              );
      case FrostedPaneVariant.featured:
        figure = FrostedMoney(
          spent,
          size: FrostedMoneySize.small,
          color: t.colorScheme.textPrimary,
        );
      case FrostedPaneVariant.regular:
        figure = FrostedAmount(
          spent,
          signed: false,
          size: FrostedAmountSize.large,
          // `.cell-amt`: the stat face at -.015em.
          style: t.textTheme.stat.tracked(-0.015),
          color: t.colorScheme.textPrimary,
          textAlign: TextAlign.start,
        );
      case FrostedPaneVariant.small:
        figure = FrostedAmount(
          spent,
          signed: false,
          size: FrostedAmountSize.large,
          // A small pane's figure: the stat face at 16, -.015em.
          style: t.textTheme.stat.at(16).line(16 * 1.1).tracked(-0.015),
          color: t.colorScheme.textPrimary,
          textAlign: TextAlign.start,
        );
    }
    final Widget floor;
    if (variant == FrostedPaneVariant.wide) {
      floor = FrostedDueLine(
        hue: hue,
        start: paid ?? const Text(''),
        end: nextDue ?? const Text(''),
        color: hue.foreground,
      );
    } else {
      floor = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: small ? 0 : FrostedChromeMetrics.paneFooterGap,
        children: [
          FrostedMeter(
            over
                ? (spent > 0 ? budget / spent : 0)
                : (budget > 0 ? spent / budget : 0),
            hue: hue,
            over: over,
            size: small ? FrostedMeterSize.small : FrostedMeterSize.regular,
          ),
          if (!small && floorNote != null)
            _lineOf(
              context,
              floorNote,
              alert != null
                  ? t.textTheme.labelSmall.semibold.line(15.6).c(hue.foreground)
                  : t.textTheme.labelSmall.line(15.6).c(hue.note),
            ),
        ],
      );
    }
    final gap = small
        ? FrostedChromeMetrics.paneSmallGap
        : FrostedChromeMetrics.paneGap;
    final radius = FrostedBreakpoints.innerRadius(context);
    final face = FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(radius),
      color: hue.tint,
      gradients: [
        _radial(
          t.sheens.paneHaze,
          rx: 1.2,
          ry: 0.7,
          cx: 0,
          cy: 0,
          end: _paneHazeEnd,
        ),
        if (variant == FrostedPaneVariant.wide)
          _band(t.sheens.paneSpecular, _paneSpecularStops, _paneSpecularAngle),
      ],
      ring: hue.edge,
      padding: inset,
      clipChild: true,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: hue.foreground),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // The head and figure at the top, the floor at the bottom; in a
            // slot too short for them the column runs past the floor and
            // the face clips it (the source's `overflow: hidden`), never
            // throwing.
            final head = headOf(
              constraints.hasBoundedWidth ? constraints.maxWidth : null,
            );
            // The rent band on the desktop: `.rent-mid { flex: 1;
            // flex-direction: row; align-items: center }` fills the pane
            // between the head and the floor, the figure at its top start
            // (`.rent-mid .money { align-self: flex-start }`) and the ticket
            // at its end, centred down it.
            if (rentMoney != null &&
                wide &&
                ticket != null &&
                constraints.hasBoundedWidth &&
                constraints.hasBoundedHeight) {
              return SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: CustomMultiChildLayout(
                  delegate: _RentBand(
                    gap: gap,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                  children: [
                    LayoutId(id: _RentPart.head, child: head),
                    LayoutId(id: _RentPart.money, child: rentMoney),
                    LayoutId(id: _RentPart.ticket, child: ticket!),
                    LayoutId(id: _RentPart.floor, child: floor),
                  ],
                ),
              );
            }
            final body = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: gap,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: gap,
                  children: [head, figure],
                ),
                floor,
              ],
            );
            if (!constraints.hasBoundedHeight) return body;
            return OverflowBox(
              alignment: AlignmentDirectional.topStart,
              minHeight: constraints.maxHeight,
              maxHeight: double.infinity,
              child: body,
            );
          },
        ),
      ),
    );
    if (onPressed == null) {
      return Semantics(label: words, excludeSemantics: true, child: face);
    }
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: words,
      role: FrostedPressRole.link,
      radius: radius,
      child: face,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('name', name))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(DiagnosticsProperty<num>('spent', spent))
      ..add(DiagnosticsProperty<num>('budget', budget))
      ..add(EnumProperty<FrostedPaneVariant>('variant', variant))
      ..add(DiagnosticsProperty<Widget>('meta', meta))
      ..add(DiagnosticsProperty<Widget>('alert', alert))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Widget>('paid', paid))
      ..add(DiagnosticsProperty<Widget>('nextDue', nextDue));
  }
}

enum _RentPart { head, money, ticket, floor }

/// The rent band's parts on the desktop: the head at the top and the base
/// at the bottom, [gap] from what lies between them; there the figure at
/// the start of the top and the ticket, 340 wide, at the end, centred down
/// the space (or at its top when the space is shorter than the ticket).
class _RentBand extends MultiChildLayoutDelegate {
  _RentBand({required this.gap, required this.rtl});

  final double gap;
  final bool rtl;

  @override
  void performLayout(Size size) {
    final w = size.width;
    final head = layoutChild(_RentPart.head, BoxConstraints(maxWidth: w));
    final floor = layoutChild(
      _RentPart.floor,
      BoxConstraints.tightFor(width: w),
    );
    final ticketWidth = math.min(FrostedChromeMetrics.rentTicketWide, w);
    final ticket = layoutChild(
      _RentPart.ticket,
      BoxConstraints.tightFor(width: ticketWidth),
    );
    final money = layoutChild(
      _RentPart.money,
      BoxConstraints(
        maxWidth: math.max(0, w - ticketWidth - FrostedChromeMetrics.rentGap),
      ),
    );
    final top = head.height + gap;
    final room = size.height - floor.height - gap - top;
    double x(double width, {required bool end}) => end != rtl ? w - width : 0;
    positionChild(_RentPart.head, Offset(x(head.width, end: false), 0));
    positionChild(_RentPart.money, Offset(x(money.width, end: false), top));
    positionChild(
      _RentPart.ticket,
      Offset(
        x(ticket.width, end: true),
        top + math.max(0, (room - ticket.height) / 2),
      ),
    );
    positionChild(_RentPart.floor, Offset(0, size.height - floor.height));
  }

  @override
  bool shouldRelayout(_RentBand oldDelegate) =>
      oldDelegate.gap != gap || oldDelegate.rtl != rtl;
}
