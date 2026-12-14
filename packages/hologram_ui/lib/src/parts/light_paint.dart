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

/// The core of light of [color]: its hot white by night; by day its vivid
/// body, as the palette's core is for its light.
Color hologramCoreOf(Color color, {required bool night}) {
  final (_, c, h) = hologramOklchOf(color);
  return night
      ? hologramOklch(0.97, math.min(c * 0.3, 0.03), h)
      : hologramOklch(0.84, (c - 0.005).clamp(0.02, 0.13), h);
}

const Color _white = Color(0xFFFFFFFF);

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

  static Color _alpha(Color c, double a) =>
      c.withValues(alpha: a.clamp(0.0, 1.0));

  /// A line of light along [path] in [color]: by night a bright core in a
  /// soft bloom; by day a deep core with a bright rim of its vivid body and
  /// a haze round it, as a lit tube shows on a lit table. [strength] dims
  /// it (a track at rest), [hot] burns it (a picked line).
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
              _alpha(color, 0.07 * b * strength),
              width + 5.5 * math.min(b, 1.5),
              cap: cap,
            ),
          )
          ..drawPath(
            path,
            _stroke(_alpha(color, 0.2 * b * strength), width + 2.2, cap: cap),
          );
      }
      canvas.drawPath(path, _stroke(_alpha(color, strength), width, cap: cap));
      if (hot) {
        canvas.drawPath(
          path,
          _stroke(
            _alpha(hologramCoreOf(color, night: true), 0.85),
            math.max(0.75, width * 0.45),
            cap: cap,
          ),
        );
      }
      return;
    }
    final vivid = hologramCoreOf(color, night: false);
    if (b > 0) {
      canvas.drawPath(
        path,
        _stroke(
          _alpha(
            Color.lerp(_white, vivid, 0.42)!,
            0.55 * math.min(b, 1.3) * strength,
          ),
          width + (hot ? 7 : 5.5) * math.min(b, 1.3),
          cap: cap,
        ),
      );
    }
    canvas
      ..drawPath(
        path,
        _stroke(
          _alpha(Color.lerp(_white, vivid, 0.6)!, (hot ? 1 : 0.85) * strength),
          width + (hot ? 3.4 : 2.4),
          cap: cap,
        ),
      )
      ..drawPath(path, _stroke(_alpha(color, strength), width, cap: cap));
  }

  /// A plane of light filling [path] in [color], rising from an emitter at
  /// [emitterY] (brightest there, about 40 % dimmer at [farY]) and crossed by
  /// the scan raster on the page's rows: by night added light, by day a
  /// luminous film of the light's vivid body. [fill] is the plane's density,
  /// as a surface's (by day, the film's); [body] by day lays the vivid body
  /// over the film (0.5 and over: dense light). [edge] strokes its outline as
  /// a lit edge, [bloom] haloes it.
  void plane(
    Canvas canvas,
    Path path,
    Color color, {
    required double emitterY,
    required double farY,
    double fill = 0.12,
    double body = 0,
    double edge = 0,
    double bloom = 0,
  }) {
    final night = _night;
    final r = math.min(_raster, 1.6);
    final rise = [0.0, 0.25, 0.5, 0.75, 1.0];
    if (night) {
      final dense = fill * theme.effects.density;
      final near = (dense * (1 - 0.35 * math.min(r, 1))).clamp(0.0, 1.0);
      final far = near * 0.6;
      canvas.drawPath(
        path,
        Paint()
          ..shader = _five(Offset(0, emitterY), Offset(0, farY), [
            for (final t in rise) _alpha(color, near + (far - near) * t),
          ], rise),
      );
      if (r > 0) {
        // The raster's lit rows add light, on the page's grid of whole
        // device pixels.
        final row = _alpha(color, dense * 0.42 * r);
        final none = row.withValues(alpha: 0);
        canvas.drawPath(
          path,
          Paint()
            ..shader = _five(
              Offset.zero,
              Offset(0, pitch),
              [none, row, row, none, none],
              const [0, 0.18, 0.52, 0.7, 1],
            ),
        );
      }
    } else {
      final vivid = hologramCoreOf(color, night: false);
      // The film: more vivid toward its emitter.
      final a = fill.clamp(0.0, 1.0);
      canvas.drawPath(
        path,
        Paint()
          ..shader = _five(Offset(0, emitterY), Offset(0, farY), [
            for (final t in rise)
              _alpha(Color.lerp(_white, vivid, 0.24 - 0.1 * t)!, a),
          ], rise),
      );
      if (body > 0) {
        // The vivid body (or, ink by day, the deep ink), paler toward its
        // far side.
        final solid = theme.colors.inkByDay ? color : vivid;
        canvas.drawPath(
          path,
          Paint()
            ..shader = _five(Offset(0, emitterY), Offset(0, farY), [
              for (final t in rise)
                _alpha(Color.lerp(solid, _white, 0.22 * t)!, body),
            ], rise),
        );
      }
      if (r > 0) {
        // Its scan rows, faintly more vivid.
        final row = _alpha(vivid, 0.16 * r * a + 0.09 * r * body);
        final none = row.withValues(alpha: 0);
        canvas.drawPath(
          path,
          Paint()
            ..shader = _five(
              Offset.zero,
              Offset(0, pitch),
              [row, none, none, row, row],
              const [0, 0.18, 0.52, 0.7, 1],
            ),
        );
      }
    }
    if (bloom > 0 && _bloom > 0) {
      final halo = night
          ? color
          : Color.lerp(_white, hologramCoreOf(color, night: false), 0.42)!;
      canvas.drawPath(
        path,
        _stroke(
          _alpha(halo, (night ? 0.12 : 0.7) * bloom * _bloom),
          night ? 5.5 : 5,
        ),
      );
    }
    if (edge > 0) {
      if (!night) {
        canvas.drawPath(
          path,
          _stroke(
            _alpha(
              Color.lerp(_white, hologramCoreOf(color, night: false), 0.6)!,
              0.8 * edge,
            ),
            3,
          ),
        );
      }
      canvas.drawPath(path, _stroke(_alpha(color, edge), 1));
    }
  }

  /// A dot of light at [centre]: a marker on a line, a scatter's point. Hot
  /// when picked: larger, its core white by night, its vivid body by day.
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
          Paint()..color = _alpha(color, 0.1 * b),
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
      return;
    }
    final vivid = hologramCoreOf(color, night: false);
    if (b > 0) {
      canvas.drawCircle(
        centre,
        r + 3 * math.min(b, 1.3),
        Paint()..color = _alpha(Color.lerp(_white, vivid, 0.42)!, 0.6),
      );
    }
    canvas
      ..drawCircle(
        centre,
        r,
        // At rest filled between the light's pale core and its colour: a
        // pale fill under its rim would read as a ring, not a mark.
        Paint()..color = hot ? vivid : Color.lerp(vivid, color, 0.6)!,
      )
      ..drawCircle(centre, r - 0.6, _stroke(color, 1.2));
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
      strength: lit ? 1 : (_night ? 0.62 : 0.6),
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

