import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'lut.dart';
import 'surface.dart';

/// STUDY ONLY (2026-12-16): colour in the plastic at rest.
///
/// Where the resting colour comes from.
enum FilmKind {
  /// As released: clear plastic.
  none,

  /// A: each piece holds the stress its mould froze in.
  flow,

  /// B: one film under the whole page; the pieces are windows onto it.
  film,

  /// C: an even rim all the way round.
  rim,

  /// D: B's one film, seen only through the pieces: the page between them is
  /// calm, and the bands run on from card to card.
  cards,

  /// A2: A, with every piece cast by itself: its own gates, its own flow.
  cast,
}

/// The study's switch.
abstract final class FilmStudy {
  /// What shows, and how much (1 to 3).
  static final ValueNotifier<(FilmKind, int)> choice =
      ValueNotifier<(FilmKind, int)>((FilmKind.none, 2));

  /// Night's second set of colours: blue, violet, teal and rose carry it, and
  /// gold is a thin light line.
  static bool night2 = false;

  /// The chosen kind.
  static FilmKind get kind => choice.value.$1;

  /// The chosen dose, 1 to 3.
  static int get dose => choice.value.$2;

  /// Whether the plastic holds colour at rest.
  static bool get on => kind != FilmKind.none;

  /// Whether the film lies under the page too.
  static bool get page => kind == FilmKind.film;

  /// Whether the pieces show one film lying on the window.
  static bool get one => page || kind == FilmKind.cards;
}

/// The rows the resting colours add to the material's table: day's three
/// doses, then night's, then the second night's.
const int kFilmRows = 9;

/// The resting colour of each retardation, a row a dose: by day what the
/// plastic lets through of the white behind it (times [kFilmDayScale]), by
/// night the light it adds.
///
/// The hue is the Michel-Levy table's own at that retardation, so the bands
/// come in its order and at its spacing (a thin rose line between gold and
/// blue). The lightness is held, with a little of the natural rise and fall,
/// and thin plastic is clear.
Uint8List filmRows() {
  const n = kPolariscopeLutWidth;
  final out = Uint8List(n * 4 * kFilmRows);
  final table = MichelLevyTable.instance;
  const day = [(0.060, 0.045), (0.108, 0.094), (0.146, 0.130)];
  const night = [(0.070, 0.290), (0.110, 0.365), (0.145, 0.398)];
  const dayBase = 0.9655; // a plate's white, linear
  const nightBase = 0.0040;
  for (var row = 6; row < kFilmRows; row++) {
    _night2Row(out, row, row - 6, nightBase);
  }
  for (var row = 0; row < 6; row++) {
    final light = row < 3;
    final (chroma, light_) = light ? day[row] : night[row - 3];
    final (baseL, _, _) = _lab(
      light ? dayBase : nightBase,
      light ? dayBase : nightBase,
      light ? dayBase : nightBase,
    );
    for (var i = 0; i < n; i++) {
      final g = i / (n - 1) * kPolariscopeMaxRetardation;
      var (r, gr, b) = table.darkField(g);
      if (light) (r, gr, b) = (1 - r, 1 - gr, 1 - b);
      var (l, a, bb) = _lab(r, gr, b);
      final c = math.sqrt(a * a + bb * bb);
      // Lime and cyan read as marker ink and dark yellow as mud: those hues
      // keep less of their chroma, and by night gold leans to copper.
      var hue = math.atan2(bb, a) * 180 / math.pi;
      if (hue < 0) hue += 360;
      double near(double at, double width) {
        final d = (hue - at) / width;
        return math.exp(-d * d);
      }

      final weight =
          1 -
          0.45 * near(118, 30) -
          0.32 * near(195, 26) -
          (light ? 0.22 * near(92, 16) : 0);
      if (!light) {
        final turned = (hue - 34 * near(102, 30)) * math.pi / 180;
        a = c * math.cos(turned);
        bb = c * math.sin(turned);
      }
      final t = ((g - (light ? 130 : 210)) / 270).clamp(0.0, 1.0);
      final grow = t * t * (3 - 2 * t);
      final ch =
          chroma *
          weight *
          math.pow((c / 0.2).clamp(0.0, 1.0), 0.6).toDouble() *
          grow;
      final target = light
          ? baseL - light_ * grow * (0.55 + 0.9 * (1 - l))
          : baseL + (light_ - baseL) * grow * (0.62 + 0.5 * l);
      final ca = c < 1e-6 ? 0.0 : a / c * ch;
      final cb = c < 1e-6 ? 0.0 : bb / c * ch;
      // The largest share of the chroma the screen can show.
      var lo = 0.0;
      var hi = 1.0;
      if (_fits(_rgb(target, ca, cb))) {
        lo = 1;
      } else {
        for (var k = 0; k < 9; k++) {
          final m = (lo + hi) / 2;
          if (_fits(_rgb(target, ca * m, cb * m))) {
            lo = m;
          } else {
            hi = m;
          }
        }
      }
      final (x, y, z) = _rgb(target, ca * lo, cb * lo);
      final o = (row * n + i) * 4;
      int enc(double v) => (255 * math.pow(v.clamp(0.0, 1.0), 1 / 2.2)).round();
      if (light) {
        out[o] = enc(x / dayBase * kFilmDayScale);
        out[o + 1] = enc(y / dayBase * kFilmDayScale);
        out[o + 2] = enc(z / dayBase * kFilmDayScale);
      } else {
        out[o] = enc(x - nightBase * (1 - grow) - nightBase * grow * 0.5);
        out[o + 1] = enc(y - nightBase * (1 - grow) - nightBase * grow * 0.5);
        out[o + 2] = enc(z - nightBase * (1 - grow) - nightBase * grow * 0.5);
      }
      out[o + 3] = 255;
    }
  }
  return out;
}

