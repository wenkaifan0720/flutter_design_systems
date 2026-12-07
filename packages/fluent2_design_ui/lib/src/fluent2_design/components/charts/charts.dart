import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../parts/presets.g.dart' show fluent2SharedDark, fluent2SharedLight;
import '../../localizations.dart';
import '../../parts/figure.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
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
    Color? background,
    @Deprecated(
      'Use background. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    Color? ground,
    this.semanticLabel,
    this.style,
    super.key,
  }) : background = background ?? ground;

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

  /// The same as [background].
  @Deprecated('Use background. This was deprecated in fluent2_design_ui 4.1.0.')
  Color? get ground => background;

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
        : '$name, from ${fluent2Figure(context, values.first)} to '
              '${fluent2Figure(context, values.last)}';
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

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final color = hue.of(t);
    final rest = highlight == null ? color : color.withValues(alpha: 0.4);
    final top = bars.fold<double>(0, (a, b) => math.max(a, b.value));
    final scaler = MediaQuery.textScalerOf(context);
    final line = scaler.scale(t.caption1.fontSize!) * t.caption1.height!;
    final pick = onHighlight;
    final spoken = [
      ?semanticLabel,
      for (final b in bars) '${b.label} ${_text(context, b)}',
    ].join(', ');
    final direction = Directionality.of(context);
    int valueLines(double width) {
      for (final b in bars) {
        // Set as the widest a value is drawn: strong, with tabular figures.
        final painter = TextPainter(
          text: TextSpan(
            text: _shown(context, b),
            style: t.caption1Strong.figuresIn(t),
          ),
          textDirection: direction,
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 1,
        )..layout();
        final wide = painter.width > width;
        painter.dispose();
        if (wide) return 2;
      }
      return 1;
    }

    Widget column(int i) {
      final b = bars[i];
      final lit = highlight == i;
      return LayoutBuilder(
        builder: (context, box) {
          // A value too wide for its column (a length in Arabic on a phone)
          // takes a second line, whole; every column then keeps two lines
          // for its value, so the bars stand on one scale.
          final lines = valueLines(box.maxWidth);
          final room = math.max(0.0, box.maxHeight - line * (lines + 1) - 12);
          final h = top <= 0 ? 0.0 : room * math.max(0, b.value) / top;
          final width = math.min(24.0, box.maxWidth * 0.6);
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                _shown(context, b),
                maxLines: lines,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: lit
                    ? t.caption1Strong.figuresIn(t).c(t.textPrimary)
                    : t.caption1.figuresIn(t).c(t.textSecondary),
              ),
              SizedBox(height: t.spacing.xs),
              Container(
                width: width,
                height: h,
                decoration: BoxDecoration(
                  color: highlight == null || lit ? color : rest,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(t.radiusMedium),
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
              Text(
                b.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: lit
                    ? t.caption1Strong.c(t.textPrimary)
                    : t.caption1.c(t.textTertiary),
              ),
            ],
          );
        },
      );
    }

    final row = Row(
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
    return SizedBox(
      height: height,
      child: pick == null
          ? Semantics(label: spoken, excludeSemantics: true, child: row)
          : Semantics(
              container: true,
              explicitChildNodes: true,
              label: semanticLabel,
              child: row,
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
