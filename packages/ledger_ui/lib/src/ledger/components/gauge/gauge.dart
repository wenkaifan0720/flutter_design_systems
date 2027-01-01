import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../format.dart';
import '../../parts/engraving.dart';
import '../../parts/whole_pixel.dart';
import '../../theme.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../parts/face.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../pressable/pressable.dart';

/// The colour of a [LedgerGauge] or of a chart's bars.
enum LedgerGaugeTone {
  /// Dark, for money that was spent.
  ink,

  /// The accent colour, for money that was saved.
  accent,
}

/// How much of a budget is spent, or of a goal saved, as a bar.
///
/// ```dart
/// LedgerGauge(ratio: 2486.12 / 2700, pace: 28 / 31, tick: false, paceLabel: Text('Pace · day 28'), startLabel: Text('\$0'), endLabel: Text('\$2,700'))
/// ```
class LedgerGauge extends StatelessWidget {
  /// A gauge filled to [ratio].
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

  /// What is spent as a share of the budget: 1 is all of it, and more is over
  /// it.
  final double ratio;

  /// How much of the month has passed, from 0 to 1, as a line on the bar; null
  /// shows none.
  final double? pace;

  /// Where the budget is on the bar, from 0 to 1. Below 1, what is over the
  /// budget has room too.
  final double budgetAt;

  /// Whether there is a line at the budget.
  final bool tick;

  /// The colour of the bar.
  final LedgerGaugeTone tone;

  /// The text above the line of [pace].
  final Widget? paceLabel;

  /// The text below the start.
  final Widget? startLabel;

  /// The text below the end.
  final Widget? endLabel;

  /// The text below the line of the budget.
  final Widget? budgetLabel;

  /// The name for a screen reader, which adds the share; null takes
  /// [LedgerLocalizations.spent].
  final String? semanticLabel;

  static const double _w = 300;
  static const double _h = 16;

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines.
  ///
  /// Doesn't use `overlayColor` and `depth`.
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
      semanticValue: RawWidgetsLocalizations.of(context)
          .formatPercent(percent / 100),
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

  /// Whether it is laid out from right to left.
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
    final pace = g.pace;
    // The pace's line stands clear of the hatching, 3 px wide, on any ground.
    canvas.save();
    if (pace != null) {
      clipOut(canvas, const Rect.fromLTRB(-2, -2, LedgerGauge._w + 2, h + 2), [
        Path()
          ..addRect(Rect.fromLTRB(at * pace - 1.5, -1, at * pace + 1.5, h + 1)),
      ]);
    }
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
    } else if (pace == null || (at * pace - xs).abs() >= _clear) {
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
    canvas.restore();
    if (pace != null) {
      final px = at * pace;
      canvas.drawLine(Offset(px, 0), Offset(px, h), ledgerStroke(t.pace, 1.3));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GaugePainter old) => true;

  // How near (on the 300 grid) the pace's line stands for the spent edge.
  static const double _clear = 4;
}

/// The pattern of a share in a [LedgerStackBar].
enum LedgerStackTone {
  /// Close, dark lines.
  ink,

  /// Lines in the accent colour.
  accent,

  /// Few, light lines.
  pale,
}

/// One of the shares in a [LedgerStackBar].
///
/// ```dart
/// LedgerStackPart(39432.60, LedgerStackTone.ink)
/// ```
class LedgerStackPart {
  /// A share of [value] with the pattern [tone].
  const LedgerStackPart(this.value, LedgerStackTone this.tone)
    : label = null,
      valueText = null,
      color = null;

  /// A share called [label], for a bar with a legend; it gets the next pattern
  /// and colour.
  ///
  /// ```dart
  /// LedgerStackPart.named('Photos', 84.2, valueText: '84.2 GB')
  /// ```
  const LedgerStackPart.named(
    String this.label,
    this.value, {
    this.valueText,
    this.tone,
    this.color,
  });

  /// Its value; the shares divide the bar by it.
  final double value;

  /// Its pattern; null takes the next one.
  final LedgerStackTone? tone;

  /// Its name in the legend.
  final String? label;

  /// Its value as text; null takes [LedgerStackBar.formatValue].
  final String? valueText;

  /// Its colour; null takes the next one of the charts.
  final Color? color;
}