/// The share of full a day row's clear plastic is stored at, leaving room for
/// a channel a tint lifts past the plate's white.
const double kFilmDayScale = 0.92;

// The second night: the table's own order (gold, rose, violet, blue, teal and
// round again) with gold narrowed to a line. At the lightness words leave it,
// a broad gold band is brown; a thin one, the lightest of them all, is gold.
void _night2Row(Uint8List out, int row, int dose, double base) {
  const n = kPolariscopeLutWidth;
  final (l, c, gl, gc) = const [
    (0.285, 0.078, 0.345, 0.058),
    (0.358, 0.120, 0.420, 0.086),
    (0.394, 0.145, 0.434, 0.096),
  ][dose];
  final (b, _, _) = _lab(base, base, base);
  final slate = b + (l - b) * 0.66;
  // Retardation, lightness, chroma, hue.
  final stops = <(double, double, double, double)>[
    (0, b, 0, 258),
    (150, b, 0, 258),
    (250, slate, c * 0.45, 258),
    (288, slate, c * 0.40, 268),
    (314, gl, gc, 80),
    (342, l * 0.95, c * 0.8, 14),
    for (final (from, step) in const [(410.0, 1.0), (960.0, 1.0)]) ...[
      (from, l, c, 354),
      (from + 90 * step, l * 0.97, c, 322),
      (from + 160 * step, l * 0.95, c, 296),
      (from + 250 * step, l * 0.97, c, 260),
      (from + 345 * step, l, c * 0.8, 222),
      (from + 412 * step, l * 1.01, c * 0.66, 190),
      (from + 448 * step, gl, gc, 82),
      (from + 480 * step, l * 0.95, c * 0.8, 14),
    ],
    (1520, l, c, 354),
    (1640, l * 0.96, c, 305),
    (1800, l * 0.97, c, 262),
    (2000, l, c * 0.7, 205),
    (kPolariscopeMaxRetardation, l * 0.97, c, 290),
  ];
  for (var i = 0, k = 0; i < n; i++) {
    final g = i / (n - 1) * kPolariscopeMaxRetardation;
    while (k < stops.length - 2 && g > stops[k + 1].$1) {
      k++;
    }
    final (g0, l0, c0, h0) = stops[k];
    final (g1, l1, c1, h1) = stops[k + 1];
    final x = ((g - g0) / (g1 - g0)).clamp(0.0, 1.0);
    final t = x * x * (3 - 2 * x);
    double mix(double p, double q) => p + (q - p) * t;
    final r0 = h0 * math.pi / 180;
    final r1 = h1 * math.pi / 180;
    final target = mix(l0, l1);
    final a = mix(c0 * math.cos(r0), c1 * math.cos(r1));
    final bb = mix(c0 * math.sin(r0), c1 * math.sin(r1));
    var share = 1.0;
    while (share > 0 && !_fits(_rgb(target, a * share, bb * share))) {
      share -= 0.02;
    }
    share = math.max(share, 0);
    final (r, gr, blue) = _rgb(target, a * share, bb * share);
    final o = (row * n + i) * 4;
    int enc(double v) =>
        (255 * math.pow((v - base).clamp(0.0, 1.0), 1 / 2.2)).round();
    out[o] = enc(r);
    out[o + 1] = enc(gr);
    out[o + 2] = enc(blue);
    out[o + 3] = 255;
  }
}

