import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawChartBounds,
        RawMeterPart,
        RawProgress,
        RawMotion,
        RawPartsMeter,
        RawPartsMeterBar,
        RawPartsMeterDetails,
        RawPartsMeterItem,
        RawWidgetsLocalizations;

import '../../localizations.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../charts/charts.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../../parts/words.dart';

/// How thick a progress bar is.
enum Fluent2ProgressThickness {
  /// 2, the default.
  medium(2),

  /// 4.
  large(4);

  /// A thickness of [height].
  const Fluent2ProgressThickness(this.height);

  /// The thickness.
  final double height;
}

/// The ends of a progress bar.
enum Fluent2ProgressShape {
  /// Rounded, the default.
  rounded,

  /// Square.
  square,
}

/// The colour of a progress bar.
enum Fluent2ProgressColor {
  /// The brand colour, the default.
  brand,

  /// Green.
  success,

  /// Orange.
  warning,

  /// Red.
  error,
}

/// The colour of the empty part.
Color fluent2ProgressTrack(Fluent2ThemeData t) => fluent2Rail(t);

/// The colour of the filled part for [color].
Color fluent2ProgressFill(Fluent2ThemeData t, Fluent2ProgressColor color) {
  final c = t.colors;
  final s = t.sharedColors;
  final (Color fluent, Color ink) = switch (color) {
    Fluent2ProgressColor.brand => (
      c.compoundBrandBackground,
      c.brandForeground1,
    ),
    Fluent2ProgressColor.success => (s.paletteGreenBackground3, t.success),
    Fluent2ProgressColor.warning => (s.paletteDarkOrangeBackground3, t.warning),
    Fluent2ProgressColor.error => (s.paletteRedBackground3, t.danger),
  };
  return t.isDark && color != Fluent2ProgressColor.brand ? ink : fluent;
}

// A progress bar's value is a plain number in every language, as the platforms
// read it.
String _percent(double fraction) => '${(fraction * 100).round()}%';

