import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawChartBounds, RawGauge;

import '../../format.dart';
import '../../parts/engraving.dart';
import '../../parts/whole_pixel.dart';
import '../../theme.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// How a [LedgerGauge] is coloured: the [ink] (money spent) or the [accent]
/// (money saved toward a goal).
enum LedgerGaugeTone {
  /// The text colour: money spent.
  ink,

  /// The accent: money saved toward a goal.
  accent,
}

/// The hatched gauge (`art.gauge`), drawn on its 300 by 16 grid scaled to
/// its width: a faint frame to the budget, the part spent hatched and
/// edged in its text colour to its mark, past the budget vermilion on its overlay;
/// the budget's [tick] across it; the month's [pace] as a green line on
/// the paper. [budgetAt] places the budget along it (a category's stands
/// at 250 of 300, space left for going over). Its [paceLabel] stands over
/// the pace's line, its [startLabel] and [endLabel] under its ends, its
/// [budgetLabel] under the budget. Spending past its end stops at its
/// end, clipped to its box as Ledger's svg is. In right to left it runs
/// from the right, its labels mirrored with it. Read as its label and the
/// share spent.
///
/// ```dart
/// LedgerGauge(ratio: 2486.12 / 2700, pace: 28 / 31, tick: false, paceLabel: Text('Pace · day 28'), startLabel: Text('\$0'), endLabel: Text('\$2,700'))
/// ```
class LedgerGauge extends StatelessWidget {
  /// A gauge filled to [ratio], read as [semanticLabel].
  const LedgerGauge({
    required this.ratio,
    this.pace,
    this.budgetAt = 1,
    this.tick = true,
    this.tone = LedgerGaugeTone.ink,
    this.paceLabel,
    this.startLabel,
    this.endLabel,
    this.budgetLabel,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(ratio >= 0);

  /// Spent over budget (or saved over target): 1 is the budget.
  final double ratio;

  /// The share of the month gone, its line on the gauge.
  final double? pace;

  /// Where the budget stands along the gauge, a share of its width.
  final double budgetAt;

  /// Whether the budget's tick stands across the gauge.
  final bool tick;

  /// How the part spent or saved is coloured.
  final LedgerGaugeTone tone;

  /// Text over the pace's line (Today).
  final Widget? paceLabel;

  /// Text under the gauge's start.
  final Widget? startLabel;

  /// Text under the gauge's end.
  final Widget? endLabel;

  /// Text under the budget's tick.
  final Widget? budgetLabel;

  /// What a screen reader says the gauge is, before the share.
  /// Null says `LedgerLocalizations.spent` ("Spent" in English).
  final String? semanticLabel;

  static const double _w = 300;
  static const double _h = 16;

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('ratio', ratio))
      ..add(DoubleProperty('pace', pace, defaultValue: null))
      ..add(DoubleProperty('budgetAt', budgetAt))
      ..add(FlagProperty('tick', value: tick, ifTrue: 'tick'))
      ..add(EnumProperty<LedgerGaugeTone>('tone', tone))
      ..add(ledgerSlotProperty('paceLabel', paceLabel, defaultValue: null))
      ..add(ledgerSlotProperty('startLabel', startLabel, defaultValue: null))
      ..add(ledgerSlotProperty('endLabel', endLabel, defaultValue: null))
      ..add(ledgerSlotProperty('budgetLabel', budgetLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final line = t.meta.sized(11).line(16).tracked(0);
    final percent = LedgerFormat.percent(ratio * 100, 100);
    // It runs from the reading start, as the words around it do: mirrored
    // in right to left, its labels with it.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // ui_core's gauge: one node, its label and the share spent; the bar's end
    // stands at the budget over [budgetAt].
    return RawGauge(
      value: ratio,
      max: budgetAt > 0 ? 1 / budgetAt : 1,
      semanticLabel: semanticLabel ?? LedgerLocalizations.of(context).spent,
      semanticValue: '$percent%',
      builder: (context, gauge) => RawChartBounds(
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final at = budgetAt * w;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (paceLabel != null && pace != null) ...[
                  _LabelRow(
                    mirrored: rtl,
                    marks: [
                      // `.gauge-pace span`: ending 6 short of the pace line.
                      (
                        x: pace! * at,
                        shift: -1.0,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: LedgerSpacing.s6,
                          ),
                          child: ledgerText(
                            paceLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: line.medium.colored(t.pace),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: LedgerSpacing.s2),
                ],
                LedgerWholeAspect(
                  aspectRatio: _w / _h,
                  child: Transform.flip(
                    flipX: rtl,
                    child: CustomPaint(painter: _GaugePainter(this, t)),
                  ),
                ),
                if (startLabel != null ||
                    endLabel != null ||
                    budgetLabel != null) ...[
                  const SizedBox(height: LedgerSpacing.s6),
                  _LabelRow(
                    mirrored: rtl,
                    marks: [
                      if (startLabel case final s?)
                        (
                          x: 0.0,
                          shift: 0.0,
                          child: ledgerText(
                            s,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: line.colored(t.textTertiary),
                          ),
                        ),
                      if (budgetLabel case final b?)
                        (
                          x: at,
                          shift: -.5,
                          child: ledgerText(
                            b,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: line.colored(t.textPrimary),
                          ),
                        ),
                      if (endLabel case final e?)
                        (
                          x: w,
                          shift: -1.0,
                          child: ledgerText(
                            e,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: line.colored(t.textTertiary),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

typedef _Mark = ({double x, double shift, Widget child});

class _LabelRow extends StatelessWidget {
  const _LabelRow({required this.marks, required this.mirrored});

  final List<_Mark> marks;

  /// Whether each mark stands as far from the right as [_Mark.x] says from
  /// the left (right to left).
  final bool mirrored;

  // The label's 16 line, grown with the reader's text size.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(16),
    child: CustomMultiChildLayout(
      delegate: _RowLayout(marks, mirrored: mirrored),
      children: [
        for (var i = 0; i < marks.length; i++)
          LayoutId(id: i, child: marks[i].child),
      ],
    ),
  );
}

class _RowLayout extends MultiChildLayoutDelegate {
  _RowLayout(this.marks, {required this.mirrored});

  final List<_Mark> marks;
  final bool mirrored;

  @override
  void performLayout(Size size) {
    // The room left between the labels at the two ends, which go first: one
    // between them, however long its words, stays on the row and off both.
    var from = 0.0;
    var to = size.width;
    bool atStart(_Mark m) => m.x <= 0 && m.shift == 0;
    bool atEnd(_Mark m) => m.x >= size.width && m.shift == -1;
    void place(int i) {
      final s = layoutChild(
        i,
        BoxConstraints(maxWidth: math.max(0, to - from)),
      );
      final x = clampDouble(
        marks[i].x + marks[i].shift * s.width,
        from,
        math.max(from, to - s.width),
      );
      positionChild(i, Offset(mirrored ? size.width - x - s.width : x, 0));
      if (atStart(marks[i])) from = s.width + LedgerSpacing.s8;
      if (atEnd(marks[i])) to = x - LedgerSpacing.s8;
    }

    bool between(_Mark m) => !atStart(m) && !atEnd(m);
    for (var i = 0; i < marks.length; i++) {
      if (!between(marks[i])) place(i);
    }
    for (var i = 0; i < marks.length; i++) {
      if (between(marks[i])) place(i);
    }
  }

  @override
  bool shouldRelayout(_RowLayout old) => true;
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.g, this.t);

  final LedgerGauge g;
  final LedgerThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    // The svg's viewport clips what runs past its box (art.gauge): spending
    // past the gauge's end stops at its end.
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / LedgerGauge._w);
    const b0 = 4.0, b1 = 12.0, h = LedgerGauge._h;
    final at = g.budgetAt * LedgerGauge._w;
    final xs = at * g.ratio;
    final page = t.textPrimary;
    final ink = g.tone == LedgerGaugeTone.accent ? t.pace : page;
    final red = t.over;
    canvas.drawRect(
      Rect.fromLTWH(.35, b0, at - .7, b1 - b0),
      ledgerStroke(ledgerWithOpacity(page, .22), .7),
    );
    final xin = math.min(xs, at);
    canvas
      ..drawPath(
        ledgerHatchRect(0, b0, xin, b1, 3.3),
        ledgerStroke(ledgerWithOpacity(ink, .8), .75),
      )
      ..drawLine(const Offset(0, b0), Offset(xin, b0), ledgerStroke(ink, .9))
      ..drawLine(const Offset(0, b1), Offset(xin, b1), ledgerStroke(ink, .9))
      ..drawLine(
        const Offset(.45, b0),
        const Offset(.45, b1),
        ledgerStroke(ink, .9),
      );
    if (xs > at) {
      final over = Rect.fromLTRB(at, b0, xs, b1);
      canvas
        ..drawRect(over, Paint()..color = ledgerWithOpacity(red, .12))
        ..drawRect(over, ledgerStroke(red, .9))
        ..drawPath(
          ledgerHatchRect(at, b0, xs, b1, 3.3 * .8),
          ledgerStroke(red, .85),
        );
    } else if (g.pace == null || (at * g.pace! - xs).abs() >= _clear) {
      // The spent part's edge, unless the pace's line stands on it: one
      // mark to a place, never a stub beside the green.
      canvas.drawLine(
        Offset(xs - .6, b0),
        Offset(xs - .6, b1),
        ledgerStroke(ink, 1.2),
      );
    }
    if (g.tick) {
      canvas.drawLine(
        Offset(at - .5, 1),
        Offset(at - .5, h - 1),
        ledgerStroke(page, 1),
      );
    }
    if (g.pace case final pace?) {
      final px = at * pace;
      canvas
        ..drawLine(Offset(px, 0), Offset(px, h), ledgerStroke(t.background, 3))
        ..drawLine(Offset(px, 0), Offset(px, h), ledgerStroke(t.pace, 1.3));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GaugePainter old) => true;

  // How near (on the 300 grid) the pace's line stands for the spent edge.
  static const double _clear = 4;
}

/// How a part of a [LedgerStackBar] is hatched: close in the [ink], wider
/// in the [accent], wide and faint ([pale]).
enum LedgerStackTone {
  /// Hatched close in the text colour.
  ink,

  /// Hatched wider in the accent.
  accent,

  /// Hatched wide and faint.
  pale,
}

/// One part of a [LedgerStackBar]: its value and its hatch.
///
/// ```dart
/// LedgerStackPart(39432.60, LedgerStackTone.ink)
/// ```
class LedgerStackPart {
  /// A part worth [value], hatched in [tone].
  const LedgerStackPart(this.value, this.tone);

  /// What the part holds; the parts share the bar by it.
  final double value;

  /// How the part is hatched.
  final LedgerStackTone tone;
}

/// A ruled bar cut into its [parts] 3 apart (`art.stack_bar`), each
/// hatched in its own way (the allocation): drawn on its 600 by 22 grid
/// stretched across its width, 22 tall. Read as its label.
///
/// ```dart
/// LedgerStackBar(parts: const [LedgerStackPart(80.6, LedgerStackTone.ink), LedgerStackPart(15, LedgerStackTone.accent), LedgerStackPart(4.4, LedgerStackTone.pale)])
/// ```
class LedgerStackBar extends StatelessWidget {
  /// A bar cut into [parts].
  const LedgerStackBar({
    required this.parts,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The parts, in order.
  final List<LedgerStackPart> parts;

  /// What a screen reader says the bar is.
  /// Null says `LedgerLocalizations.allocation` ("Allocation" in English).
  final String? semanticLabel;

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerStackPart>('parts', parts))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) => Semantics(
    label: (semanticLabel ?? LedgerLocalizations.of(context).allocation),
    excludeSemantics: true,
    child: SizedBox(
      height: 22,
      width: double.infinity,
      // Wordless: it runs from the reading start, mirrored in right to left.
      child: Transform.flip(
        flipX: Directionality.of(context) == TextDirection.rtl,
        child: CustomPaint(painter: _StackPainter(parts, context.ledgerTheme)),
      ),
    ),
  );
}

class _StackPainter extends CustomPainter {
  _StackPainter(this.parts, this.t);

  final List<LedgerStackPart> parts;
  final LedgerThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const w = 600.0, h = 22.0;
    // The parts 2 apart on screen, in the drawing's own (stretched) units.
    final gap = LedgerSpacing.s2 * w / size.width;
    // preserveAspectRatio="none": stretched across, strokes and all.
    canvas
      ..save()
      ..scale(size.width / w, size.height / h);
    final total = parts.fold<double>(0, (a, p) => a + p.value);
    final usable = w - gap * (parts.length - 1);
    var x = 0.0;
    for (final p in parts) {
      final pw = usable * p.value / total;
      final color = p.tone == LedgerStackTone.accent ? t.pace : t.textPrimary;
      if (p.tone == LedgerStackTone.pale) {
        canvas.drawPath(
          ledgerHatchRect(x, 0, x + pw, h, 4.4),
          ledgerStroke(ledgerWithOpacity(t.textPrimary, .35), .6),
        );
      } else {
        canvas.drawPath(
          ledgerHatchRect(
            x,
            0,
            x + pw,
            h,
            p.tone == LedgerStackTone.ink ? 2.6 : 3.4,
          ),
          ledgerStroke(ledgerWithOpacity(color, .85), .7),
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(x + .4, .4, math.max(pw - .8, .5), h - .8),
        ledgerStroke(color, .8),
      );
      x += pw + gap;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StackPainter old) => true;
}

/// A key's swatch, as Ledger draws each in a chart's legend.
enum LedgerKeySwatch {
  /// A dark line, 18 long.
  line,

  /// The budget's pace, dashed green.
  pace,

  /// A hatched bar, 10 square (`swatch_bar`).
  bar,

  /// A payday's green ring, 8 round.
  payday,

  /// The budget's colour tick.
  tick,

  /// The suggestion's dashed green tick.
  suggestion,

  /// The spent bar on its side, hatched.
  spent,

  /// The spent bar past its budget, in the vermilion.
  spentOver,

  /// A hatched bar in the green, 10 square: Savings' interest.
  barGreen,

  /// An allocation's stocks, hatched in the text colour, 12 square.
  allocationInk,

  /// An allocation's bonds, hatched the other way in the green.
  allocationGreen,

  /// An allocation's cash, hatched sparse in the faint text colour.
  allocationPale,
}

/// One entry of a [LedgerChartKey]: its swatch and its text.
///
/// ```dart
/// LedgerKeyEntry(LedgerKeySwatch.pace, 'Budget pace')
/// ```
class LedgerKeyEntry {
  /// An entry: [swatch] beside [label].
  const LedgerKeyEntry(this.swatch, this.label);

  /// The mark drawn before the text.
  final LedgerKeySwatch swatch;

  /// What the mark stands for.
  final String label;
}

/// A chart's key: each swatch 6 before its text in the tertiary
/// text colour's mono, wrapping 16 apart (6 between lines).
///
/// ```dart
/// LedgerChartKey(entries: const [LedgerKeyEntry(LedgerKeySwatch.line, 'Spent, cumulative'), LedgerKeyEntry(LedgerKeySwatch.pace, 'Budget pace')])
/// ```
class LedgerChartKey extends StatelessWidget {
  /// A key of [entries].
  const LedgerChartKey({required this.entries, this.style, super.key});

  /// The entries, in order.
  final List<LedgerKeyEntry> entries;

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<LedgerKeyEntry>('entries', entries));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final words = t.meta.sized(11).line(16).tracked(0).colored(t.textTertiary);
    return RawChartBounds(
      child: Wrap(
        spacing: LedgerSpacing.s16,
        runSpacing: LedgerSpacing.s6,
        children: [
          for (final e in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: LedgerSpacing.s6,
              children: [
                CustomPaint(
                  size: switch (e.swatch) {
                    LedgerKeySwatch.line ||
                    LedgerKeySwatch.pace => const Size(18, 1.5),
                    LedgerKeySwatch.bar => const Size(10, 10),
                    LedgerKeySwatch.payday => const Size(8, 8),
                    LedgerKeySwatch.tick ||
                    LedgerKeySwatch.suggestion => const Size(2, 12),
                    LedgerKeySwatch.spent ||
                    LedgerKeySwatch.spentOver => const Size(14, 9),
                    LedgerKeySwatch.barGreen => const Size(10, 10),
                    LedgerKeySwatch.allocationInk ||
                    LedgerKeySwatch.allocationGreen ||
                    LedgerKeySwatch.allocationPale => const Size(12, 12),
                  },
                  painter: _SwatchPainter(e.swatch, t),
                ),
                // A label wider than the key's line wraps beside its swatch.
                Flexible(child: Text(e.label, style: words)),
              ],
            ),
        ],
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.swatch, this.t);

  final LedgerKeySwatch swatch;
  final LedgerThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = t.textPrimary;
    final box = Offset.zero & size;
    switch (swatch) {
      case LedgerKeySwatch.line:
        canvas.drawRect(box, Paint()..color = ink);
      case LedgerKeySwatch.pace:
        // `.sw-pace`: border-top 1.5px dashed, 18 long. Chrome fits a dashed
        // border's dashes flush with both its ends; the captures' 4 dashes
        // of 3 about 2 apart (dashes twice the 3 device pixels' thickness).
        final (dash, gap) = _fittedDashes(size.width, 1.5);
        final paint = Paint()..color = t.pace;
        for (var x = 0.0; x < size.width - .01; x += dash + gap) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, math.min(dash, size.width - x), 1.5),
            paint,
          );
        }
      case LedgerKeySwatch.bar:
        canvas
          ..drawPath(ledgerHatchRect(0, 0, 10, 10, 2.6), ledgerStroke(ink, .7))
          ..drawRect(const Rect.fromLTWH(.5, .5, 9, 9), ledgerStroke(ink, 1));
      case LedgerKeySwatch.payday:
        canvas.drawCircle(box.center, 4 - .6, ledgerStroke(t.pace, 1.2));
      case LedgerKeySwatch.tick:
        canvas.drawRect(box, Paint()..color = ink);
      case LedgerKeySwatch.suggestion:
        for (var y = 0.0; y < size.height; y += 5) {
          canvas.drawRect(
            Rect.fromLTWH(0, y, 2, math.min(3, size.height - y)),
            Paint()..color = t.pace,
          );
        }
      case LedgerKeySwatch.spent || LedgerKeySwatch.spentOver:
        final c = swatch == LedgerKeySwatch.spentOver ? t.over : ink;
        canvas
          ..save()
          ..clipRect(box)
          ..drawPath(
            ledgerHatchRect(
              0,
              0,
              size.width,
              size.height,
              3 / math.sin(math.pi / 3),
            ),
            ledgerStroke(c, .7),
          )
          ..restore()
          ..drawRect(box.deflate(.5), ledgerStroke(c, 1));
      case LedgerKeySwatch.barGreen:
        _stripes(canvas, box, 120, 3, .7, t.pace);
        canvas.drawRect(box.deflate(.5), ledgerStroke(t.pace, 1));
      case LedgerKeySwatch.allocationInk:
        _stripes(canvas, box, 120, 2.6, .7, ink);
        canvas.drawRect(box.deflate(.5), ledgerStroke(ink, 1));
      case LedgerKeySwatch.allocationGreen:
        _stripes(canvas, box, 60, 3, .7, t.pace);
        canvas.drawRect(box.deflate(.5), ledgerStroke(t.pace, 1));
      case LedgerKeySwatch.allocationPale:
        _stripes(canvas, box, 120, 4.4, .6, t.textFaint);
        canvas.drawRect(box.deflate(.5), ledgerStroke(t.textFaint, 1));
    }
  }

  /// A dashed border's dash and gap along [length], as Chrome draws a
  /// border [width] thick at the captures' scale of 2 (its
  /// `SelectBestDashGap`): dashes twice the width, a gap of the width
  /// fitted so the dashes end flush with both ends, as many as leave the
  /// gap nearest it.
  static (double, double) _fittedDashes(double length, double width) {
    final dash = 2 * width;
    final gap = width;
    // Too short for two dashes, Chrome draws the border solid.
    if (length <= 2 * dash) return (length, 0);
    final fewest = math.max(
      2.0,
      ((length + gap) / (dash + gap)).floorToDouble(),
    );
    final most = fewest + 1;
    final fewGap = (length - fewest * dash) / (fewest - 1);
    final mostGap = (length - most * dash) / (most - 1);
    if (mostGap <= 0 || (fewGap - gap).abs() < (mostGap - gap).abs()) {
      return (dash, fewGap);
    }
    return (dash, mostGap);
  }

  /// CSS's repeating linear gradient over [box]
  /// (`repeating-linear-gradient(deg, color 0 w, transparent w period)`):
  /// stripes across the gradient's line, which runs from the corner behind it
  /// through the box's centre.
  static void _stripes(
    Canvas canvas,
    Rect box,
    double deg,
    double period,
    double width,
    Color color,
  ) {
    final a = deg * math.pi / 180;
    final u = Offset(math.sin(a), -math.cos(a));
    final half = (box.width * u.dx.abs() + box.height * u.dy.abs()) / 2;
    final start = box.center - u * half;
    final across = Offset(-u.dy, u.dx) * (box.width + box.height);
    final paint = ledgerStroke(color, width);
    canvas
      ..save()
      ..clipRect(box);
    for (var d = width / 2; d < 2 * half + width; d += period) {
      final c = start + u * d;
      canvas.drawLine(c - across, c + across, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.swatch != swatch || old.t != t;
}