bool _fits((double, double, double) c) {
  bool ok(double v) => v >= -1e-4 && v <= 1.0001;
  return ok(c.$1) && ok(c.$2) && ok(c.$3);
}

// Oklab, from and to linear sRGB.
(double, double, double) _lab(double r, double g, double b) {
  double cbrt(double v) => math.pow(math.max(v, 0), 1 / 3).toDouble();
  final l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

(double, double, double) _rgb(double L, double a, double b) {
  double cube(double v) => v * v * v;
  final l = cube(L + 0.3963377774 * a + 0.2158037573 * b);
  final m = cube(L - 0.1055613458 * a - 0.0638541728 * b);
  final s = cube(L - 0.0894841775 * a - 1.2914855480 * b);
  return (
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  );
}

/// Where the reader's eye is on the plastic: it moves with the pointer, with
/// the page's scroll and as a window opens, and the bands shift with it, as a
/// film's do. Eased to rest, then no frames; still under Reduce Motion.
class FilmView extends ChangeNotifier {
  FilmView._();

  /// The one view of the screen.
  static final FilmView instance = FilmView._();

  /// The tilt, about -1 to 1 each way.
  Offset get tilt => _tilt;
  Offset _tilt = Offset.zero;
  Offset _want = Offset.zero;

  /// How far the film has slid under the page (logical pixels).
  double get slide => _slide;
  double _slide = 0;

  /// The window's size.
  Size screen = Size.zero;

  /// Nothing moves.
  bool still = false;

  Offset _pointer = Offset.zero;
  Offset _nudge = Offset.zero;
  bool _running = false;
  Duration? _last;

  /// The pointer is at [at].
  void pointerAt(Offset at) {
    if (still || screen.isEmpty || !FilmStudy.on) return;
    _pointer = Offset(
      (at.dx / screen.width * 2 - 1).clamp(-1.0, 1.0),
      (at.dy / screen.height * 2 - 1).clamp(-1.0, 1.0),
    );
    _aim();
  }

  /// The page scrolled by [delta].
  void scrolledBy(double delta) {
    if (still || !FilmStudy.on) return;
    _slide -= delta * 0.72;
    notifyListeners();
  }

  /// A window opened or closed: the eye moves a little, and stays.
  void nudge() {
    if (still || !FilmStudy.on) return;
    _nudge = _nudge == Offset.zero ? const Offset(0.35, -0.5) : Offset.zero;
    _aim();
  }

  void _aim() {
    _want = _pointer * 0.6 + _nudge;
    if (_running) return;
    _running = true;
    _last = null;
    SchedulerBinding.instance.scheduleFrameCallback(_tick);
  }

  void _tick(Duration now) {
    final last = _last;
    _last = now;
    final dt = last == null ? 1 / 60 : (now - last).inMicroseconds / 1e6;
    final d = _want - _tilt;
    if (d.distance < 0.004 || still) {
      _tilt = still ? Offset.zero : _want;
      _running = false;
    } else {
      _tilt += d * (1 - math.exp(-dt.clamp(0.0, 0.1) / 0.16));
      SchedulerBinding.instance.scheduleFrameCallback(_tick);
    }
    notifyListeners();
  }

  /// Back to the middle (Reduce Motion, or another choice).
  void reset() {
    _tilt = _want = _pointer = _nudge = Offset.zero;
    _slide = 0;
    notifyListeners();
  }
}

/// Tells [FilmView] of every window that opens or closes.
class FilmWindows extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) FilmView.instance.nudge();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      FilmView.instance.nudge();
}

