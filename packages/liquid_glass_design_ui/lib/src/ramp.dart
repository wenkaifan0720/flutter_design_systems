import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show clampDouble, kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

import 'programs.dart';

/// Gradients that a browser compiles in no time.
///
/// Skia dithers its gradients with a small picture. A shader that reads a picture takes an iPhone's browser a fifth of a second to compile, one
/// that reads none a hundredth, and a page has a dozen of them: one for each way a gradient is cut and edged. These work the dithering out, and
/// one shader draws them all. Each takes what the constructor of [ui.Gradient] with the same name takes.
///
/// Outside a browser, and until the shader has loaded, they are Flutter's own. So is one of more than 64 colours, one with a colour of another
/// space than sRGB, one whose ends lie in one place, and one laid out in perspective.
abstract final class Ramp {
  static const _most = 64;

  /// Whether they are made here. A test may say so.
  static var own = kIsWeb;

  static ui.FragmentProgram? _program;
  static Future<void>? _coming;

  /// Whether the shader is there.
  @visibleForTesting
  static bool get ready => own && _program != null;

  /// Loads the shader, once.
  static Future<void> load() async {
    if (own) await (_coming ??= _load());
  }

  // An app may have a gradient of these and no glass, which would have it loaded. Asked for once: each frame would ask again for one that fails.
  // Not in a test's own time, which stops when the test ends.
  static final _asked = Zone.root.run(load);

  static Future<void> _load() async {
    final asset = '${GlassPrograms.folder}/ramp.frag';
    try {
      // First the file, as for the glass: the engine never asks again for one that failed.
      if (kIsWeb) await rootBundle.load(asset);
      _program = await ui.FragmentProgram.fromAsset(asset);
    } catch (_) {
      // Flutter's own will do until it is asked for again.
      _coming = null;
    }
  }

  /// From [from] to [to].
  static ui.Shader linear(
    Offset from,
    Offset to,
    List<Color> colors, [
    List<double>? stops,
    TileMode tileMode = TileMode.clamp,
    Float64List? matrix4,
  ]) {
    final way = to - from, far = way.distanceSquared;
    return (far == 0
            ? null
            : _made(0, from, way / far, colors, stops, tileMode, matrix4)) ??
        ui.Gradient.linear(
          from,
          to,
          colors,
          stops ?? _evenly(colors),
          tileMode,
          matrix4,
        );
  }

  /// Out from [center] as far as [radius], or from the circle of [focalRadius] round [focal] to that.
  static ui.Shader radial(
    Offset center,
    double radius,
    List<Color> colors, [
    List<double>? stops,
    TileMode tileMode = TileMode.clamp,
    Float64List? matrix4,
    Offset? focal,
    double focalRadius = 0,
  ]) {
    ui.Shader? made;
    if (focal == null || focal == center && focalRadius == 0) {
      if (radius > 0) {
        final measure = Offset(1 / radius, 0);
        made = _made(1, center, measure, colors, stops, tileMode, matrix4);
      }
    } else {
      final way = center - focal,
          far = way.distance,
          most = math.max(far, math.max(radius, focalRadius));
      if (most > 0 && (far > 0 || radius != focalRadius)) {
        made = _made(
          3,
          focal,
          far == 0 ? Offset(1 / most, 0) : way / (far * most),
          colors,
          stops,
          tileMode,
          matrix4,
          (focalRadius / most, (radius - focalRadius) / most, far / most),
        );
      }
    }
    return made ??
        ui.Gradient.radial(
          center,
          radius,
          colors,
          stops ?? _evenly(colors),
          tileMode,
          matrix4,
          focal,
          focalRadius,
        );
  }

  /// Round [center] from [startAngle] to [endAngle].
  static ui.Shader sweep(
    Offset center,
    List<Color> colors, [
    List<double>? stops,
    TileMode tileMode = TileMode.clamp,
    double startAngle = 0,
    double endAngle = math.pi * 2,
    Float64List? matrix4,
  ]) {
    final turn = endAngle - startAngle;
    return (turn <= 0
            ? null
            : _made(
                2,
                center,
                const Offset(1, 0),
                colors,
                stops,
                tileMode,
                matrix4,
                (1 / turn, (math.pi - startAngle) / turn, 0),
              )) ??
        ui.Gradient.sweep(
          center,
          colors,
          stops ?? _evenly(colors),
          tileMode,
          startAngle,
          endAngle,
          matrix4,
        );
  }

