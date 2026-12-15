/// Shares of a whole and a line's short history, in Ledger's hand: a ruled
/// ring of shares and a sparkline.
library;

import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../charts/table_view.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// One share of a [LedgerPieChart]: its [label] and its [value].
@immutable
class LedgerShare {
  /// A share worded [label] of [value].
  const LedgerShare(this.label, this.value) : assert(value >= 0);

  /// Its text.
  final String label;

  /// Its amount.
  final double value;
}

/// Shares of a whole (October's spending by category): a ring cut into its
/// shares, each in one of Ledger's colours (the text colour, the green, the vermilion,
/// the secondary text colour, the light rule), parted by a hair of the paper, the
/// whole in the serif in its middle; beside or under it a key, each share's
/// swatch, its text, its amount in the mono and its part of the whole.
/// Five shares at most; fold the rest into one ("Other"). A screen reader
/// hears the whole and each share with its part. The figures and parts are
/// in the reader's digits; the word under the whole is [totalLabel].
///
/// ```dart
/// LedgerPieChart(label: Text('October by category'), format: (v) => LedgerFormat.money(context, v), shares: const [LedgerShare('Rent', 1150), LedgerShare('Groceries', 486)])
/// ```
class LedgerPieChart extends StatelessWidget {
  /// A ring of [shares].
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

  /// The shares, largest first.
  final List<LedgerShare> shares;

  /// How an amount prints; null: the plain number in the reader's digits
  /// ("1,150"). Money is the caller's: `format: (v) => LedgerFormat.money(context, v)`.
  final String Function(double value)? format;

  /// The word under the whole, in the small capitals; null: Total in
  /// English, and in another language none (the whole stands alone; pass
  /// the app's word, 'الإجمالي', 'Gesamt').
  final Widget? totalLabel;

  String _print(BuildContext context, double v) =>
      format?.call(v) ?? RawWidgetsLocalizations.of(context).formatDecimal(v);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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
    final english =
        (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';
    final word = totalLabel ?? (english ? const Text('Total') : null);
    final inks = [
      t.textPrimary,
      t.moneyIn,
      t.accent,
      t.textTertiary,
      t.borderStrong,
    ];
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
                paper: t.background,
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

  static const double _across = 168;
  static const double _swatch = 10;
  static const double _partWidth = 40;
  static const double _beside = 480;
}

/// The ring as ui_core lays it out: each share an arc in its ink from twelve
/// o'clock, a hair of the paper between shares; the [lit] share's arc
/// wider, out past the ring; while the keys' focus shows, Ledger's double
/// rule in ink along its edge.
class _Ring extends CustomPainter {
  _Ring({
    required this.pie,
    required this.inks,
    required this.ink,
    required this.paper,
    required this.lit,
    required this.focused,
  });

  final RawPieChartDetails pie;
  final List<Color> inks;
  final Color ink;
  final Color paper;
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
    // A hair of the paper between shares.
    final drawn = pie.slices.where((s) => s.sweepAngle != 0).length;
    if (drawn > 1) {
      for (final s in pie.slices) {
        if (s.sweepAngle == 0) continue;
        final p = Offset(math.cos(s.startAngle), math.sin(s.startAngle));
        canvas.drawLine(
          c + p * (inner - 1),
          c + p * (outer + _grow + 1),
          Paint()
            ..color = paper
            ..strokeWidth = 2,
        );
      }
    }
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
      old.paper != paper ||
      old.lit != lit ||
      old.focused != focused;
}

/// A figure's short history (a balance's last 30 days) as one fine line in
/// the text colour, its last point a dot, set beside a figure or in a row; with
/// [baseline] a dotted rule where the figure started. It says its [label]
/// and its first and last values to a screen reader.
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

  /// What the line follows.
  final String label;

  /// The values, oldest first.
  final List<double> values;

  /// Whether a dotted rule marks the first value.
  final bool baseline;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// How a value prints to a screen reader; null: as a number.
  final String Function(double value)? format;

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
        format?.call(v) ?? l.formatDecimal(v, fractionDigits: 2);
    final up = values.last >= values.first;
    return Semantics(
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
