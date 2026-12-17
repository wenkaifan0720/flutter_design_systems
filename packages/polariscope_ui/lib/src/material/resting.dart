import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import 'lut.dart';
import 'surface.dart';

/// The rows the resting colours add to the material's table: day's, then
/// night's, each at its fullest.
const int kRestingRows = 2;

/// The resting colour of each retardation: by day what the plastic lets
/// through of the white behind it (times [kRestingDayScale]), by night the
/// light it adds.
///
/// By day the hue is the Michel-Levy table's own at that retardation, so the
/// bands come in its order and at its spacing. The lightness is held, with a
/// little of the natural rise and fall, so words read over every band, and
/// thin plastic is clear.
///
/// Computed once; the list is shared, so it must not be changed.
Uint8List restingRows() => _restingRows;

final Uint8List _restingRows = () {
  final out = Uint8List(kPolariscopeLutWidth * 4 * kRestingRows);
  _dayRow(out, 0);
  _nightRow(out, 1);
  return out;
}();

void _dayRow(Uint8List out, int row) {
  const n = kPolariscopeLutWidth;
  final table = MichelLevyTable.instance;
  const chroma = 0.146;
  const depth = 0.130;
  const base = 0.9655; // a plate's white, linear
  final (baseL, _, _) = _lab(base, base, base);
  for (var i = 0; i < n; i++) {
    final g = i / (n - 1) * kPolariscopeMaxRetardation;
    var (r, gr, b) = table.darkField(g);
    (r, gr, b) = (1 - r, 1 - gr, 1 - b);
    var (l, a, bb) = _lab(r, gr, b);
    final c = math.sqrt(a * a + bb * bb);
    // Lime and cyan read as marker ink and dark yellow as mud: those hues
    // keep less of their chroma.
    var hue = math.atan2(bb, a) * 180 / math.pi;
    if (hue < 0) hue += 360;
    double near(double at, double width) {
      final d = (hue - at) / width;
      return math.exp(-d * d);
    }

    final weight =
        1 - 0.45 * near(118, 30) - 0.32 * near(195, 26) - 0.22 * near(92, 16);
    final t = ((g - 130) / 270).clamp(0.0, 1.0);
    final grow = t * t * (3 - 2 * t);
    final ch =
        chroma *
        weight *
        math.pow((c / 0.2).clamp(0.0, 1.0), 0.6).toDouble() *
        grow;
    final target = baseL - depth * grow * (0.55 + 0.9 * (1 - l));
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
    out[o] = enc(x / base * kRestingDayScale);
    out[o + 1] = enc(y / base * kRestingDayScale);
    out[o + 2] = enc(z / base * kRestingDayScale);
    out[o + 3] = 255;
  }
}

/// The share of full a day row's clear plastic is stored at, leaving room for
/// a channel a tint lifts past the plate's white.
const double kRestingDayScale = 0.92;

