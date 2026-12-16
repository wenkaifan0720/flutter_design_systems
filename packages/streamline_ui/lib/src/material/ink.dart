// What Streamline's rounded shapes are filled with, and the drawing of them:
// with the canvas's own calls, or on the web through one shader program.
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// What a shape is filled or stroked with: a colour, or a gradient of at most
/// eight.
@immutable
class Ink {
  /// One colour.
  Ink(Color color)
    : this._(Offset.zero, Offset.zero, [color], const [0], round: false);

  /// A gradient from [from] to [to]; [stops] are even when null.
  Ink.along(Offset from, Offset to, List<Color> colors, [List<double>? stops])
    : this._(from, to, colors, stops ?? _even(colors.length), round: false);

  /// A gradient round [center], out to [radii] across and down.
  Ink.round(
    Offset center,
    Size radii,
    List<Color> colors, [
    List<double>? stops,
  ]) : this._(
         center,
         Offset(radii.width, radii.height),
         colors,
         stops ?? _even(colors.length),
         round: true,
       );

  const Ink._(
    this._a,
    this._b,
    this._colors,
    this._stops, {
    required this.round,
  }) : assert(_colors.length <= 8 && _colors.length == _stops.length);

  /// Whether it is a gradient round a point.
  final bool round;

  final Offset _a, _b;
  final List<Color> _colors;
  final List<double> _stops;

  static List<double> _even(int n) => [
    for (var i = 0; i < n; i++) n == 1 ? 0 : i / (n - 1),
  ];

  /// The canvas's own paint.
  Paint get paint {
    if (_colors.length == 1) return Paint()..color = _colors.single;
    if (!round) {
      return Paint()..shader = ui.Gradient.linear(_a, _b, _colors, _stops);
    }
    if (_b.dx == _b.dy) {
      return Paint()..shader = ui.Gradient.radial(_a, _b.dx, _colors, _stops);
    }
    return Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        1,
        _colors,
        _stops,
        TileMode.clamp,
        (Matrix4.translationValues(
          _a.dx,
          _a.dy,
          0,
        )..scaleByDouble(_b.dx, _b.dy, 1, 1)).storage,
      );
  }
}

/// A shape the parts are made of.
@immutable
class Outline {
  /// A box with round corners.
  Outline.round(RRect r)
    : this._box(
        r,
        // A part squeezed to nothing deflates to a box turned inside out.
        r.width > 0 && r.height > 0
            ? r.scaleRadii()
            : RRect.fromRectAndRadius(r.outerRect, Radius.zero),
      );

  Outline._box(RRect this._rrect, RRect r)
    : bounds = r.outerRect,
      _kind = 0,
      _numbers = [
        ...[r.left, r.top, r.right, r.bottom],
        ...[r.tlRadiusX, r.trRadiusX, r.brRadiusX, r.blRadiusX],
      ];

  /// A facet: four corners, one after the other round it.
  factory Outline.facet(Offset a, Offset b, Offset c, Offset d) {
    // The program takes them clockwise.
    final ac = c - a, bd = d - b;
    if (ac.dx * bd.dy < ac.dy * bd.dx) (b, d) = (d, b);
    return Outline._facet(
      Rect.fromPoints(a, b).expandToInclude(Rect.fromPoints(c, d)),
      [a.dx, a.dy, b.dx, b.dy, c.dx, c.dy, d.dx, d.dy],
    );
  }

  const Outline._facet(this.bounds, this._numbers) : _rrect = null, _kind = 1;

  /// A dialog's crest in [r]: a flat top a little under half as wide as its
  /// foot, and flanks that sweep out to it.
  Outline.crest(Rect r)
    : _rrect = null,
      bounds = r,
      _kind = 2,
      _numbers = [r.left, r.top, r.right, r.bottom, 0, 0, 0, 0];

  /// What it fits in.
  final Rect bounds;

  final RRect? _rrect;
  final double _kind;
  final List<double> _numbers;

  void _draw(Canvas c, Paint paint) {
    final round = _rrect;
    if (round != null) return c.drawRRect(round, paint);
    final n = _numbers;
    if (_kind == 1) {
      c.drawPath(
        Path()
          ..moveTo(n[0], n[1])
          ..lineTo(n[2], n[3])
          ..lineTo(n[4], n[5])
          ..lineTo(n[6], n[7])
          ..close(),
        paint,
      );
      return;
    }
    final Rect(:left, :top, :right, :bottom) = bounds;
    final u = bounds.width / 140;
    c.drawPath(
      Path()
        ..moveTo(left, bottom)
        ..cubicTo(left + 16 * u, bottom, left + 22 * u, top, left + 38 * u, top)
        ..lineTo(right - 38 * u, top)
        ..cubicTo(right - 22 * u, top, right - 16 * u, bottom, right, bottom)
        ..close(),
      paint,
    );
  }
}