/// Feeds [FilmView] what happens over [child].
class FilmScope extends StatefulWidget {
  /// Watches [child].
  const FilmScope({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  State<FilmScope> createState() => _FilmScopeState();
}

class _FilmScopeState extends State<FilmScope> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final v = FilmView.instance;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final window = View.maybeOf(context);
    MediaQuery.maybeSizeOf(context);
    v.screen = window == null
        ? Size.zero
        : window.physicalSize / window.devicePixelRatio;
    if (still != v.still) {
      v.still = still;
      WidgetsBinding.instance.addPostFrameCallback((_) => v.reset());
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerHover: (e) => FilmView.instance.pointerAt(e.position),
    onPointerMove: (e) => FilmView.instance.pointerAt(e.position),
    child: NotificationListener<ScrollUpdateNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical) {
          FilmView.instance.scrolledBy(n.scrollDelta ?? 0);
        }
        return false;
      },
      child: ValueListenableBuilder(
        valueListenable: FilmStudy.choice,
        builder: (context, _, child) => child!,
        child: widget.child,
      ),
    ),
  );
}

/// What reads as data lies on calmer plastic: the piece it is in shows its
/// resting bands at [share] of their colour, the bands themselves unbroken.
class FilmCalm extends SingleChildRenderObjectWidget {
  /// Calms the piece [child] lies on.
  const FilmCalm({super.key, this.share = 0.5, required Widget super.child});

  /// The share of the colour left.
  final double share;

  @override
  RenderFilmCalm createRenderObject(BuildContext context) =>
      RenderFilmCalm(share);

  @override
  void updateRenderObject(BuildContext context, RenderFilmCalm renderObject) =>
      renderObject.share = share;
}

/// [FilmCalm]'s render object.
class RenderFilmCalm extends RenderProxyBox {
  /// Calms to [share].
  RenderFilmCalm(this.share);

  /// The share of the colour left.
  double share;

  RenderPolariscopeSurface? _piece;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? node = parent;
    while (node != null &&
        (node is! RenderPolariscopeSurface || node.mould.page)) {
      node = node.parent;
    }
    _piece = node as RenderPolariscopeSurface?;
    _piece?.calm = share;
  }

  @override
  void detach() {
    _piece?.calm = 1;
    _piece = null;
    super.detach();
  }
}

/// The page under the pieces: the film itself in direction B, else [color].
class FilmGround extends StatelessWidget {
  /// A page of [color] under [child].
  const FilmGround({
    super.key,
    required this.color,
    required this.optics,
    required this.child,
  });

  /// The page's colour where the film is clear.
  final Color color;

  /// How the theme shows the material.
  final MouldOptics optics;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: ValueListenableBuilder(
      valueListenable: FilmStudy.choice,
      builder: (context, _, _) => PolariscopeSurface(
        mould: Mould(
          ground: color,
          residual: 0,
          inherit: false,
          page: true,
          opacity: FilmStudy.page ? 1 : 0,
        ),
        optics: optics,
        child: child,
      ),
    ),
  );
}