// Night: the table's own order (gold, rose, violet, blue, teal and
// round again) with gold narrowed to a line. At the lightness words leave it,
// a broad gold band is brown; a thin one, the lightest of them all, is gold.
void _nightRow(Uint8List out, int row) {
  const n = kPolariscopeLutWidth;
  const base = 0.0040; // a plate's black, linear
  final (l, c, gl, gc) = (0.394, 0.145, 0.434, 0.096);
  final (b, _, _) = _lab(base, base, base);
  final slate = b + (l - b) * 0.66;
  // Retardation, lightness, chroma, hue.
  final stops = <(double, double, double, double)>[
    (0, b, 0, 258),
    (150, b, 0, 258),
    (250, slate, c * 0.45, 258),
    (299, slate, c * 0.40, 268),
    (314, gl, gc, 80),
    (329, l * 0.95, c * 0.75, 338),
    (410, l, c, 332),
    (500, l * 0.97, c, 316),
    (570, l * 0.95, c, 296),
    (660, l * 0.97, c, 260),
    (755, l, c * 0.8, 222),
    (840, l * 1.01, c * 0.66, 192),
    (930, l, c * 0.72, 226),
    (1010, l * 0.97, c, 264),
    (1090, l * 0.96, c, 300),
    (1180, l, c, 330),
    (1280, l * 0.96, c, 306),
    (1380, l * 0.97, c, 262),
    (1500, l, c * 0.74, 206),
    (1680, l * 0.97, c, 258),
    (1850, l * 0.96, c, 304),
    (2060, l, c, 330),
    (2300, l * 0.97, c, 262),
    (2600, l, c * 0.72, 204),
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

/// The most of the resting colours [colors]' reading inks stand on, 0 to 1:
/// at that share the faintest of them still reads at 4.5:1 over the darkest
/// band by day and the lightest by night.
double bandCapOf(PolariscopeColors colors) => _caps[colors] ??= _capOf(colors);

final Expando<double> _caps = Expando<double>('polariscope band caps');

final (double day, double night) _worst = () {
  final rows = restingRows();
  var day = 1.0;
  var night = 0.0;
  final linear = [for (var v = 0; v < 256; v++) math.pow(v / 255, 2.2)];
  double lin(int v) => linear[v].toDouble();
  for (var i = 0; i < kPolariscopeLutWidth; i++) {
    double lum(int row) {
      final o = (row * kPolariscopeLutWidth + i) * 4;
      return 0.2126 * lin(rows[o]) +
          0.7152 * lin(rows[o + 1]) +
          0.0722 * lin(rows[o + 2]);
    }

    day = math.min(day, lum(0) / kRestingDayScale);
    night = math.max(night, lum(1));
  }
  return (day, night);
}();

double _capOf(PolariscopeColors c) {
  const least = 4.6; // 4.5 and the table's rounding
  var cap = 1.0;
  for (final ground in [c.stage, c.plate, c.raised]) {
    final g = ground.computeLuminance();
    for (final ink in [
      c.ink,
      c.inkSoft,
      c.info,
      c.success,
      c.warning,
      c.danger,
    ]) {
      final i = ink.computeLuminance();
      final own = (math.max(i, g) + 0.05) / (math.min(i, g) + 0.05);
      // An ink under 4.5:1 on clear plastic is not made fainter still.
      final wanted = math.min(least, own);
      final share = c.isDay
          ? (1 - (wanted * (i + 0.05) - 0.05) / g) / (1 - _worst.$1)
          : ((i + 0.05) / wanted - 0.05 - g) / _worst.$2;
      cap = math.min(cap, share);
    }
  }
  return cap.clamp(0.0, 1.0);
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
class RestingView extends ChangeNotifier {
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
  int? _frame;
  Duration? _last;

  /// The pointer is at [at].
  void pointerAt(Offset at) {
    if (still || screen.isEmpty) return;
    _pointer = Offset(
      (at.dx / screen.width * 2 - 1).clamp(-1.0, 1.0),
      (at.dy / screen.height * 2 - 1).clamp(-1.0, 1.0),
    );
    _aim();
  }

  /// The page scrolled by [delta].
  void scrolledBy(double delta) {
    if (still) return;
    _slide -= delta * 0.72;
    notifyListeners();
  }

  /// A window opened or closed: the eye moves a little, and stays.
  void nudge() {
    if (still) return;
    _nudge = _nudge == Offset.zero ? const Offset(0.35, -0.5) : Offset.zero;
    _aim();
  }

  final Set<RenderObject> _drifting = <RenderObject>{};
  Timer? _beat;
  Duration _now = Duration.zero;

  /// How long drifting bands stand between two steps. They move a fraction of
  /// a pixel in it, so more frames would look the same. The frame that shows
  /// the step comes a little later, with the screen's next refresh.
  static Duration driftStep = const Duration(milliseconds: 38);

  /// The time of the frame being drawn, or of the last one.
  Duration get now {
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase != SchedulerPhase.idle) {
      _now = binding.currentFrameTimeStamp;
    }
    return _now;
  }

  /// [piece] has just been painted and its bands drift: it is painted again
  /// at the next step.
  ///
  /// What is not painted asks for no step, so a piece scrolled away, under
  /// another page or in an app in the background costs no frames. A timer
  /// paces the steps, not a ticker, so no frame is scheduled between them.
  void driftOn(RenderObject piece) {
    _drifting.add(piece);
    _beat ??= Timer(driftStep, _step);
  }

  void _step() {
    _beat = null;
    final pieces = _drifting.toList();
    _drifting.clear();
    for (final piece in pieces) {
      if (piece.attached) piece.markNeedsPaint();
    }
  }

  void _aim() {
    _want = _pointer * 0.6 + _nudge;
    if (_frame != null) return;
    _last = null;
    _frame = SchedulerBinding.instance.scheduleFrameCallback(_tick);
  }

  void _tick(Duration now) {
    final last = _last;
    _last = now;
    final dt = last == null ? 1 / 60 : (now - last).inMicroseconds / 1e6;
    final d = _want - _tilt;
    if (d.distance < 0.004 || still) {
      _tilt = still ? Offset.zero : _want;
      _frame = null;
    } else {
      _tilt += d * (1 - math.exp(-dt.clamp(0.0, 0.1) / 0.16));
      _frame = SchedulerBinding.instance.scheduleFrameCallback(_tick);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _beat?.cancel();
    _drifting.clear();
    if (_frame case final id?) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(id);
    }
    super.dispose();
  }

  /// Back to the middle (Reduce Motion).
  void reset() {
    _tilt = _want = _pointer = _nudge = Offset.zero;
    _slide = 0;
    notifyListeners();
  }
}

/// Tells [RestingView] of every window that opens or closes.
class RestingWindows extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) _nudge();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _nudge();

  void _nudge() {
    final context = navigator?.context;
    if (context != null) RestingScope.maybeOf(context)?.nudge();
  }
}

