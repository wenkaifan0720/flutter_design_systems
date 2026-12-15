import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../parts/presets.g.dart' show fluent2SharedDark, fluent2SharedLight;
import '../../localizations.dart';
import '../../parts/figure.dart';
import '../../parts/well.dart';
import '../../theme.dart';

import 'package:ui_core/ui_core.dart';

import '../pressable/pressable.dart';
import 'table_view.dart';
import '../../styled.dart';

/// The colours Fluent 2's charts draw data in: the [brand] (Fluent's
/// `compoundBrandBackground`, a single series' default), five of Fluent's
/// shared palette hues for parts and categories ([cornflower], [pumpkin],
/// [magenta], [forest], [lavender], in that fixed order:
/// [categorical]), and [neutral] for "Other" (`neutralStrokeAccessible`).
///
/// Light wears each hue's own Fluent primary (`palette<Hue>BorderActive`);
/// dark the midpoint of its light and dark primaries (a step nearer the
/// dark one where the midpoint reads faintly on a card), since the dark
/// tokens are pastel steps (OKLCH L above 0.7) a fill reads washed out
/// in. Both sets stand clear of the surfaces and keep neighbours apart for
/// colour-blind readers.
enum Fluent2ChartHue {
  /// The brand colour, for a single series.
  brand,

  /// Fluent's cornflower, the first categorical hue.
  cornflower,

  /// Fluent's pumpkin, the second.
  pumpkin,

  /// Fluent's magenta, the third.
  magenta,

  /// Fluent's forest, the fourth.
  forest,

  /// Fluent's lavender, the fifth.
  lavender,

  /// The neutral grey, for "Other".
  neutral;

  /// The parts' hues in their fixed order: a part keeps its hue whatever
  /// else is shown.
  static const List<Fluent2ChartHue> categorical = [
    cornflower,
    pumpkin,
    magenta,
    forest,
    lavender,
  ];

  /// This hue in [t]'s appearance.
  Color of(Fluent2ThemeData t) {
    // Dark: the midpoint toward the dark primary (magenta three quarters
    // of the way, lighter, as its midpoint sinks into a card).
    Color pair(Color light, Color dark, [double at = 0.5]) =>
        t.isDark ? Color.lerp(light, dark, at)! : light;

    final l = fluent2SharedLight;
    final d = fluent2SharedDark;
    return switch (this) {
      brand => t.colors.compoundBrandBackground,
      cornflower => pair(
        l.paletteCornflowerBorderActive,
        d.paletteCornflowerBorderActive,
      ),
      pumpkin => pair(
        l.palettePumpkinBorderActive,
        d.palettePumpkinBorderActive,
      ),
      magenta => pair(
        l.paletteMagentaBorderActive,
        d.paletteMagentaBorderActive,
        0.75,
      ),
      forest => pair(l.paletteForestBorderActive, d.paletteForestBorderActive),
      lavender => pair(
        l.paletteLavenderBorderActive,
        d.paletteLavenderBorderActive,
      ),
      neutral => t.colors.neutralStrokeAccessible,
    };
  }
}