  // Flutter's own asks for the stops of more than two colours.
  static List<double>? _evenly(List<Color> colors) => colors.length < 3
      ? null
      : [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];

  // One whose own measure begins at [from] and has [measure] for the way across, as long as one point is in it. What it is measured by there says
  // the kind (see the shader).
  static ui.Shader? _made(
    double kind,
    Offset from,
    Offset measure,
    List<Color> colors,
    List<double>? stops,
    TileMode tileMode,
    Float64List? matrix4, [
    (double, double, double) how = (0, 0, 0),
  ]) {
    if (!own) return null;
    final program = _program, many = colors.length;
    if (program == null) {
      unawaited(_asked);
      return null;
    }
    if (many < 2 ||
        many > _most ||
        stops != null && stops.length != many ||
        colors.any((c) => c.colorSpace != ui.ColorSpace.sRGB)) {
      return null;
    }
    final back = _back(matrix4);
    if (back == null) return null;
    final (ax, ay, a, bx, by, b) = back;
    final c = measure.dx,
        s = measure.dy,
        x = a - from.dx,
        y = b - from.dy,
        shader = program.fragmentShader();
    var i = 0;
    void put(double v) => shader.setFloat(i++, v);
    put(c * ax + s * bx);
    put(c * ay + s * by);
    put(c * x + s * y);
    put(kind);
    put(c * bx - s * ax);
    put(c * by - s * ay);
    put(c * y - s * x);
    put(tileMode.index.toDouble());
    put(how.$1);
    put(how.$2);
    put(how.$3);
    put(
      WidgetsBinding
              .instance
              .platformDispatcher
              .implicitView
              ?.devicePixelRatio ??
          1,
    );
    put(many.toDouble());
    // One below the one before it counts as that, as with Skia, and none lies beyond the ends.
    var last = 0.0;
    for (var k = 0; k < many; k++) {
      put(last = clampDouble(stops?[k] ?? k / (many - 1), last, 1));
    }
    i += _most - many;
    for (final c in colors) {
      put(c.r);
      put(c.g);
      put(c.b);
      put(c.a);
    }
    return shader;
  }

  // The way back through [m]: what x and y add to the place across, and what is there without them, then the same downwards. None where [m] can't be
  // gone back through, or lays things out in perspective.
  static (double, double, double, double, double, double)? _back(
    Float64List? m,
  ) {
    if (m == null) return (1, 0, 0, 0, 1, 0);
    final w = m[15], area = m[0] * m[5] - m[4] * m[1];
    if (m[3] != 0 || m[7] != 0 || w == 0 || area == 0 || !area.isFinite) {
      return null;
    }
    return (
      w * m[5] / area,
      -w * m[4] / area,
      (m[4] * m[13] - m[5] * m[12]) / area,
      -w * m[1] / area,
      w * m[0] / area,
      (m[1] * m[12] - m[0] * m[13]) / area,
    );
  }
}

/// A [LinearGradient] that costs an iPhone's browser little.
///
/// It takes the same and looks the same. A browser compiles a shader for each way in which one of Flutter's own is cut and edged, and on an iPhone
/// the page stands still for up to a third of a second each time. This one takes a small shader of the package's. In an app for a phone or a
/// desktop it is Flutter's own.
///
/// ```dart
/// DecoratedBox(
///   decoration: const BoxDecoration(
///     gradient: GlassLinearGradient(
///       begin: Alignment.topCenter,
///       end: Alignment.bottomCenter,
///       colors: [Color(0xFF3478F6), Color(0xFF30B0C7)],
///     ),
///   ),
///   child: child,
/// )
/// ```
///
/// [GlassRadialGradient] and [GlassSweepGradient] are the same for the other two. In a painter of your own take the [Paint.shader] from
/// [createShader]. It turns into another gradient as Flutter's does, and stays one of these if the other is one too.
class GlassLinearGradient extends LinearGradient {
  /// From [begin] to [end].
  const GlassLinearGradient({
    super.begin,
    super.end,
    required super.colors,
    super.stops,
    super.tileMode,
    super.transform,
  });

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) => Ramp.own
      ? Ramp.linear(
          begin.resolve(textDirection).withinRect(rect),
          end.resolve(textDirection).withinRect(rect),
          colors,
          stops,
          tileMode,
          transform?.transform(rect, textDirection: textDirection)?.storage,
        )
      : super.createShader(rect, textDirection: textDirection);

  // What it turns into on the way to another one is drawn the same way.
  @override
  GlassLinearGradient scale(double factor) => _of(super.scale(factor));

  @override
  GlassLinearGradient withOpacity(double opacity) =>
      _of(super.withOpacity(opacity));

  @override
  GlassLinearGradient fromColor(Color color) => _of(super.fromColor(color));

  @override
  Gradient? lerpFrom(Gradient? a, double t) => _between(super.lerpFrom(a, t));

  @override
  Gradient? lerpTo(Gradient? b, double t) => _between(super.lerpTo(b, t));

  static Gradient? _between(Gradient? it) =>
      it is LinearGradient ? _of(it) : it;

  static GlassLinearGradient _of(LinearGradient it) => GlassLinearGradient(
    begin: it.begin,
    end: it.end,
    colors: it.colors,
    stops: it.stops,
    tileMode: it.tileMode,
    transform: it.transform,
  );
}