/// A bar divided into shares, with a legend if they have names.
///
/// Shares made with [LedgerStackPart.named] can be picked with a mouse, a
/// finger or the arrow keys.
///
/// ```dart
/// LedgerStackBar(parts: const [LedgerStackPart(80.6, LedgerStackTone.ink), LedgerStackPart(15, LedgerStackTone.accent), LedgerStackPart(4.4, LedgerStackTone.pale)])
/// ```
///
/// ```dart
/// LedgerStackBar(semanticLabel: 'Storage', total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB', parts: const [LedgerStackPart.named('Photos', 84.2), LedgerStackPart.named('Apps', 61.5)])
/// ```
class LedgerStackBar extends StatelessWidget {
  /// A bar divided into [parts].
  const LedgerStackBar({
    required this.parts,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(total == null || total > 0);

  /// The shares: all with a name, or none.
  final List<LedgerStackPart> parts;

  /// The whole; null is the sum of the [parts].
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be
  /// picked too; null for none.
  final String? freeLabel;

  /// Writes a value with its unit, such as "84.2 GB"; null writes only the
  /// number.
  final String Function(double value)? formatValue;

  /// Whether shares with names are listed below the bar.
  final bool legend;

  /// Called with the index of the share that is picked, with the number of
  /// [parts] for what is left, or with null when none is.
  final ValueChanged<int?>? onActivePartChanged;

  /// The name for a screen reader; null takes [LedgerLocalizations.allocation].
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.chart].
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerStackPart>('parts', parts))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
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
    final named = parts.isNotEmpty && parts.first.label != null;
    final chart = named ? _named : _chart;
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: chart),
            ),
    );
  }

  String _amount(BuildContext context, double value) {
    for (final part in parts) {
      if (part.value == value && part.valueText != null) {
        return part.valueText!;
      }
    }
    return formatValue?.call(value) ??
        RawWidgetsLocalizations.of(context)
            .formatFigure((value * 10).roundToDouble() / 10);
  }

  Widget _named(BuildContext context) {
    final t = context.ledgerTheme;
    return RawPartsMeter(
      parts: [
        for (final part in parts)
          RawMeterPart(part.label ?? '', part.value, color: part.color),
      ],
      total: total,
      freeLabel: freeLabel,
      formatValue: (value) => _amount(context, value),
      onActivePartChanged: onActivePartChanged,
      semanticLabel:
          semanticLabel ?? LedgerLocalizations.of(context).allocation,
      motion: LedgerMotion.of(context).slow,
      builder: (context, details) {
        final hatches = [
          for (final (i, part) in parts.indexed) _Hatching.of(t, part, i),
        ];
        final bar = RawPartsMeterBar(
          child: Padding(
            // As tall to a finger as a line of the key.
            padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s2),
            child: LedgerEase(
              value: details.active == null ? 0 : 1,
              builder: (context, faded, _) => CustomPaint(
                size: const Size(double.infinity, _height),
                painter: _PartsPainter(
                  shares: [for (final part in details.parts) part.share],
                  hatches: hatches,
                  active: details.active,
                  faded: faded,
                  empty: t.border,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          ),
        );
        if (!legend) return bar;
        return RawChartBounds(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s6,
            children: [
              bar,
              Wrap(
                spacing: LedgerSpacing.s20,
                children: [
                  for (final (i, part) in details.parts.indexed)
                    _entry(context, details, i, part, hatches[i]),
                  if (details.free case final free?)
                    _entry(context, details, details.parts.length, free, null),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // A part's swatch, name and amount in the key.
  Widget _entry(
    BuildContext context,
    RawPartsMeterDetails details,
    int i,
    RawMeterPartDetails part,
    _Hatching? hatch,
  ) {
    final t = context.ledgerTheme;
    final picked = details.active == i;
    final words = t.meta.sized(12).tracked(0);
    final motion = LedgerMotion.of(context);
    return RawPartsMeterItem(
      index: i,
      child: AnimatedOpacity(
        opacity: details.active == null || picked ? 1 : .55,
        duration: motion.fastDuration,
        curve: motion.fastCurve,
        child: LedgerFocusRing(
          borderRadius: BorderRadius.zero,
          color: t.textPrimary,
          shown: picked && details.states.contains(WidgetState.focused),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: LedgerSpacing.s6,
              children: [
                CustomPaint(
                  size: Size.square(MediaQuery.textScalerOf(context).scale(12)),
                  painter: _HatchSwatch(hatch, t.textTertiary),
                ),
                Flexible(
                  child: Wrap(
                    spacing: 6,
                    children: [
                      Text(part.label, style: words.colored(t.textSecondary)),
                      Text(part.valueText, style: words.colored(t.textPrimary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const double _height = 22;

  Widget _chart(BuildContext context) => Semantics(
    label: (semanticLabel ?? LedgerLocalizations.of(context).allocation),
    excludeSemantics: true,
    child: SizedBox(
      height: _height,
      width: double.infinity,
      // Wordless: it runs from the reading start, mirrored in right to left.
      child: Transform.flip(
        flipX: Directionality.of(context) == TextDirection.rtl,
        child: CustomPaint(painter: _StackPainter(parts, context.ledgerTheme)),
      ),
    ),
  );
}

/// The pattern of a share with a name.
@immutable
class _Hatching {
  const _Hatching(this.slants, this.period, this.width, this.color);

  /// The pattern of [part], the one at [index].
  factory _Hatching.of(LedgerThemeData t, LedgerStackPart part, int index) {
    final all = [
      _Hatching(const [120], 2.6, .7, t.textPrimary),
      _Hatching(const [60], 3, .7, t.pace),
      _Hatching(const [120, 60], 3.6, .6, t.over),
      _Hatching(const [90], 2.8, .7, t.textSecondary),
      _Hatching(const [0], 3.2, .7, t.pace),
      _Hatching(const [120], 4.4, .6, t.textTertiary),
    ];
    final own = switch (part.tone) {
      LedgerStackTone.ink => all[0],
      LedgerStackTone.accent => all[1],
      LedgerStackTone.pale => all[5],
      null => all[index % all.length],
    };
    return part.color == null
        ? own
        : _Hatching(own.slants, own.period, own.width, part.color!);
  }

  final List<double> slants;
  final double period, width;
  final Color color;

  void paint(Canvas canvas, Rect box, {double opacity = 1}) {
    if (box.width < 1) return;
    final ink = color.withValues(alpha: color.a * opacity);
    for (final slant in slants) {
      _SwatchPainter._stripes(canvas, box, slant, period, width, ink);
    }
    canvas.drawRect(box.deflate(.5), ledgerStroke(ink, 1));
  }

  @override
  bool operator ==(Object other) =>
      other is _Hatching &&
      listEquals(other.slants, slants) &&
      other.period == period &&
      other.width == width &&
      other.color == color;

  @override
  int get hashCode => Object.hash(Object.hashAll(slants), period, width, color);
}

class _PartsPainter extends CustomPainter {
  const _PartsPainter({
    required this.shares,
    required this.hatches,
    required this.active,
    required this.faded,
    required this.empty,
    required this.rtl,
  });

  final List<double> shares;
  final List<_Hatching> hatches;
  final int? active;
  final double faded;
  final Color empty;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = LedgerSpacing.s2;
    double shown(int index) =>
        active == null || active == index ? 1 : 1 - .7 * faded;
    Rect at(double from, double to) => rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
        : Rect.fromLTRB(from, 0, to, size.height);
    var x = 0.0;
    for (final (i, share) in shares.indexed) {
      final to = x + share * size.width;
      final last = to >= size.width - .5;
      hatches[i].paint(
        canvas,
        at(x, last ? size.width : to - gap),
        opacity: shown(i),
      );
      x = to;
    }
    if (x < size.width - 1) {
      canvas.drawRect(
        at(x, size.width).deflate(.5),
        ledgerStroke(
          empty.withValues(alpha: empty.a * shown(shares.length)),
          1,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_PartsPainter old) =>
      !listEquals(old.shares, shares) ||
      !listEquals(old.hatches, hatches) ||
      old.active != active ||
      old.faded != faded ||
      old.empty != empty ||
      old.rtl != rtl;
}

// A part's square in the key; an empty one for what is free.
class _HatchSwatch extends CustomPainter {
  const _HatchSwatch(this.hatch, this.empty);

  final _Hatching? hatch;
  final Color empty;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    if (hatch case final hatch?) {
      hatch.paint(canvas, box);
    } else {
      canvas.drawRect(box.deflate(.5), ledgerStroke(empty, 1));
    }
  }

  @override
  bool shouldRepaint(_HatchSwatch old) =>
      old.hatch != hatch || old.empty != empty;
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

/// The mark of a [LedgerKeyEntry], as the charts paint it.
enum LedgerKeySwatch {
  /// A dark line.
  line,

  /// The dashed green line of an even spending.
  pace,

  /// A bar.
  bar,

  /// The green ring of a payday.
  payday,

  /// The line of a budget.
  tick,

  /// The dashed green line of a suggestion.
  suggestion,

  /// What is spent on a gauge.
  spent,

  /// What is over the budget on a gauge.
  spentOver,

  /// A green bar.
  barGreen,

  /// [LedgerStackTone.ink].
  allocationInk,

  /// [LedgerStackTone.accent].
  allocationGreen,

  /// [LedgerStackTone.pale].
  allocationPale,
}

/// An entry of a [LedgerChartKey].
///
/// ```dart
/// LedgerKeyEntry(LedgerKeySwatch.pace, 'Budget pace')
/// ```
class LedgerKeyEntry {
  /// An entry with [swatch] and [label].
  const LedgerKeyEntry(this.swatch, this.label);

  /// Its mark.
  final LedgerKeySwatch swatch;

  /// What the mark stands for.
  final String label;
}

/// The legend of a chart.
///
/// ```dart
/// LedgerChartKey(entries: const [LedgerKeyEntry(LedgerKeySwatch.line, 'Spent, cumulative'), LedgerKeyEntry(LedgerKeySwatch.pace, 'Budget pace')])
/// ```
class LedgerChartKey extends StatelessWidget {
  /// A legend with [entries].
  const LedgerChartKey({required this.entries, this.style, super.key});

  /// The entries.
  final List<LedgerKeyEntry> entries;

  /// Its style, over [LedgerComponentThemes.chart].
  ///
  /// Doesn't use `overlayColor` and `depth`.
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

  /// The length of the dashes and the gaps that fit [length].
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

  /// Paints a pattern of parallel lines in [box].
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
