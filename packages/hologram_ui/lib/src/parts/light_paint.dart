import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import '../theme/oklch.dart';
import '../theme/theme.dart';

// Light drawn in plain paint, for the marks the shader's rounded shapes do
// not cover: a chart's lines and dots, a ring's arcs, a dial's ticks. It
// speaks the material's vocabulary (a faint plane crossed by the scan raster
// and brightest at its emitter, a bright edge, a soft bloom, a hot core by
// night; a pale film, ink lines and a pale halo by day) in a handful of
// draws: path strokes with round ends, path fills with a five-stop gradient,
// and filled circles. None of it is exported.

/// An sRGB colour as OKLCH: lightness 0 to 1, chroma, hue in degrees.
(double, double, double) hologramOklchOf(Color color) {
  double lin(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(color.r), g = lin(color.g), b = lin(color.b);
  double cbrt(double x) => x <= 0 ? 0 : math.exp(math.log(x) / 3);
  final l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  final lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s;
  final a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
  final bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
  final chroma = math.sqrt(a * a + bb * bb);
  final hue = (math.atan2(bb, a) * 180 / math.pi + 360) % 360;
  return (lightness, chroma, hue);
}

/// The hue turns a chart's series take from the light: the light itself,
/// then hues far round the circle from it and from each other.
const List<double> _seriesTurns = [0, 115, -115, 180, 57];

/// The series colours of a chart in [colors]: the palette's light first,
/// then its lightness and chroma turned to other hues, so an app's own light
/// carries through every series.
List<Color> hologramSeriesColors(HologramColors colors) {
  final (l, c, h) = hologramOklchOf(colors.light);
  return [
    for (final turn in _seriesTurns)
      turn == 0
          ? colors.light
          : _atHue(colors.isNight, l, math.max(c, 0.09), (h + turn) % 360),
  ];
}

Color _atHue(bool night, double l, double c, double h) =>
    hologramOklch(night ? hologramNightLightness(h, c) : l, c, h);

/// The core of light of [color]: its hot white by night, its pale film by
/// day, as the palette's core is for its light.
Color hologramCoreOf(Color color, {required bool night}) {
  final (_, c, h) = hologramOklchOf(color);
  return night
      ? hologramOklch(0.97, math.min(c * 0.3, 0.03), h)
      : hologramOklch(0.84, math.max(c * 0.75, 0.02), h);
}

/// Plain-paint light in a theme: lines, planes and dots that read as the
/// material does.
class HologramPen {
  /// A pen for [theme] at [devicePixelRatio].
  HologramPen(this.theme, {this.devicePixelRatio = 1});

  /// The theme.
  final HologramThemeData theme;

  /// Device pixels per logical pixel: the raster's rows are whole device
  /// pixels, as the shader's are.
  final double devicePixelRatio;

  bool get _night => theme.isNight;

  double get _bloom => theme.effects.bloom.clamp(0.0, 2.0);

  double get _raster => theme.effects.raster.clamp(0.0, 2.0);

  /// The raster's pitch in logical pixels: 3, in whole device pixels.
  double get pitch {
    final px = math.max(2.0, (3 * devicePixelRatio).roundToDouble());
    return px / devicePixelRatio;
  }

  static Paint _stroke(Color color, double width, {StrokeCap? cap}) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap ?? StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// A line of light along [path] in [color]: a bright core with a soft
  /// bloom by night, an ink line on a pale halo by day. [strength] dims it
  /// (a track at rest), [hot] whitens its core (a picked line).
  void line(
    Canvas canvas,
    Path path,
    Color color, {
    double width = 1.75,
    double strength = 1,
    bool hot = false,
    StrokeCap? cap,
  }) {
    final b = _bloom;
    if (_night) {
      if (b > 0) {
        canvas
          ..drawPath(
            path,
            _stroke(
              color.withValues(alpha: (0.07 * b * strength).clamp(0.0, 1.0)),
              width + 5.5 * math.min(b, 1.5),
              cap: cap,
            ),
          )
          ..drawPath(
            path,
            _stroke(
              color.withValues(alpha: (0.2 * b * strength).clamp(0.0, 1.0)),
              width + 2.2,
              cap: cap,
            ),
          );
      }
      canvas.drawPath(
        path,
        _stroke(
          color.withValues(alpha: strength.clamp(0.0, 1.0)),
          width,
          cap: cap,
        ),
      );
      if (hot) {
        canvas.drawPath(
          path,
          _stroke(
            hologramCoreOf(color, night: true).withValues(alpha: 0.85),
            math.max(0.75, width * 0.45),
            cap: cap,
          ),
        );
      }
    } else {
      if (b > 0) {
        canvas.drawPath(
          path,
          _stroke(
            hologramCoreOf(color, night: false).withValues(
              alpha: (0.55 * math.min(b, 1.3) * strength).clamp(0.0, 1.0),
            ),
            width + (hot ? 5 : 3.5),
            cap: cap,
          ),
        );
      }
      canvas.drawPath(
        path,
        _stroke(
          color.withValues(alpha: strength.clamp(0.0, 1.0)),
          hot ? width + 0.5 : width,
          cap: cap,
        ),
      );
    }
  }

  /// A plane of light filling [path] in [color], rising from an emitter at
  /// [emitterY] (brightest there, about 40 % dimmer at [farY]) and crossed by
  /// the scan raster on the page's rows. [fill] is the plane's density, as a
  /// surface's; [edge] strokes its outline as a lit edge.
  void plane(
    Canvas canvas,
    Path path,
    Color color, {
    required double emitterY,
    required double farY,
    double fill = 0.12,
    double edge = 0,
    double bloom = 0,
  }) {
    final night = _night;
    final r = _raster;
    final base = night
        ? color
        : Color.lerp(
            const Color(0xFFFFFFFF),
            hologramCoreOf(color, night: false),
            0.16,
          )!;
    final dense = night ? fill * theme.effects.density : fill;
    final near = (dense * (1 - 0.35 * math.min(r, 1))).clamp(0.0, 1.0);
    final far = near * 0.6;
    // The rise: a five-stop gradient from the emitter to the far side.
    canvas.drawPath(
      path,
      Paint()
        ..shader = _five(
          Offset(0, emitterY),
          Offset(0, farY),
          [
            base.withValues(alpha: near),
            base.withValues(alpha: near * 0.9),
            base.withValues(alpha: (near + far) / 2),
            base.withValues(alpha: far * 1.05),
            base.withValues(alpha: far),
          ],
          const [0, 0.25, 0.5, 0.75, 1],
        ),
    );
    if (!night) {
      // By day the film carries a faint wash of the light's ink.
      final ink = (fill * 0.18).clamp(0.0, 0.2);
      canvas.drawPath(
        path,
        Paint()
          ..shader = _five(
            Offset(0, emitterY),
            Offset(0, farY),
            [
              color.withValues(alpha: ink),
              color.withValues(alpha: ink * 0.92),
              color.withValues(alpha: ink * 0.8),
              color.withValues(alpha: ink * 0.7),
              color.withValues(alpha: ink * 0.65),
            ],
            const [0, 0.25, 0.5, 0.75, 1],
          ),
      );
    }
    if (r > 0) {
      // The raster: by night its lit rows add light; by day its dark rows
      // are a faint ink. On the page's grid of whole device pixels.
      final row = night
          ? color.withValues(
              alpha: (dense * 0.42 * math.min(r, 1.6)).clamp(0.0, 1.0),
            )
          : color.withValues(alpha: (0.07 * math.min(r, 1.6)).clamp(0.0, 1.0));
      final none = row.withValues(alpha: 0);
      final p = pitch;
      canvas.drawPath(
        path,
        Paint()
          ..shader = _five(
            Offset.zero,
            Offset(0, p),
            night ? [none, row, row, none, none] : [row, none, none, row, row],
            const [0, 0.18, 0.52, 0.7, 1],
          ),
      );
    }
    if (bloom > 0 && _bloom > 0) {
      final halo = night ? color : hologramCoreOf(color, night: false);
      canvas.drawPath(
        path,
        _stroke(
          halo.withValues(
            alpha: ((night ? 0.12 : 0.5) * bloom * _bloom).clamp(0.0, 1.0),
          ),
          night ? 5.5 : 4,
        ),
      );
    }
    if (edge > 0) {
      canvas.drawPath(
        path,
        _stroke(color.withValues(alpha: edge.clamp(0.0, 1.0)), 1),
      );
    }
  }

  /// A dot of light at [centre]: a marker on a line, a scatter's point. Hot
  /// when picked: larger, its core white by night, solid ink by day.
  void dot(
    Canvas canvas,
    Offset centre,
    Color color, {
    double radius = 3,
    bool hot = false,
  }) {
    final b = _bloom;
    final r = hot ? radius + 1.5 : radius;
    if (_night) {
      if (b > 0) {
        canvas.drawCircle(
          centre,
          r + 3.5 * math.min(b, 1.5),
          Paint()..color = color.withValues(alpha: (0.1 * b).clamp(0.0, 1.0)),
        );
      }
      canvas
        ..drawCircle(
          centre,
          r,
          Paint()..color = color.withValues(alpha: hot ? 0.55 : 0.32),
        )
        ..drawCircle(centre, r - 0.6, _stroke(color, 1.2));
      if (hot) {
        canvas.drawCircle(
          centre,
          r * 0.45,
          Paint()..color = hologramCoreOf(color, night: true),
        );
      }
    } else {
      final film = hologramCoreOf(color, night: false);
      if (b > 0) {
        canvas.drawCircle(
          centre,
          r + 2.5,
          Paint()..color = film.withValues(alpha: 0.55),
        );
      }
      canvas
        ..drawCircle(
          centre,
          r,
          Paint()
            ..color = hot
                ? color
                : Color.lerp(const Color(0xFFFFFFFF), film, 0.5)!,
        )
        ..drawCircle(centre, r - 0.6, _stroke(color, 1.2));
    }
  }

  /// An emitter line from [a] to [b]: the line light is projected from, as a
  /// surface's base, brighter while [lit] (a chart with the keyboard's
  /// focus).
  void emitter(
    Canvas canvas,
    Offset a,
    Offset b,
    Color color, {
    bool lit = false,
  }) {
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy);
    line(
      canvas,
      path,
      color,
      width: 1,
      strength: lit ? 1 : (_night ? 0.62 : 0.55),
      cap: StrokeCap.butt,
    );
  }

  static ui.Shader _five(
    Offset from,
    Offset to,
    List<Color> colors,
    List<double> stops,
  ) => ui.Gradient.linear(from, to, colors, stops, TileMode.repeated);
}

