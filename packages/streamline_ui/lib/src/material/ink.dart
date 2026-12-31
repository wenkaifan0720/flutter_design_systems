// What Streamline's rounded shapes are filled with, and the drawing of them:
// with the canvas's own calls, or on the web through one shader program.
import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'canvas.dart';

/// What a shape is filled or outlined with: a colour, or a gradient of at most
/// eight.
@immutable
class Ink {
  /// One colour.
  Ink(Color color)
    : this._(Offset.zero, Offset.zero, [color], const [0], round: false);

  /// A gradient from [from] to [to]. Null [stops] are even.
  Ink.along(Offset from, Offset to, List<Color> colors, [List<double>? stops])
    : this._(from, to, colors, stops ?? _even(colors.length), round: false);

  /// A gradient round [center], as large as [radii].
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

  /// The [Paint] for the canvas.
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

/// A shape that components are drawn with.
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

  /// A facet with four corners, in order round it.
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

  /// The crest of a dialog in [r]: flat at the top, a little under half as wide
  /// as at the bottom, with curved sides.
  Outline.crest(Rect r)
    : _rrect = null,
      bounds = r,
      _kind = 2,
      _numbers = [r.left, r.top, r.right, r.bottom, 0, 0, 0, 0];

  /// The box round it.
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

/// Draws the shapes of Streamline's components and their shadows. An app uses
/// [StreamlineCanvas].
extension Inking on Canvas {
  /// Draws [o] filled with [ink], or its outline [stroke] wide. Only what is
  /// inside [within] shows. [under] is what is drawn over it next and hides it,
  /// so that the web can leave that area out.
  void shape(
    Outline o,
    Ink ink, {
    double? stroke,
    RRect? within,
    RRect? under,
    BlendMode blendMode = BlendMode.srcOver,
  }) {
    final shaders = InkShaders._forAll;
    if (shaders != null) {
      return shaders._draw(
        this,
        o,
        ink,
        stroke: stroke,
        within: within,
        under: under,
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

  /// Draws [r] filled with [ink]; the rest is as in [shape].
  void rrect(
    RRect r,
    Ink ink, {
    double? stroke,
    RRect? within,
    RRect? under,
    BlendMode blendMode = BlendMode.srcOver,
  }) => shape(
    Outline.round(r),
    ink,
    stroke: stroke,
    within: within,
    under: under,
    blendMode: blendMode,
  );

  /// Draws [r] filled with [ink]; the rest is as in [shape].
  void rect(Rect r, Ink ink, {RRect? within}) {
    if (InkShaders._forAll == null) {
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

  /// Draws a disc of [radius] round [o]; the rest is as in [shape].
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

  /// Draws the light on the top of a round glass: an oval in [r], of [color] at
  /// its top and transparent at its bottom.
  void sheen(Rect r, Color color) {
    // A circle, seen at a slant.
    final circle = Rect.fromCircle(center: Offset.zero, radius: r.width / 2);
    save();
    translate(r.center.dx, r.center.dy);
    scale(1, r.height / r.width);
    disc(
      Offset.zero,
      r.width / 2,
      Ink.along(circle.topCenter, circle.bottomCenter, [
        color,
        color.withValues(alpha: 0),
      ]),
    );
    restore();
  }

  /// Draws [o] blurred by [sigma] in [color]; [under] is as in [shape].
  void blurred(Outline o, double sigma, Color color, {RRect? under}) {
    if (color.a == 0) return;
    final shaders = InkShaders._forAll;
    if (shaders != null) {
      return shaders._draw(this, o, Ink(color), sigma: sigma, under: under);
    }
    o._draw(
      this,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
    );
  }

  /// Draws the shadow in a recess: in [r], what is outside [mouth], blurred by
  /// [sigma], in [color]. It uses [InkProgram] on phones too, where a blurred
  /// ring would cost several passes in every frame.
  void recess(RRect r, RRect mouth, double sigma, Color color) {
    if (color.a == 0) return;
    final shaders = InkShaders._current;
    if (shaders != null) {
      void draw(RRect within) => shaders._draw(
        this,
        Outline.round(mouth),
        Ink(color),
        sigma: -sigma,
        within: within,
      );
      // Beside shapes the canvas draws, the edge is the canvas's own.
      return InkProgram._recessesOnly
          ? _inside(r, () => draw(r.inflate(1)))
          : draw(r);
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

/// A [CustomPaint] for a component of your own in Streamline's materials. Its
/// painters draw on a [StreamlineCanvas].
///
/// On the web a browser builds a shader for every new kind of gradient, shadow
/// and clip, and the page stands still meanwhile, for a tenth of a second or
/// more on a phone. What a [StreamlineCanvas] draws in here uses the one shader
/// of Streamline's own components, so it adds nothing to the first visit. Text
/// and paths drawn on the [Canvas] itself look as in any [CustomPaint].
///
/// ```dart
/// class FuelGauge extends CustomPainter {
///   const FuelGauge(this.level, this.colors);
///
///   final double level; // 0 to 1
///   final StreamlineColors colors;
///
///   @override
///   void paint(Canvas canvas, Size size) {
///     final dial = StreamlineCanvas(canvas);
///     final middle = size.center(Offset.zero), radius = size.shortestSide / 2;
///     final needle = Offset.fromDirection(3.93 + 4.71 * level, radius * .8);
///     dial
///       ..circle(
///         middle,
///         radius,
///         gradient: RadialGradient(
///           colors: [colors.dial, Color.lerp(colors.dial, colors.ink, .1)!],
///         ),
///       )
///       ..line(middle, middle + needle, width: 3, color: colors.accent)
///       ..circle(middle, radius * .1, color: colors.ink);
///   }
///
///   @override
///   bool shouldRepaint(FuelGauge old) =>
///       old.level != level || old.colors != colors;
/// }
///
/// class Fuel extends StatelessWidget {
///   const Fuel({super.key});
///
///   @override
///   Widget build(BuildContext context) => StreamlinePaint(
///     size: const Size.square(96),
///     painter: FuelGauge(.6, StreamlineTheme.of(context).colors),
///   );
/// }
/// ```
///
/// {@category Display}
class StreamlinePaint extends CustomPaint {
  /// Paints [painter] behind [child] and [foregroundPainter] over it.
  const StreamlinePaint({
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
    if (InkProgram._program == null) unawaited(_paintOnceLoaded());
  }

  // Painted before the program came, it is painted once more with it.
  Future<void> _paintOnceLoaded() async {
    await InkProgram._loading;
    if (attached && InkProgram._program != null) markNeedsPaint();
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

/// The shader that draws every [Ink] on the web, and the shadow in a recess on
/// other platforms.
///
/// On the web the renderer builds one for each combination of shape, gradient,
/// clip and blur when it is first drawn, and the page stands still meanwhile.
/// Streamline's components have a hundred such combinations. Elsewhere the
/// canvas's own calls look the same and build nothing while the app runs.
abstract final class InkProgram {
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  // Whether it draws recesses alone.
  static bool _recessesOnly = !kIsWeb;

  // A widget test in a browser does without: time stands still there, and the
  // shader would never come.
  static final bool _isLeftOut =
      kIsWeb && WidgetsBinding.instance is! WidgetsFlutterBinding;

  /// Whether components can be drawn: the shader is loaded, isn't needed, or
  /// couldn't be loaded.
  static bool get isReady => _ready;
  static bool _ready = !kIsWeb || _isLeftOut;

  /// Loads the shader, once. When it completes, [isReady] is true.
  static Future<void> load() =>
      _loading ??= _isLeftOut ? Future<void>.value() : _load();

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

  /// Draws with [program], or with the canvas's own calls when it is null:
  /// every shape, as on the web, or [recessesOnly].
  @visibleForTesting
  static void debugUse(
    ui.FragmentProgram? program, {
    bool recessesOnly = false,
  }) {
    _program = program;
    _loading = null;
    _recessesOnly = recessesOnly;
    InkShaders._spare.clear();
  }
}

/// The shaders of one picture, one for each shape.
///
/// On the web the numbers of a shader are read when a frame is shown, not when
/// it is painted. So no two shapes in a picture can share one, and none is used
/// again while the picture may still be on its way to the screen.
class InkShaders {
  static InkShaders? _current;

  // What draws the shapes that are no recess: null where the canvas does.
  static InkShaders? get _forAll => InkProgram._recessesOnly ? null : _current;

  // Let go, the longest ago first, with the frame it was in.
  static final ListQueue<(int, ui.FragmentShader)> _spare = ListQueue();

  // Frames a picture may wait for the renderer.
  static const int _frames = 3;

  static int _frame = 0;
  static Duration? _shown;

  final List<ui.FragmentShader> _used = [];

  /// Runs [draw] and draws its shapes with [InkProgram] when it is loaded.
  void paint(VoidCallback draw) {
    final outer = _current;
    _current = InkProgram._program == null ? null : this;
    try {
      draw();
    } finally {
      _current = outer;
    }
  }

  /// Lets go of the shaders when what they drew is painted again or gone.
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

  /// Draws as [Inking.shape] does, as [Inking.blurred] with a [sigma], or as
  /// [Inking.recess] with a negative one.
  void _draw(
    Canvas c,
    Outline o,
    Ink ink, {
    double? stroke,
    double sigma = 0,
    RRect? within,
    RRect? under,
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
    final paint = Paint()
      ..shader = shader
      ..blendMode = blendMode
      ..isAntiAlias = false;
    final box = o._rrect;
    final middle = under != null
        ? _middleOf(under, 1)
        : box == null
        ? null
        : sigma < 0
        ? _middleOf(box, -3 * sigma)
        : half >= 0
        ? _middleOf(box, half + 1)
        : null;
    _drawAround(c, at, middle, paint);
  }

  // The largest box in the middle of [r] that stays [clear] of its edge.
  static Rect _middleOf(RRect r, double clear) {
    // A corner of a box this share of the radius in is on the round one.
    const corner = 1 - math.sqrt1_2;
    double room(double a, double b) => clear + corner * math.max(a, b);
    return Rect.fromLTRB(
      r.left + room(r.tlRadiusX, r.blRadiusX),
      r.top + room(r.tlRadiusY, r.trRadiusY),
      r.right - room(r.trRadiusX, r.brRadiusX),
      r.bottom - room(r.blRadiusY, r.brRadiusY),
    );
  }

  // Every pixel of a shape goes through the program, over all of its box. A
  // line, a recess's shade and what another shape hides show round their edge
  // alone: drawn as strips round their [middle], a card is a tenth of the work.
  // The strips share their sides, so a pixel is in one of them, and the
  // renderer draws them in one go. A small middle isn't worth it.
  static void _drawAround(Canvas c, Rect at, Rect? middle, Paint paint) {
    final hole = middle?.intersect(at);
    if (hole == null ||
        hole.width <= 0 ||
        hole.height <= 0 ||
        hole.width * hole.height < _leastMiddle) {
      return c.drawRect(at, paint);
    }
    void strip(double left, double top, double right, double bottom) {
      if (right > left && bottom > top) {
        c.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);
      }
    }

    strip(at.left, at.top, at.right, hole.top);
    strip(at.left, hole.top, hole.left, hole.bottom);
    strip(hole.right, hole.top, at.right, hole.bottom);
    strip(at.left, hole.bottom, at.right, at.bottom);
  }

  static const double _leastMiddle = 1600;
}
