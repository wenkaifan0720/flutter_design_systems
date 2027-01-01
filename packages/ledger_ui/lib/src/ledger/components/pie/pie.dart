/// A ring of shares and a small line chart.
library;

import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../theme.dart';
import '../charts/table_view.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A share of a [LedgerPieChart].
@immutable
class LedgerShare {
  /// A share called [label].
  const LedgerShare(this.label, this.value) : assert(value >= 0);

  /// Its name.
  final String label;

  /// Its value.
  final double value;
}

/// The shares of a whole, as a ring with a legend.
///
/// It takes five [shares] at most: add up the rest as "Other".
///
/// ```dart
/// LedgerPieChart(label: Text('October by category'), format: (v) => LedgerFormat.money(context, v), shares: const [LedgerShare('Rent', 1150), LedgerShare('Groceries', 486)])
/// ```
class LedgerPieChart extends StatelessWidget {
  /// A chart of [shares].
  const LedgerPieChart({
    required this.label,
    required this.shares,
    this.format,
    this.totalLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// What the whole is.
  final Widget label;

  /// The shares, the largest first.
  final List<LedgerShare> shares;

  /// Writes a value, such as an amount; null writes only the number.
  final String Function(double value)? format;

  /// The text below the sum in the middle; null says "Total" in the app's
  /// language.
  final Widget? totalLabel;

  String _print(BuildContext context, double v) =>
      format?.call(v) ?? RawWidgetsLocalizations.of(context).formatFigure(v);

  /// Its style, over [LedgerComponentThemes.chart].
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Category"; null
  /// shows none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('format', format));
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(IterableProperty<LedgerShare>('shares', shares))
      ..add(ledgerSlotProperty('totalLabel', totalLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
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
    assert(shares.isNotEmpty && shares.length <= 5);
    final t = context.ledgerTheme;
    final whole = LedgerLocalizations.of(context).pieTotal;
    final word = totalLabel ?? (whole == null ? null : Text(whole));
    final inks = _inks(t);
    final total = shares.fold<double>(0, (a, s) => a + s.value);
    String part(double v) =>
        RawWidgetsLocalizations.of(context)
            .formatPercent(total == 0 ? 0 : v / total);
    final name = ledgerTextOf(label) ?? '';
    // ui_core's pie picks a share (a pointer, a finger, the arrow keys once
    // focused) and says each; the picked share's arc stands wider and the
    // middle reads its amount and name. While the keys' focus shows, the
    // share it is on (the one picked, or before the first arrow the first)
    // stands so, ruled along its edge with Ledger's double rule.
    final ring = SizedBox.square(
      dimension: _across + _Ring._room * 2,
      child: Builder(
        builder: (context) => RawPieChart(
          onShowTable: LedgerChartShowTable.of(context),
          semanticLabel: '$name, ${_print(context, total)}',
          semanticSummary: [
            for (final s in shares)
              '${s.label} ${_print(context, s.value)}, ${part(s.value)}',
          ].join('; '),
          slices: [
            for (final s in shares) RawPieSlice(label: s.label, value: s.value),
          ],
          padding: const EdgeInsets.all(_Ring._room),
          holeRadius: 1 - _Ring._thick / (_across / 2),
          formatValue: (v) => _print(context, v),
          builder: (context, pie) {
            final focused = pie.states.contains(WidgetState.focused);
            final first = pie.slices.indexWhere((s) => s.sweepAngle != 0);
            final at = pie.active ?? (focused && first >= 0 ? first : null);
            final picked = at == null || at >= shares.length
                ? null
                : shares[at];
            return CustomPaint(
              painter: _Ring(
                pie: pie,
                inks: inks,
                ink: t.textPrimary,
                lit: at,
                focused: focused,
              ),
              // The whole inside the ring, set smaller at a large text size
              // rather than spill over it.
              child: Padding(
                padding: const EdgeInsets.all(
                  _Ring._room + _Ring._thick + LedgerSpacing.s8,
                ),
                child: Center(
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _print(context, picked?.value ?? total),
                            style: t.figureSmall.colored(t.textPrimary),
                          ),
                          if (picked != null)
                            Text(
                              upperCaseFor(
                                picked.label,
                                Localizations.maybeLocaleOf(context),
                              ),
                              semanticsLabel: picked.label,
                              style: t.meta.colored(t.textTertiary),
                            )
                          else if (word != null)
                            ledgerText(
                              word,
                              upper: true,
                              style: t.meta.colored(t.textTertiary),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    final key = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, s) in shares.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.hairline)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: LedgerSpacing.s10,
              runSpacing: LedgerSpacing.s4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: LedgerSpacing.s10,
                  children: [
                    Container(
                      width: _swatch,
                      height: _swatch,
                      decoration: BoxDecoration(
                        color: inks[i],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        s.label,
                        style: t.rowTitle.colored(t.textPrimary),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: LedgerSpacing.s10,
                  children: [
                    Text(
                      _print(context, s.value),
                      style: t.amount.colored(t.textPrimary),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: _partWidth),
                      child: Text(
                        part(s.value),
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.end,
                        style: t.meta.colored(t.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
    final slices = [
      for (final s in shares) RawPieSlice(label: s.label, value: s.value),
    ];
    return LedgerChartWithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: slices,
        cellBuilder: ledgerChartTableCell,
        formatValue: (v) => _print(context, v),
        xHeader: labelHeader ?? '',
        semanticLabel: name,
      ),
      chart: LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth >= MediaQuery.textScalerOf(context).scale(_beside)
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: LedgerSpacing.s24,
                children: [
                  ring,
                  Expanded(child: ExcludeSemantics(child: key)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LedgerSpacing.s16,
                children: [
                  Center(child: ring),
                  ExcludeSemantics(child: key),
                ],
              ),
      ),
    );
  }

  // The colours of the shares: five tones from the text's to one that still
  // stands on the paper, every second one in the accent's hue. So a share
  // differs from every other by its tone, in each palette and also for somebody
  // who confuses red and green, and from the ones beside it by its hue, too.
  static List<Color> _inks(LedgerThemeData t) {
    final ink = RawHct.fromColor(t.textPrimary);
    final accent = RawHct.fromColor(t.accent);
    final paper = RawHct.fromColor(t.background);
    final grey = RawHct.fromColor(Color.lerp(t.textPrimary, t.background, .5)!);
    final light = paper.tone > ink.tone;
    final step = (paper.tone - ink.tone - (light ? _last : -_last)) / 4;
    return [
      t.textPrimary,
      accent.withTone(ink.tone + step).toColor(),
      grey.withTone(ink.tone + step * 2).toColor(),
      // A red is darker to who can't see red.
      accent.withTone(ink.tone + step * (light ? 3.2 : 3)).toColor(),
      grey.withTone(ink.tone + step * 4).toColor(),
    ];
  }

  // How far in tone the last share's colour is from the paper.
  static const double _last = 18;

  static const double _across = 168;
  static const double _swatch = 10;
  static const double _partWidth = 40;
  static const double _beside = 480;
}

/// Paints the ring.
class _Ring extends CustomPainter {
  _Ring({
    required this.pie,
    required this.inks,
    required this.ink,
    required this.lit,
    required this.focused,
  });

  final RawPieChartDetails pie;
  final List<Color> inks;
  final Color ink;
  final int? lit;
  final bool focused;

  @override
  void paint(Canvas canvas, Size size) {
    if (pie.radius <= 0) return;
    final c = pie.centre;
    final outer = pie.radius;
    final inner = pie.holeRadius;
    final band = outer - inner;
    final rect = Rect.fromCircle(center: c, radius: inner + band / 2);
    // A hair between shares, open to what the ring stands on.
    canvas.save();
    if (pie.slices.where((s) => s.sweepAngle != 0).length > 1) {
      clipOut(canvas, (Offset.zero & size).inflate(_room), [
        for (final s in pie.slices)
          if (s.sweepAngle != 0) _hair(c, s.startAngle, inner, outer),
      ]);
    }
    for (final (i, s) in pie.slices.indexed) {
      if (s.sweepAngle == 0) continue;
      final picked = i == lit;
      canvas.drawArc(
        picked
            ? Rect.fromCircle(center: c, radius: inner + (band + _grow) / 2)
            : rect,
        s.startAngle,
        s.sweepAngle,
        false,
        Paint()
          ..color = inks[i % inks.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = picked ? band + _grow : band,
      );
    }
    canvas.restore();
    if (focused && lit != null && lit! < pie.slices.length) {
      final s = pie.slices[lit!];
      final rule = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      for (final r in const [_grow + 2, _grow + 5]) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: outer + r),
          s.startAngle,
          s.sweepAngle,
          false,
          rule,
        );
      }
    }
  }

  // The hair at [angle], 2 px wide from the hole to past the picked arc.
  static Path _hair(Offset c, double angle, double inner, double outer) {
    final out = Offset(math.cos(angle), math.sin(angle));
    final side = Offset(-out.dy, out.dx);
    final from = c + out * (inner - 1), to = c + out * (outer + _grow + 1);
    return Path()
      ..addPolygon([from + side, to + side, to - side, from - side], true);
  }

  static const double _thick = 18;

  // How far the picked share's arc stands out past the ring.
  static const double _grow = 3;

  // The room round the ring for the picked arc and the focus's rule.
  static const double _room = _grow + 6;

  @override
  bool shouldRepaint(_Ring old) =>
      old.pie != pie ||
      !listEquals(old.inks, inks) ||
      old.ink != ink ||
      old.lit != lit ||
      old.focused != focused;
}

/// A small line chart without an axis, for a row or beside an amount.
///
/// ```dart
/// LedgerSparkline(label: 'Balance, 30 days', values: const [4.2, 4.6, 4.1, 5.0, 6.2])
/// ```
class LedgerSparkline extends StatelessWidget {
  /// A line through [values].
  const LedgerSparkline({
    required this.label,
    required this.values,
    this.baseline = false,
    this.width = 96,
    this.height = 28,
    this.format,
    this.style,
    super.key,
  }) : assert(width > 0),
       assert(height > 0);

  /// What it shows, as the name for a screen reader.
  final String label;

  /// The values, the oldest first; at least two.
  final List<double> values;

  /// Whether there is a dotted line at the first value.
  final bool baseline;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// Writes a value for a screen reader; null writes the number with two
  /// decimals.
  final String Function(double value)? format;

  /// Its style, over [LedgerComponentThemes.chart].
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('format', format));
    properties
      ..add(StringProperty('label', label))
      ..add(IterableProperty<double>('values', values))
      ..add(FlagProperty('baseline', value: baseline, ifTrue: 'baseline'))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('height', height));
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
    assert(values.length > 1);
    final t = context.ledgerTheme;
    final l = RawWidgetsLocalizations.of(context);
    String p(double v) =>
        format?.call(v) ?? l.formatFigure(v, fractionDigits: 2);
    final up = values.last >= values.first;
    return RawValueSemantics(
      label: label,
      // Its first and last values, in the reader's words and digits.
      value: l.chartRangeLabel(p(values.first), p(values.last)),
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _Spark(
            values: values,
            ink: t.textPrimary,
            dot: up ? t.moneyIn : t.accent,
            rule: baseline ? t.textTertiary : null,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _Spark extends CustomPainter {
  // The last value's dot.
  static const double _endDot = 2.5;

  _Spark({
    required this.values,
    required this.ink,
    required this.dot,
    required this.rule,
    required this.rtl,
  });

  final List<double> values;
  final Color ink;
  final Color dot;
  final Color? rule;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    // Room for the end dot's radius and half a point of its edge, so the
    // dot stays whole inside the box.
    const pad = _endDot + .5;
    Offset at(int i) {
      final f = i / (values.length - 1);
      final x = pad + (rtl ? 1 - f : f) * (size.width - 2 * pad);
      final y = pad + (1 - (values[i] - lo) / span) * (size.height - 2 * pad);
      return Offset(x, y);
    }

    if (rule case final r?) {
      final y = at(0).dy;
      final paint = Paint()..color = r;
      for (var x = 0.0; x < size.width; x += 4) {
        canvas.drawCircle(Offset(x, y), .7, paint);
      }
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(at(values.length - 1), _endDot, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_Spark old) =>
      old.values != values ||
      old.ink != ink ||
      old.dot != dot ||
      old.rule != rule ||
      old.rtl != rtl;
}