/// Holds the [RestingView] of the plastic in [child], and feeds it what
/// happens there.
class RestingScope extends StatefulWidget {
  /// Watches [child].
  const RestingScope({super.key, required this.child});

  /// The app.
  final Widget child;

  /// The view the plastic at [context] is seen from, or null outside an app
  /// (it is then seen from straight ahead). It is the same one for as long as
  /// the scope lives, so nothing is rebuilt for it.
  static RestingView? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InheritedView>()?.view;

  @override
  State<RestingScope> createState() => _RestingScopeState();
}

class _InheritedView extends InheritedWidget {
  const _InheritedView({required this.view, required super.child});

  final RestingView view;

  @override
  bool updateShouldNotify(_InheritedView old) => old.view != view;
}

class _RestingScopeState extends State<RestingScope> {
  final RestingView _view = RestingView();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final v = _view;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final window = View.maybeOf(context);
    MediaQuery.maybeSizeOf(context);
    v.screen = window == null
        ? Size.zero
        : window.physicalSize / window.devicePixelRatio;
    if (still != v.still) {
      v.still = still;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) v.reset();
      });
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerHover: (e) => _view.pointerAt(e.position),
    onPointerMove: (e) => _view.pointerAt(e.position),
    child: NotificationListener<ScrollUpdateNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical) {
          _view.scrolledBy(n.scrollDelta ?? 0);
        }
        return false;
      },
      child: _InheritedView(view: _view, child: widget.child),
    ),
  );
}

/// What reads as data lies on calmer plastic: the piece it is in shows its
/// resting bands at [share] of their colour, the bands themselves unbroken.
class Calm extends SingleChildRenderObjectWidget {
  /// Calms the piece [child] lies on.
  const Calm({super.key, this.share = 0.5, required Widget super.child});

  /// The share of the colour left.
  final double share;

  @override
  RenderCalm createRenderObject(BuildContext context) => RenderCalm(share);

  @override
  void updateRenderObject(BuildContext context, RenderCalm renderObject) =>
      renderObject.share = share;
}

/// [Calm]'s render object.
class RenderCalm extends RenderProxyBox {
  /// Calms to [share].
  RenderCalm(this.share);

  /// The share of the colour left.
  double share;

  RenderPolariscopeSurface? _piece;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? node = parent;
    while (node != null && node is! RenderPolariscopeSurface) {
      node = node.parent;
    }
    _piece = (node as RenderPolariscopeSurface?)?.piece;
    _piece?.calm = share;
  }

  @override
  void detach() {
    _piece?.calm = 1;
    _piece = null;
    super.detach();
  }
}