/// Draws, once, the kinds of draw the parts' light makes on a touch and not
/// always at rest, in [ink] at the canvas's scale: a browser compiles a
/// program for each kind the first time it meets it, and a first touch that
/// meets one waits for it. [hologramPrimeShapes] calls it. Not exported.
void hologramPrimeParts(Canvas canvas, Color ink) {
  // A plane's film and scan rows: five stops, repeated, on every shape a
  // part lays light on (a mark checked, a dot lit, a share picked).
  final step = ink.withValues(alpha: math.min(1, ink.a + 1 / 255));
  final rows = Paint()
    ..shader = ui.Gradient.linear(
      Offset.zero,
      const Offset(0, 3),
      [ink, step, step, ink, ink],
      const [0, 0.18, 0.52, 0.7, 1],
      TileMode.repeated,
    );
  const box = Rect.fromLTWH(0, 0, 24, 16);
  canvas
    ..drawRect(box, rows)
    ..drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(4)), rows)
    ..drawRRect(
      RRect.fromRectAndRadius(box, const Radius.elliptical(6, 4)),
      rows,
    )
    ..drawCircle(const Offset(8, 8), 6, rows)
    ..drawOval(box, rows)
    ..drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(24, 0)
        ..lineTo(12, 8)
        ..lineTo(24, 16)
        ..lineTo(0, 16)
        ..close(),
      rows,
    );
  // A ring drawn round an oval that is not a circle (a thumb as it moves).
  final ring = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  canvas
    ..drawOval(box, ring)
    ..drawRRect(
      RRect.fromRectAndRadius(box, const Radius.elliptical(6, 4)),
      ring,
    );
  // A dial's lit arc, the size it is drawn, round-capped, short and long,
  // at its widths at rest and held: a long one goes through a larger atlas.
  const dial = Rect.fromLTWH(0, 0, 144, 144);
  for (final width in const [1.35, 3.0, 5.2, 6.4, 8.5, 10.0]) {
    for (final sweep in const [0.6, 1.6, 2.6, 3.6, 4.7]) {
      canvas.drawPath(
        Path()..addArc(dial, 2.36, sweep),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }
}