/// The drawing of the parts' shapes and their shadows.
extension Inking on Canvas {
  /// [o] filled with [ink], or its outline [stroke] wide; only what is inside
  /// [within] shows.
  void shape(
    Outline o,
    Ink ink, {
    double? stroke,
    RRect? within,
    BlendMode blendMode = BlendMode.srcOver,
  }) {
    final shaders = InkShaders._current;
    if (shaders != null) {
      return shaders._draw(
        this,
        o,
        ink,
        stroke: stroke,
        within: within,
        blendMode: blendMode,
      );
    }
    final paint = ink.paint..blendMode = blendMode;
    if (stroke != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
    }
    _inside(within, () => o._draw(this, paint));
  }

  /// [r] filled with [ink], as [shape].
  void rrect(
    RRect r,
    Ink ink, {
    double? stroke,
    RRect? within,
    BlendMode blendMode = BlendMode.srcOver,
  }) => shape(
    Outline.round(r),
    ink,
    stroke: stroke,
    within: within,
    blendMode: blendMode,
  );

  /// [r] filled with [ink], as [shape].
  void rect(Rect r, Ink ink, {RRect? within}) {
    if (InkShaders._current == null) {
      return _inside(within, () => drawRect(r, ink.paint));
    }
    // All inside [within], its edges are its own, as the canvas draws them.
    final round = within?.inflate(0.01);
    final whole =
        round != null &&
        round.contains(r.topLeft) &&
        round.contains(r.topRight) &&
        round.contains(r.bottomLeft) &&
        round.contains(r.bottomRight);
    rrect(
      RRect.fromRectAndRadius(r, Radius.zero),
      ink,
      within: whole ? null : within,
    );
  }

  /// A disc of [radius] round [o], as [shape].
  void disc(
    Offset o,
    double radius,
    Ink ink, {
    double? stroke,
    RRect? within,
  }) => rrect(
    RRect.fromRectAndRadius(
      Rect.fromCircle(center: o, radius: radius),
      Radius.circular(radius),
    ),
    ink,
    stroke: stroke,
    within: within,
  );

  /// [o] blurred by [sigma], in [color].
  void blurred(Outline o, double sigma, Color color) {
    if (color.a == 0) return;
    final shaders = InkShaders._current;
    if (shaders != null) {
      return shaders._draw(this, o, Ink(color), sigma: sigma);
    }
    o._draw(
      this,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
    );
  }

  /// What surrounds [mouth] blurred by [sigma] over the inside of [r], in
  /// [color]: a recess's shade.
  void recess(RRect r, RRect mouth, double sigma, Color color) {
    if (color.a == 0) return;
    final shaders = InkShaders._current;
    if (shaders != null) {
      return shaders._draw(
        this,
        Outline.round(mouth),
        Ink(color),
        sigma: -sigma,
        within: r,
      );
    }
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(r.outerRect.inflate(sigma * 4))
      ..addRRect(mouth);
    _inside(
      r,
      () => drawPath(
        ring,
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
      ),
    );
  }

  void _inside(RRect? within, VoidCallback draw) {
    if (within == null) return draw();
    save();
    clipRRect(within);
    draw();
    restore();
  }
}

/// A [CustomPaint] whose painters draw with [Inking]: on the web through
/// [InkProgram], which nothing painted outside one is.
class InkPaint extends CustomPaint {
  /// Paints [painter] behind [child] and [foregroundPainter] over it.
  const InkPaint({
    super.key,
    super.painter,
    super.foregroundPainter,
    super.size,
    super.child,
  });

  @override
  RenderCustomPaint createRenderObject(BuildContext context) => _RenderInkPaint(
    painter: painter,
    foregroundPainter: foregroundPainter,
    preferredSize: size,
  );
}

class _RenderInkPaint extends RenderCustomPaint {
  _RenderInkPaint({
    super.painter,
    super.foregroundPainter,
    super.preferredSize,
  });

  final InkShaders _shaders = InkShaders();

  @override
  void paint(PaintingContext context, Offset offset) {
    // The picture painted here before goes with this one's frame.
    _shaders.release();
    _paint(painter, context, offset);
    if (child case final child?) context.paintChild(child, offset);
    _paint(foregroundPainter, context, offset);
  }

  void _paint(CustomPainter? painter, PaintingContext context, Offset offset) {
    if (painter == null) return;
    final canvas = context.canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    _shaders.paint(() => painter.paint(canvas, size));
    canvas.restore();
  }

  @override
  void dispose() {
    _shaders.release();
    super.dispose();
  }
}