/// An axis-less inline trend: [values] as one 2 line in its [hue] (the
/// brand by default) across the width, its last point marked with an 8
/// dot in a 2 ring of the background ([background], the surface by default), an
/// [area] tint of the hue at 10% under it. Derived: Fluent's charting has
/// a Sparkline; this one is drawn from the tokens to common chart
/// mark specs. Read as [semanticLabel] with where it starts and ends.
///
/// ```dart
/// Fluent2Sparkline(values: const [3, 5, 4, 7, 6, 9], semanticLabel: 'Files shared this week', area: true)
/// ```
class Fluent2Sparkline extends StatelessWidget {
  /// A sparkline of [values].
  const Fluent2Sparkline({
    required this.values,
    this.hue = Fluent2ChartHue.brand,
    this.area = false,
    this.height = 32,
    this.width,
    this.background,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The values, oldest first.
  final List<double> values;

  /// The line's colour.
  final Fluent2ChartHue hue;

  /// Tint the area under the line.
  final bool area;

  /// The sparkline's height.
  final double height;

  /// Its width; null takes the parent's.
  final double? width;

  /// The colour it stands on (the ring round the last point); null is the
  /// surface.
  final Color? background;

  /// What it shows ("Files shared this week").
  final String? semanticLabel;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.charts]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final name = semanticLabel ?? Fluent2Localizations.of(context).trend;
    final spoken = values.isEmpty
        ? name
        : '$name, ${Fluent2Localizations.of(context).fromTo(fluent2Figure(context, values.first), fluent2Figure(context, values.last))}';
    return Semantics(
      label: spoken,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        // Right to left the run starts at the right, as the charts' do; a
        // sparkline has no words, so the picture itself mirrors.
        child: Transform.flip(
          flipX: Directionality.of(context) == TextDirection.rtl,
          child: CustomPaint(
            painter: _SparkPainter(
              values: values,
              color: hue.of(t),
              ground: background ?? t.surface,
              area: area,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(
        EnumProperty<Fluent2ChartHue>(
          'hue',
          hue,
          defaultValue: Fluent2ChartHue.brand,
        ),
      )
      ..add(FlagProperty('area', value: area, ifTrue: 'area'))
      ..add(DoubleProperty('height', height, defaultValue: 32))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(ColorProperty('background', background, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.values,
    required this.color,
    required this.ground,
    required this.area,
  });

  final List<double> values;
  final Color color;
  final Color ground;
  final bool area;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const dot = 4.0;
    const ring = 2.0;
    const inset = dot + ring;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    final w = size.width - inset;
    final h = size.height - inset * 2;
    Offset at(int i) => Offset(
      values.length == 1 ? w : w * i / (values.length - 1),
      inset + h - h * (values[i] - lo) / span,
    );
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    if (area && values.length > 1) {
      final wash = Path.from(line)
        ..lineTo(at(values.length - 1).dx, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(wash, Paint()..color = color.withValues(alpha: 0.1));
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    final end = at(values.length - 1);
    canvas.drawCircle(end, dot + ring, Paint()..color = ground);
    canvas.drawCircle(end, dot, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.color != color ||
      old.ground != ground ||
      old.area != area ||
      !_sameValues(old.values, values);
}

bool _sameValues(List<double> a, List<double> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// One bar of a [Fluent2BarChart]: its axis [label] ("Mon"), its [value]
/// and the text that value is printed and said in ([valueText], "3 h";
/// null prints the number).
///
/// ```dart
/// Fluent2Bar('Mon', 3, valueText: '3 h')
/// ```
@immutable
class Fluent2Bar {
  /// A bar called [label] worth [value].
  const Fluent2Bar(this.label, this.value, {this.valueText});

  /// The bar's name, beside or under it.
  final String label;

  /// The bar's value.
  final double value;

  /// The value's words; null prints [value].
  final String? valueText;
}

/// Vertical bars across categories or days: [bars] grown from one hairline
/// baseline in their [hue] (the brand by default), at most 24 wide with a
/// 4 rounded top; the [highlight]ed one in the full hue and the rest at a
/// lighter tint of it, each value printed over its cap in caption1 (the
/// highlighted one in the first text colour, strong) and each label under the
/// baseline in caption1. With [onHighlight] each bar is a button that
/// picks it. Derived: Fluent's charting has a VerticalBarChart; this one
/// is drawn from the tokens to common chart mark specs. Read as [semanticLabel],
/// then every bar and its value.
///
/// ```dart
/// Fluent2BarChart(semanticLabel: 'Meeting hours this week', highlight: 2, bars: const [Fluent2Bar('Mon', 3), Fluent2Bar('Tue', 5), Fluent2Bar('Wed', 6)])
/// ```
class Fluent2BarChart extends StatelessWidget {
  /// A bar chart of [bars].
  const Fluent2BarChart({
    required this.bars,
    this.highlight,
    this.onHighlight,
    this.hue = Fluent2ChartHue.brand,
    this.height = 160,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The bars, in order.
  final List<Fluent2Bar> bars;

  /// The bar drawn in the full hue; null draws them all full.
  final int? highlight;

  /// Told the bar pressed; null leaves the bars still.
  final ValueChanged<int>? onHighlight;

  /// The bars' colour.
  final Fluent2ChartHue hue;

  /// The whole chart's height, labels included.
  final double height;

  /// What it shows ("Meeting hours this week").
  final String? semanticLabel;

  static String _text(BuildContext context, Fluent2Bar b) =>
      b.valueText ?? fluent2Figure(context, b.value);

  // A figure keeps the word after it ("45 m", "٣٠ د"): a value that takes a
  // second line breaks between them ("4 h" over "45 m"), never between a
  // figure and its unit.
  static final _figureWord = RegExp(r'(\p{Nd}) (?=\S)', unicode: true);

  static String _shown(BuildContext context, Fluent2Bar b) =>
      _text(context, b).replaceAllMapped(_figureWord, (m) => '${m[1]}\u00A0');

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.charts]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// Whether a "Show data table" disclosure under the chart opens its
  /// values as a table for anyone. A screen reader's "Show data table"
  /// opens the table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none
  /// when null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final color = hue.of(t);
    final top = bars.fold<double>(0, (a, b) => math.max(a, b.value));
    final scaler = MediaQuery.textScalerOf(context);
    final line = scaler.scale(t.caption1.fontSize!) * t.caption1.height!;
    // Lines of one height whatever face draws them, so every bar stands on
    // the same base line.
    final strut = StrutStyle.fromTextStyle(t.caption1, forceStrutHeight: true);
    final pick = onHighlight;
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    // As wide as [words] are ever drawn: strong, figures in even widths.
    TextPainter measured(String words, {double max = double.infinity}) =>
        TextPainter(
          text: TextSpan(text: words, style: t.caption1Strong.figuresIn(t)),
          textDirection: direction,
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 2,
        )..layout(maxWidth: max);

    // The bars drawn in a box: the one drawn full (the rest at a tint) is the
    // one picked, else the [highlight]ed one; [ring] the one the keys are on.
    Widget row(int? full, int? ring) => LayoutBuilder(
      builder: (context, box) {
        final n = math.max(1, bars.length);
        final slot = box.maxWidth / n;
        final bar = math.min(24.0, slot * 0.6);

        // Where each bar's words may stand, in pixels from the reading start:
        // centred on it and held inside the chart.
        (double, double) span(int i, double width) {
          final left = math.max(
            0.0,
            math.min(slot * (i + 0.5) - width / 2, box.maxWidth - width),
          );
          return (left, left + width);
        }

        bool apart((double, double) a, (double, double) b, double gap) =>
            a.$2 + gap <= b.$1 || b.$2 + gap <= a.$1;

        // The names as Fluent's charts keep them: 10 clear of each other,
        // from the last back, at an even beat; none is cut. The full bar's
        // is always there, over any it would touch.
        final names = [
          for (final (i, b) in bars.indexed)
            () {
              final p = measured(b.label);
              final at = span(i, p.width);
              p.dispose();
              return at;
            }(),
        ];
        Set<int> every(int k) => {
          for (var i = bars.length - 1; i >= 0; i -= k) i,
        };
        var beat = 1;
        bool clear(Set<int> kept) {
          int? last;
          for (final i in kept) {
            if (last != null && !apart(names[i], names[last], 10)) return false;
            last = i;
          }
          return true;
        }

        while (beat < n && !clear(every(beat))) {
          beat++;
        }
        final named = every(beat);
        if (full != null && full >= 0 && full < bars.length) {
          named
            ..removeWhere((i) => !apart(names[i], names[full], 10))
            ..add(full);
        }

        // Whether every value stands over its own bar, on one line or (a
        // length in Arabic on a phone) on two while the bars keep 48.
        var lines = 1;
        for (final b in bars) {
          final p = measured(_shown(context, b), max: slot);
          if (p.didExceedMaxLines || p.minIntrinsicWidth > slot) {
            lines = 0;
          } else if (lines > 0 && p.computeLineMetrics().length > 1) {
            lines = 2;
          }
          p.dispose();
          if (lines == 0) break;
        }
        if (lines == 2 && box.maxHeight - line * 3 - 12 < 48) lines = 0;
        // Fluent's bars under 16 wide carry no values.
        final bare = bar < 16;
        if (bare) lines = 0;

        final room = math.max(
          0.0,
          box.maxHeight - line * (math.max(1, lines) + 1) - 12,
        );
        double tall(int i) => math.max(
          2,
          top <= 0 ? 0.0 : room * math.max(0, bars[i].value) / top,
        );

        // Where they don't all fit, the values that stand clear of the bars
        // beside them and of each other, the tallest first; the full bar's
        // is always there, lifted over its neighbours. How far over its bar
        // each stands.
        final lifts = <int, double>{};
        if (lines == 0) {
          final placed = <((double, double), double)>[];
          final order = [for (var i = 0; i < bars.length; i++) i]
            ..sort((a, b) => bars[b].value.compareTo(bars[a].value));
          if (full != null && order.remove(full)) order.insert(0, full);
          for (final i in order) {
            if (bare && i != full) continue;
            final p = measured(_shown(context, bars[i]));
            final at = span(i, p.width);
            p.dispose();
            var foot = tall(i);
            for (var j = 0; j < bars.length; j++) {
              final (from, to) = (slot * (j + 0.5), bar / 2);
              if (j != i && !apart(at, (from - to, from + to), 2)) {
                foot = math.max(foot, tall(j));
              }
            }
            if (i != full &&
                (foot > tall(i) ||
                    placed.any(
                      (p) =>
                          !apart(at, p.$1, t.spacing.sNudge) &&
                          (foot - p.$2).abs() < line,
                    ))) {
              continue;
            }
            placed.add((at, foot));
            lifts[i] = foot - tall(i);
          }
        }

        // Words over more than their own bar's room, held inside the chart.
        Widget wide(int i, String words, TextStyle style) => SizedBox(
          height: line,
          child: CustomSingleChildLayout(
            delegate: _OverSlot(
              before: slot * (rtl ? n - 1 - i : i),
              after: slot * (rtl ? i : n - 1 - i),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                words,
                maxLines: 1,
                softWrap: false,
                strutStyle: strut,
                style: style,
              ),
            ),
          ),
        );

        Widget column(int i) {
          final b = bars[i];
          final lit = full == i;
          final rest = full == null ? color : color.withValues(alpha: 0.4);
          final h = tall(i);
          final figures = lit
              ? t.caption1Strong.figuresIn(t).c(t.textPrimary)
              : t.caption1.figuresIn(t).c(t.textSecondary);
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (lines > 0) ...[
                Text(
                  _shown(context, b),
                  maxLines: lines,
                  textAlign: TextAlign.center,
                  strutStyle: strut,
                  style: figures,
                ),
                SizedBox(height: t.spacing.xs),
              ] else if (lifts[i] case final lift?) ...[
                wide(i, _shown(context, b), figures),
                SizedBox(height: t.spacing.xs + lift),
              ],
              // A column with Fluent's small corner all round; nought a
              // 2 px stub on the base line, told from a value missing.
              CustomPaint(
                // Fluent's focus indicator round the bar the keys are on: a
                // 2 stroke of strokeFocus2 outside a 1 stroke of
                // strokeFocus1.
                foregroundPainter: ring == i
                    ? _FocusRing(
                        radius: math.min(t.radiusSmall, h / 2),
                        outer: t.colors.strokeFocus2,
                        inner: t.colors.strokeFocus1,
                      )
                    : null,
                child: Container(
                  width: bar,
                  height: h,
                  decoration: BoxDecoration(
                    color: full == null || lit ? color : rest,
                    borderRadius: BorderRadius.circular(
                      math.min(t.radiusSmall, h / 2),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 1,
                width: double.infinity,
                child: ColoredBox(
                  color: fluent2Step(t, t.colors.neutralStroke2),
                ),
              ),
              SizedBox(height: t.spacing.sNudge),
              if (named.contains(i))
                wide(
                  i,
                  b.label,
                  lit
                      ? t.caption1Strong.c(t.textPrimary)
                      : t.caption1.c(t.textTertiary),
                )
              else
                SizedBox(height: line),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < bars.length; i++)
              Expanded(
                child: pick == null
                    ? column(i)
                    : Fluent2Pressable(
                        onPressed: () => pick(i),
                        semanticLabel: bars[i].label,
                        value: _text(context, bars[i]),
                        selected: highlight == i,
                        child: column(i),
                      ),
              ),
          ],
        );
      },
    );
    final data = [
      RawChartSeries(
        label: semanticLabel ?? '',
        points: [
          for (final (i, b) in bars.indexed)
            RawChartPoint(i.toDouble(), b.value),
        ],
      ),
    ];
    final labels = [for (final b in bars) b.label];
    String say(double v) {
      for (final b in bars) {
        if (b.value == v) return _text(context, b);
      }
      return fluent2Figure(context, v);
    }

    // Its words and, over them, something of its bars.
    final least = line * 2 + 12 + 24;
    return Fluent2ChartTableFrame(
      height: math.max(height, least),
      minHeight: least,
      toggle: showTableToggle,
      table: () => RawChartTable(
        series: data,
        xAxis: RawChartXAxis.band,
        categories: labels,
        formatY: say,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel ?? '',
        cellBuilder: fluent2ChartTableCell,
      ),
      chart: (showTable) => SizedBox(
        height: math.max(height, least),
        child: pick == null
            // ui_core's chart picks a bar (under a pointer or a finger, the
            // keys) and says it: the picked bar is drawn full, as a
            // highlighted one is.
            ? RawChart(
                onShowTable: showTable,
                semanticLabel: semanticLabel ?? '',
                // Every bar and its value, after the chart's name.
                semanticSummary: [
                  for (final b in bars) '${b.label} ${_text(context, b)}',
                ].join(', '),
                series: data,
                xAxis: RawChartXAxis.band,
                categories: labels,
                formatY: say,
                padding: EdgeInsets.zero,
                builder: (context, chart) {
                  final keys = chart.states.contains(WidgetState.focused);
                  final at = chart.active?.index ?? (keys ? 0 : null);
                  return row(at ?? highlight, keys ? at : null);
                },
              )
            : Semantics(
                container: true,
                explicitChildNodes: true,
                label: semanticLabel,
                child: row(highlight, null),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2Bar>('bars', bars))
      ..add(IntProperty('highlight', highlight, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>?>.has('onHighlight', onHighlight),
      )
      ..add(
        EnumProperty<Fluent2ChartHue>(
          'hue',
          hue,
          defaultValue: Fluent2ChartHue.brand,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: 160))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Words wider than their bar's slot, centred on it and held inside the
/// chart: [before] and [after] are the room beside the slot, left and right.
class _OverSlot extends SingleChildLayoutDelegate {
  const _OverSlot({required this.before, required this.after});

  final double before;
  final double after;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: before + constraints.maxWidth + after,
        maxHeight: constraints.maxHeight,
      );

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    math.max(
      -before,
      math.min(
        (size.width - child.width) / 2,
        size.width + after - child.width,
      ),
    ),
    (size.height - child.height) / 2,
  );

  @override
  bool shouldRelayout(_OverSlot old) =>
      old.before != before || old.after != after;
}

/// Fluent's focus indicator round a box: a 1 stroke of [inner] on its edge
/// and a 2 stroke of [outer] outside that, both following its [radius].
class _FocusRing extends CustomPainter {
  const _FocusRing({
    required this.radius,
    required this.outer,
    required this.inner,
  });

  final double radius;
  final Color outer;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          box.inflate(0.5),
          Radius.circular(radius + 0.5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = inner,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(box.inflate(2), Radius.circular(radius + 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = outer,
      );
  }

  @override
  bool shouldRepaint(_FocusRing old) =>
      old.radius != radius || old.outer != outer || old.inner != inner;
}