/// A bar that shows how far something is. Without a [value] it moves, for work
/// of unknown length.
///
/// ```dart
/// Fluent2ProgressBar(value: 0.62, label: Text('Uploading Launch plan.docx'), hint: Text('3 of 5 files'))
/// ```
class Fluent2ProgressBar extends StatefulWidget {
  /// A bar filled to [value] of [max].
  const Fluent2ProgressBar({
    this.value,
    this.max = 1,
    this.thickness = Fluent2ProgressThickness.medium,
    this.shape = Fluent2ProgressShape.rounded,
    this.color = Fluent2ProgressColor.brand,
    this.label,
    this.hint,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(max > 0, 'progress toward a positive max'),
       assert(
         value == null || (value >= 0 && value <= max),
         'progress between none and max',
       );

  /// How far it is, from 0 to [max]; null when that isn't known.
  final double? value;

  /// The value at which the bar is full.
  final double max;

  /// The thickness.
  final Fluent2ProgressThickness thickness;

  /// The ends.
  final Fluent2ProgressShape shape;

  /// The colour.
  final Fluent2ProgressColor color;

  /// The label above the bar.
  final Widget? label;

  /// A small text below the bar, such as "6.2 GB of 10 GB".
  final Widget? hint;

  /// The name for a screen reader; when null [label], or else "Progress".
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.progressBar], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2ProgressBar> createState() => _Fluent2ProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(
        EnumProperty<Fluent2ProgressThickness>(
          'thickness',
          thickness,
          defaultValue: Fluent2ProgressThickness.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2ProgressShape>(
          'shape',
          shape,
          defaultValue: Fluent2ProgressShape.rounded,
        ),
      )
      ..add(
        EnumProperty<Fluent2ProgressColor>(
          'color',
          color,
          defaultValue: Fluent2ProgressColor.brand,
        ),
      )
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Fluent2ProgressBarState extends State<Fluent2ProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );

  // Run from build: iOS's Reduce Motion arrives as a build alone.
  void _sync() {
    final spin = widget.value == null && Fluent2Motion.on(context);
    if (spin && !_slide.isAnimating) {
      _slide.repeat();
    } else if (!spin && _slide.isAnimating) {
      _slide.stop();
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.progressBar],
    child: LimitedBox(maxWidth: 160, child: _buildPart(context)),
  );

  Widget _buildPart(BuildContext context) {
    _sync();
    final t = context.fluent2Theme;
    final w = widget;
    final track = fluent2ProgressTrack(t);
    final fill = fluent2ProgressFill(t, w.color);
    final radius = w.shape == Fluent2ProgressShape.rounded
        ? t.radiusMedium
        : Fluent2Radius.none;
    final v = w.value;
    final fraction = v == null || w.max <= 0
        ? null
        : (v / w.max).clamp(0.0, 1.0).toDouble();
    Widget bar(double? shown) => CustomPaint(
      painter: _BarPainter(
        fraction: shown,
        slide: _slide,
        moving: Fluent2Motion.on(context),
        track: track,
        fill: fill,
        radius: radius,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: SizedBox(height: w.thickness.height, width: double.infinity),
    );
    final Widget drawn = fraction == null
        ? bar(null)
        : TweenAnimationBuilder<double>(
            tween: Tween(end: fraction),
            duration: Fluent2Motion.on(context) && fraction > 0.01
                ? t.motion.slow
                : Duration.zero,
            curve: Curves.ease,
            builder: (context, shown, _) => bar(shown),
          );
    final name =
        w.semanticLabel ??
        fluent2PlainText(w.label) ??
        Fluent2Localizations.of(context).progress;
    final measured = RawProgress(
      value: fraction,
      semanticLabel: name,
      semanticValue: fraction == null ? null : _percent(fraction),
      semanticHint: fluent2PlainText(w.hint),
      builder: (_, _) => drawn,
    );
    if (w.label == null && w.hint == null) return measured;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (w.label != null)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(
                top: t.spacing.xxs,
                bottom: t.spacing.xxs * 2,
              ),
              child: fluent2Text(w.label!, style: t.body1.c(t.textPrimary)),
            ),
          ),
        measured,
        if (w.hint != null)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(top: t.spacing.xxs),
              child: fluent2Text(w.hint!, style: t.caption1.c(t.textTertiary)),
            ),
          ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.fraction,
    required this.slide,
    required this.moving,
    required this.track,
    required this.fill,
    required this.radius,
    required this.rtl,
  }) : super(repaint: fraction == null ? slide : null);

  final double? fraction;
  final Animation<double> slide;
  final bool moving;
  final Color track;
  final Color fill;
  final double radius;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.save();
    canvas.clipRRect(whole);
    canvas.drawRect(Offset.zero & size, Paint()..color = track);
    final f = fraction;
    if (f != null) {
      if (f > 0) {
        final w = size.width * f;
        final rect = rtl
            ? Rect.fromLTWH(size.width - w, 0, w, size.height)
            : Rect.fromLTWH(0, 0, w, size.height);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          Paint()..color = fill,
        );
      }
    } else {
      // A third of the track, its ends fading into it, sliding from one
      // bar's width before the start to past the end. The fill fades out
      // over the track already drawn (the track is see-through in light mode, so
      // it is never laid twice).
      final w = size.width / 3;
      final phase = moving ? slide.value : 0.5;
      final run = -w + phase * (size.width + w);
      final x = rtl ? size.width - w - run : run;
      final rect = Rect.fromLTWH(x, 0, w, size.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()
          ..shader = LinearGradient(
            colors: [
              fill.withValues(alpha: 0),
              fill,
              fill.withValues(alpha: 0),
            ],
            stops: const [0, 0.5, 1],
          ).createShader(rect),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.fraction != fraction ||
      old.track != track ||
      old.fill != fill ||
      old.radius != radius ||
      old.rtl != rtl ||
      old.moving != moving;
}

/// A segment of a [Fluent2SegmentBar].
///
/// ```dart
/// Fluent2SegmentBarPart('Documents', 3.2, valueText: '3.2 GB')
/// ```
@immutable
class Fluent2SegmentBarPart {
  /// A segment with [label] and [value].
  const Fluent2SegmentBarPart(
    this.label,
    this.value, {
    this.labelWidget,
    this.valueText,
    this.hue,
  }) : assert(value >= 0, 'a segment is never negative');

  /// The name, shown in the legend.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// How large the segment is, in the same unit as the others.
  final double value;

  /// The value as text in the legend, such as "3.1 GB".
  final String? valueText;

  /// The colour; the next colour of the charts when null.
  final Fluent2ChartHue? hue;
}

/// A bar that shows how a whole is divided, such as what fills the storage.
///
/// Hovering, a tap or the arrow keys pick a segment and fade the others.
///
/// ```dart
/// Fluent2SegmentBar(semanticLabel: 'Storage', total: 10, segments: const [Fluent2SegmentBarPart('Documents', 3.1, valueText: '3.1 GB'), Fluent2SegmentBarPart('Photos', 2, valueText: '2 GB')])
/// ```
class Fluent2SegmentBar extends StatelessWidget {
  /// A bar with [segments].
  const Fluent2SegmentBar({
    required this.segments,
    this.total,
    this.thickness = 8,
    this.legend = true,
    this.freeLabel,
    this.formatValue,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(total == null || total > 0, 'a positive total'),
       assert(thickness > 0, 'a bar of some thickness');

  /// The segments, in order.
  final List<Fluent2SegmentBarPart> segments;

  /// The whole; the sum of the segments when null. When it is larger, the rest of the bar stays empty.
  final double? total;

  /// The thickness of the bar.
  final double thickness;

  /// Whether there is a legend below the bar.
  final bool legend;

  /// A name for what is left of [total], such as "Free", to show it in the
  /// legend.
  final String? freeLabel;

  /// Writes a value as text, such as "84.2 GB", for segments without a [Fluent2SegmentBarPart.valueText].
  final String Function(double value)? formatValue;

  /// Called with the index of the picked segment, or null for none. The free space has the index after the last one.
  final ValueChanged<int?>? onActivePartChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The colour of the segment at [index].
  Fluent2ChartHue hueAt(int index) =>
      segments[index].hue ??
      Fluent2ChartHue.categorical[index % Fluent2ChartHue.categorical.length];

  String _amount(BuildContext context, double value) {
    for (final segment in segments) {
      if (segment.value == value && segment.valueText != null) {
        return segment.valueText!;
      }
    }
    return formatValue?.call(value) ??
        RawWidgetsLocalizations.of(context)
            .formatDecimal((value * 10).roundToDouble() / 10);
  }

  /// Its style, over [Fluent2ComponentThemes.progressBar], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.progressBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    return RawPartsMeter(
      parts: [
        for (final (i, segment) in segments.indexed)
          RawMeterPart(segment.label, segment.value, color: hueAt(i).of(t)),
      ],
      total: total,
      freeLabel: freeLabel,
      formatValue: (value) => _amount(context, value),
      onActivePartChanged: onActivePartChanged,
      semanticLabel: semanticLabel ?? '',
      motion: RawMotion.timed(duration: t.motion.slow, curve: Curves.ease),
      builder: (context, details) {
        final bar = RawPartsMeterBar(
          child: Padding(
            // More to point at than the track itself.
            padding: EdgeInsets.symmetric(
              vertical: math.max(0, (24 - thickness) / 2),
            ),
            child: Stack(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: details.active == null ? 0 : 1),
                  duration: Fluent2Motion.of(context, t.motion.faster),
                  builder: (context, faded, _) => CustomPaint(
                    size: Size(double.infinity, thickness),
                    painter: _SegmentPainter(
                      shares: [for (final part in details.parts) part.share],
                      colors: [
                        for (final (i, part) in details.parts.indexed)
                          _shade(part.color!, details, i, faded),
                      ],
                      track: _shade(
                        fluent2ProgressTrack(t),
                        details,
                        details.free == null ? null : details.parts.length,
                        faded,
                      ),
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        if (!legend) return bar;
        return RawChartBounds(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              bar,
              Wrap(
                spacing: t.spacing.l,
                runSpacing: t.spacing.xxs,
                children: [
                  for (var i = 0; i < details.parts.length; i++)
                    _entry(context, details, i),
                  if (details.free != null)
                    _entry(context, details, details.parts.length),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // [color] as the bar shows it: fainter while another part is picked.
  static Color _shade(
    Color color,
    RawPartsMeterDetails details,
    int? index,
    double faded,
  ) => details.active == null || details.active == index
      ? color
      : color.withValues(alpha: color.a * (1 - .72 * faded));

  // A part's swatch, name and amount in the key.
  Widget _entry(BuildContext context, RawPartsMeterDetails details, int i) {
    final t = context.fluent2Theme;
    final free = i == details.parts.length;
    final part = free ? details.free! : details.parts[i];
    final picked = details.active == i;
    final swatch = MediaQuery.textScalerOf(context).scale(8);
    return RawPartsMeterItem(
      index: i,
      child: AnimatedOpacity(
        opacity: details.active == null || picked ? 1 : .6,
        duration: Fluent2Motion.of(context, t.motion.faster),
        child: Stack(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: Fluent2Layout.controlExtent(context, 24),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: t.spacing.xs,
                  vertical: t.spacing.xxs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: t.spacing.sNudge,
                  children: [
                    Container(
                      width: swatch,
                      height: swatch,
                      decoration: BoxDecoration(
                        color: free ? fluent2ProgressTrack(t) : part.color,
                        shape: BoxShape.circle,
                        // What is free is an empty place, as in the bar.
                        border: free
                            ? Border.all(
                                color: t.colors.neutralStrokeAccessible,
                              )
                            : null,
                      ),
                    ),
                    Flexible(
                      child: Wrap(
                        spacing: t.spacing.xs,
                        children: [
                          fluent2Text(
                            free
                                ? Text(part.label)
                                : segments[i].labelWidget ?? Text(part.label),
                            style: t.caption1.c(t.textSecondary),
                          ),
                          Text(
                            part.valueText,
                            style: t.caption1Strong
                                .figuresIn(t)
                                .c(t.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (picked && details.states.contains(WidgetState.focused))
              const Positioned.fill(
                child: IgnorePointer(child: Fluent2FocusRing()),
              ),
          ],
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
      ..add(IterableProperty<Fluent2SegmentBarPart>('segments', segments))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(DoubleProperty('thickness', thickness, defaultValue: 8))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'legend: false'))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _SegmentPainter extends CustomPainter {
  _SegmentPainter({
    required this.shares,
    required this.colors,
    required this.track,
    required this.rtl,
  });

  final List<double> shares;
  final List<Color> colors;
  final Color track;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final r = Radius.circular(h / 2);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, r));
    var x = 0.0;
    const gap = 2.0;
    final drawn = <(double, double, Color)>[];
    for (var i = 0; i < shares.length; i++) {
      final w = shares[i] * size.width;
      if (w <= 0) continue;
      drawn.add((x, w, colors[i]));
      x += w;
    }
    final used = x;
    if (used < size.width - 0.5) {
      final start = used == 0 ? 0.0 : used + gap;
      final rest = Rect.fromLTRB(start, 0, size.width, h);
      canvas.drawRect(_flip(rest, size), Paint()..color = track);
    }
    for (final (i, (left, w, color)) in drawn.indexed) {
      final last = i == drawn.length - 1 && used >= size.width - 0.5;
      final right = left + w - (last ? 0 : gap);
      if (right <= left) continue;
      canvas.drawRect(
        _flip(Rect.fromLTRB(left, 0, right, h), size),
        Paint()..color = color,
      );
    }
    canvas.restore();
  }

  Rect _flip(Rect r, Size size) => rtl
      ? Rect.fromLTRB(
          size.width - r.right,
          r.top,
          size.width - r.left,
          r.bottom,
        )
      : r;

  @override
  bool shouldRepaint(_SegmentPainter old) =>
      old.track != track ||
      old.rtl != rtl ||
      !_same(old.shares, shares) ||
      !_same(old.colors, colors);

  static bool _same<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