/// A [RadialGradient] that costs an iPhone's browser little, as a [GlassLinearGradient] does.
class GlassRadialGradient extends RadialGradient {
  /// Out from [center] as far as [radius].
  const GlassRadialGradient({
    super.center,
    super.radius,
    required super.colors,
    super.stops,
    super.tileMode,
    super.focal,
    super.focalRadius,
    super.transform,
  });

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) => Ramp.own
      ? Ramp.radial(
          center.resolve(textDirection).withinRect(rect),
          radius * rect.shortestSide,
          colors,
          stops,
          tileMode,
          transform?.transform(rect, textDirection: textDirection)?.storage,
          focal?.resolve(textDirection).withinRect(rect),
          focalRadius * rect.shortestSide,
        )
      : super.createShader(rect, textDirection: textDirection);

  @override
  GlassRadialGradient scale(double factor) => _of(super.scale(factor));

  @override
  GlassRadialGradient withOpacity(double opacity) =>
      _of(super.withOpacity(opacity));

  @override
  GlassRadialGradient fromColor(Color color) => _of(super.fromColor(color));

  @override
  Gradient? lerpFrom(Gradient? a, double t) => _between(super.lerpFrom(a, t));

  @override
  Gradient? lerpTo(Gradient? b, double t) => _between(super.lerpTo(b, t));

  static Gradient? _between(Gradient? it) =>
      it is RadialGradient ? _of(it) : it;

  static GlassRadialGradient _of(RadialGradient it) => GlassRadialGradient(
    center: it.center,
    radius: it.radius,
    colors: it.colors,
    stops: it.stops,
    tileMode: it.tileMode,
    focal: it.focal,
    focalRadius: it.focalRadius,
    transform: it.transform,
  );
}

/// A [SweepGradient] that costs an iPhone's browser little, as a [GlassLinearGradient] does.
class GlassSweepGradient extends SweepGradient {
  /// Round [center] from [startAngle] to [endAngle].
  const GlassSweepGradient({
    super.center,
    super.startAngle,
    super.endAngle,
    required super.colors,
    super.stops,
    super.tileMode,
    super.transform,
  });

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) => Ramp.own
      ? Ramp.sweep(
          center.resolve(textDirection).withinRect(rect),
          colors,
          stops,
          tileMode,
          startAngle,
          endAngle,
          transform?.transform(rect, textDirection: textDirection)?.storage,
        )
      : super.createShader(rect, textDirection: textDirection);

  @override
  GlassSweepGradient scale(double factor) => _of(super.scale(factor));

  @override
  GlassSweepGradient withOpacity(double opacity) =>
      _of(super.withOpacity(opacity));

  @override
  GlassSweepGradient fromColor(Color color) => _of(super.fromColor(color));

  @override
  Gradient? lerpFrom(Gradient? a, double t) => _between(super.lerpFrom(a, t));

  @override
  Gradient? lerpTo(Gradient? b, double t) => _between(super.lerpTo(b, t));

  static Gradient? _between(Gradient? it) => it is SweepGradient ? _of(it) : it;

  static GlassSweepGradient _of(SweepGradient it) => GlassSweepGradient(
    center: it.center,
    startAngle: it.startAngle,
    endAngle: it.endAngle,
    colors: it.colors,
    stops: it.stops,
    tileMode: it.tileMode,
    transform: it.transform,
  );
}