/// Paints plain-paint light with [painter], in the coordinates the shader's
/// surfaces use (the paint offset added), so a plane's raster rows fall on
/// the same page rows as theirs. Takes the hits over its box, so a chart's
/// gestures reach it anywhere.
class HologramLightPaint extends LeafRenderObjectWidget {
  /// Light painted by [painter] over this box.
  const HologramLightPaint({super.key, required this.painter});

  /// Paints in the rect given, with a pen for the theme.
  final void Function(Canvas canvas, Rect rect, HologramPen pen) painter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderHologramLightPaint(
        painter,
        HologramPen(
          HologramTheme.of(context),
          devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        ),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderHologramLightPaint renderObject,
  ) {
    renderObject
      ..painter = painter
      ..pen = HologramPen(
        HologramTheme.of(context),
        devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
      );
  }
}

/// The render object of [HologramLightPaint]. Not exported.
class RenderHologramLightPaint extends RenderBox {
  /// Paints with [_painter] and [_pen].
  RenderHologramLightPaint(this._painter, this._pen);

  void Function(Canvas canvas, Rect rect, HologramPen pen) _painter;
  set painter(void Function(Canvas canvas, Rect rect, HologramPen pen) v) {
    if (identical(v, _painter)) return;
    _painter = v;
    markNeedsPaint();
  }

  HologramPen _pen;
  set pen(HologramPen v) {
    _pen = v;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    _painter(context.canvas, offset & size, _pen);
  }
}