/// The program the web draws every [Ink] with.
///
/// The web's renderer compiles one for each combination of shape, gradient,
/// clip and blur at its first draw, with the page held; Streamline's parts
/// make a hundred of them. Elsewhere the canvas's own calls compile nothing
/// while the app runs, and draw the same.
abstract final class InkProgram {
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// Whether parts can be drawn: with the program, or without it where it
  /// isn't needed or couldn't be loaded.
  static bool get isReady => _ready;
  static bool _ready = !kIsWeb;

  /// Loads the program, once; [isReady] when it completes.
  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      _program = await ui.FragmentProgram.fromAsset(
        'packages/streamline_ui/shaders/streamline.frag',
      ).timeout(const Duration(seconds: 3));
    } catch (_) {
      // The canvas's own calls draw the same.
    }
    _ready = true;
  }

  /// Draws with [program], or with the canvas's own calls when null.
  @visibleForTesting
  static void debugUse(ui.FragmentProgram? program) {
    _program = program;
    InkShaders._spare.clear();
  }
}

/// The shaders one picture is drawn with, a shape each.
///
/// The web's renderers read a shader's numbers when a frame is shown, not when
/// it is painted. So no two shapes in a picture can share a shader, and none
/// is used again while the picture can still be on its way to the screen.
class InkShaders {
  static InkShaders? _current;

  // Let go, the longest ago first, with the frame it was in.
  static final ListQueue<(int, ui.FragmentShader)> _spare = ListQueue();

  // Frames a picture may wait for the renderer.
  static const int _frames = 3;

  static int _frame = 0;
  static Duration? _shown;

  final List<ui.FragmentShader> _used = [];

  /// Runs [draw], whose shapes are drawn with [InkProgram] if it is loaded.
  void paint(VoidCallback draw) {
    final outer = _current;
    _current = InkProgram._program == null ? null : this;
    try {
      draw();
    } finally {
      _current = outer;
    }
  }

  /// Lets go of the shaders, as what they drew is painted again or gone.
  void release() {
    final frame = _thisFrame();
    for (final shader in _used) {
      _spare.add((frame, shader));
    }
    _used.clear();
  }

  static int _thisFrame() {
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    if (now != _shown) {
      _shown = now;
      _frame++;
    }
    return _frame;
  }

  ui.FragmentShader _take() {
    final free = _spare.isNotEmpty && _thisFrame() - _spare.first.$1 >= _frames;
    final shader = free
        ? _spare.removeFirst().$2
        : InkProgram._program!.fragmentShader();
    _used.add(shader);
    return shader;
  }

  static final Outline _everywhere = Outline.round(
    RRect.fromLTRBR(-1e5, -1e5, 1e5, 1e5, Radius.zero),
  );

  /// Draws as [Inking.shape] does, or as [Inking.blurred] with a [sigma], or
  /// as [Inking.recess] with one below 0.
  void _draw(
    Canvas c,
    Outline o,
    Ink ink, {
    double? stroke,
    double sigma = 0,
    RRect? within,
    BlendMode blendMode = BlendMode.srcOver,
  }) {
    final ratio =
        ui.PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 1;
    final half = stroke == null ? -1.0 : stroke / 2;
    final mask = within == null ? _everywhere : Outline.round(within);
    final at =
        (sigma < 0
                ? mask.bounds
                : mask.bounds.intersect(
                    o.bounds.inflate(math.max(half, 3 * sigma)),
                  ))
            .inflate(1 / ratio);
    if (at.isEmpty) return;

    final shader = _take();
    var i = 0;
    void put(double v) => shader.setFloat(i++, v);
    o._numbers.forEach(put);
    mask._numbers.forEach(put);
    final n = ink._colors.length;
    put(half);
    put(sigma);
    put(ratio);
    put(4 * o._kind + (n == 1 ? 0 : (ink.round ? 2 : 1)));
    put(ink._a.dx);
    put(ink._a.dy);
    if (ink.round) {
      put(1 / ink._b.dx);
      put(1 / ink._b.dy);
    } else {
      final way = ink._b - ink._a;
      final long = math.max(way.distanceSquared, 1e-9);
      put(way.dx / long);
      put(way.dy / long);
    }
    for (var k = 0; k < 8; k++) {
      put(k < n ? ink._stops[k] : 1);
    }
    for (var k = 0; k < 8; k++) {
      final color = ink._colors[math.min(k, n - 1)];
      put(color.r);
      put(color.g);
      put(color.b);
      put(color.a);
    }
    c.drawRect(
      at,
      Paint()
        ..shader = shader
        ..blendMode = blendMode
        ..isAntiAlias = false,
    );
  }
}
