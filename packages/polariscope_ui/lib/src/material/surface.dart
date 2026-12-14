import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'lut.dart';
import 'program.dart';
import 'stress.dart';

/// The outline a part is moulded to.
enum MouldShape {
  /// A rounded box: a button, a card, a track.
  part,

  /// A window cut through a plate: a text field. The part's box is the
  /// window; the plastic is the rim round it, which fades out within
  /// [Mould.rim] outside the box.
  window,

  /// A ring: a progress ring.
  ring,
}

/// A pin pressed into a part (a switch's pivot, a slider's pin).
@immutable
class MouldPin {
  /// A pin at [center] of [radius]; [tight] pins hold interference stress.
  const MouldPin(this.center, this.radius, {this.tight = true});

  /// Its centre, in the part's coordinates.
  final Offset center;

  /// Its radius.
  final double radius;

  /// Whether it is a press fit (stress round it) or loose.
  final bool tight;

  @override
  bool operator ==(Object other) =>
      other is MouldPin &&
      other.center == center &&
      other.radius == radius &&
      other.tight == tight;

  @override
  int get hashCode => Object.hash(center, radius, tight);
}

/// How the material shows in a theme: the field, the plastic's orders, the
/// moulding stress, the device's pixels.
@immutable
class MouldOptics {
  /// Optics of the given values.
  const MouldOptics({
    required this.lightField,
    required this.orders,
    required this.residual,
    required this.press,
    required this.silhouette,
    required this.devicePixelRatio,
    this.dye,
    this.key,
  });

  /// The accent dye's tint, or null for clear plastic.
  final Color? dye;

  /// The key ink: with a [dye], a print in it is dyed and keeps its hue.
  final Color? key;

  /// Parallel polarisers (day) rather than crossed (night).
  final bool lightField;

  /// Orders a full press shows.
  final double orders;

  /// Moulding stress relative to the look's own.
  final double residual;

  /// Contact loads relative to the look's own.
  final double press;

  /// The moulded edge's line, 0 to 1.
  final double silhouette;

  /// Device pixels per logical pixel.
  final double devicePixelRatio;

  @override
  bool operator ==(Object other) =>
      other is MouldOptics &&
      other.lightField == lightField &&
      other.orders == orders &&
      other.residual == residual &&
      other.press == press &&
      other.silhouette == silhouette &&
      other.devicePixelRatio == devicePixelRatio &&
      other.dye == dye &&
      other.key == key;

  @override
  int get hashCode => Object.hash(
    lightField,
    orders,
    residual,
    press,
    silhouette,
    devicePixelRatio,
  );
}

/// A face printed in ink on a part: a primary button's, a checked box's, a
/// selected item's. The stress shows over the ink as over clear plastic:
/// the print's own fine moulded rim at rest, a load across its face.
@immutable
class MouldPrint {
  /// Ink of [color] over the part less [inset] on every side. Its corners
  /// are the part's less the inset ([concentric]), so the ink, its rim and
  /// the clear margin round it all share the part's centres.
  const MouldPrint({
    required this.color,
    this.inset = 0,
    this.keepsHue = false,
  });

  /// The ink.
  final Color color;

  /// How far inside the part's outline the print keeps.
  final double inset;

  /// Whether the ink's colour is its meaning (danger): the ink filters the
  /// fringes, which show through it as bands of lighter and deeper ink and
  /// never turn it another hue.
  final bool keepsHue;

  @override
  bool operator ==(Object other) =>
      other is MouldPrint &&
      other.color == color &&
      other.inset == inset &&
      other.keepsHue == keepsHue;

  @override
  int get hashCode => Object.hash(color, inset, keepsHue);
}

/// The one rule for corners inside corners: a box [gap] inside an outline of
/// corner radius [outer] has corners of [outer] less [gap], so both curves
/// share their centres. A print in its part, a selected row in its card and
/// a segment in its track all take their corners from it.
double concentric(double outer, double gap) => math.max(0.0, outer - gap);

/// The corner radius for [rect] (in [box]'s coordinates) nested in the
/// nearest part [box] sits in: that part's drawn radius less the gap from
/// its outline to the rect's nearest side ([concentric]). Null when no part
/// holds it, or when the gap is as wide as the holder's corners: a box that
/// far in has no corner to follow and keeps its own.
double? nestedRadius(RenderBox box, Rect rect) {
  var node = box.parent;
  while (node != null && node is! RenderPolariscopeSurface) {
    node = node.parent;
  }
  if (node is! RenderPolariscopeSurface || !node.hasSize) return null;
  final r = MatrixUtils.transformRect(box.getTransformTo(node), rect);
  final s = node.size;
  final gap = math.min(
    math.min(r.left, r.top),
    math.min(s.width - r.right, s.height - r.bottom),
  );
  final outer = node.drawnRadius;
  if (gap >= outer) return null;
  return concentric(outer, math.max(0.0, gap));
}

/// One part's moulding: its outline and what is moulded into it.
@immutable
class Mould {
  /// A moulding of the given features.
  const Mould({
    required this.ground,
    this.shape = MouldShape.part,
    this.radius = 0,
    this.rim = 0,
    this.ringInner = 0,
    this.plate = false,
    this.residual = 1,
    this.thickness = 1,
    this.annealed = false,
    this.grooves = const <double>[],
    this.slot,
    this.pins = const <MouldPin>[],
    this.notch = false,
    this.print,
    this.loads = const <PolariscopeLoad>[],
    this.inherit = true,
    this.opacity = 1,
    this.nested = false,
    this.clear = false,
    this.dyed = false,
    this.overlay = false,
  });

  /// Whether the part lies over another's plastic (a hover cue on a piece of
  /// a one-piece part): drawn only where it differs from its [ground], so
  /// the plastic under it, its loads and its print, still shows.
  final bool overlay;

  /// Whether the part is clear at rest (an item in a part: a menu's row, a
  /// calendar's day): drawn only while it holds a load or the focus tint, so
  /// only its holder shows until the pointer or the keys come to it.
  final bool clear;

  /// Moulded of the accent's dyed resin (a switch that is on, a chosen
  /// radio): its fringes come through the dye. Clear when the theme has none.
  final bool dyed;

  /// Whether the part sits inside another (a selected row in its card, a
  /// segment in its track): its corners are then the outer part's less the
  /// gap between them ([nestedRadius]), and [radius] only stands in when no
  /// part holds it.
  final bool nested;

  /// The body's colour where it holds no stress.
  final Color ground;

  /// The outline.
  final MouldShape shape;

  /// The corner radius (of the window, for [MouldShape.window]).
  final double radius;

  /// For [MouldShape.window]: how far the plastic round the window reaches
  /// outside the part's box before it has faded out.
  final double rim;

  /// For [MouldShape.ring]: the inner radius.
  final double ringInner;

  /// A large plate (a card, a dialog): a softer moulding skin.
  final bool plate;

  /// Moulding stress relative to the material's own; 0 for none.
  final double residual;

  /// Thickness relative to the material's own (orders scale with it).
  final double thickness;

  /// Annealed: no stress shows (a disabled part).
  final bool annealed;

  /// Moulded grooves across the part, at these fractions of its width (four
  /// at most).
  final List<double> grooves;

  /// A slot through the part: the capsule inside this rect (a slider's).
  final Rect? slot;

  /// Pins pressed into the part (two at most).
  final List<MouldPin> pins;

  /// An error notch on the starting edge.
  final bool notch;

  /// A face printed in ink on the part. Its fringes run over the ink, its
  /// words keep their contrast.
  final MouldPrint? print;

  /// Loads that stay (a specimen's, a selected state's).
  final List<PolariscopeLoad> loads;

  /// Whether the loads on the part it rests on carry into it.
  final bool inherit;

  /// Opacity, applied inside the material's own coverage.
  final double opacity;

  @override
  bool operator ==(Object other) =>
      other is Mould &&
      other.ground == ground &&
      other.shape == shape &&
      other.radius == radius &&
      other.rim == rim &&
      other.ringInner == ringInner &&
      other.plate == plate &&
      other.residual == residual &&
      other.thickness == thickness &&
      other.annealed == annealed &&
      listEquals(other.grooves, grooves) &&
      other.slot == slot &&
      listEquals(other.pins, pins) &&
      other.notch == notch &&
      other.print == print &&
      listEquals(other.loads, loads) &&
      other.inherit == inherit &&
      other.opacity == opacity &&
      other.nested == nested &&
      other.clear == clear &&
      other.dyed == dyed &&
      other.overlay == overlay;

  @override
  int get hashCode => Object.hash(
    ground,
    shape,
    radius,
    rim,
    ringInner,
    plate,
    residual,
    thickness,
    annealed,
    Object.hashAll(grooves),
    slot,
    Object.hashAll(pins),
    notch,
    print,
    Object.hashAll(loads),
    inherit,
    opacity,
  );
}

// The material's constants, in units of a full press's stress.
const double _kEdge = 0.25;

/// The hover cue: its rim's retardation (nm), at the top of the first
/// order's greys (white by night, dark by day) and short of its yellow; its
/// width (px); and, in the second style, the face's (a faint grey).
const double _kCueRim = 230;
const double _kCueWidth = 2.2;
const double _kCueFace = 110;

/// TEMPORARY, for the pick (12-14): the hover cue's style, 1 the moulded
/// rim, 2 the rim and a lifted face. The unpicked one goes.
int debugPolariscopeCueStyle = 1;

const double _kSkin = 2.1;

/// How much a printed part's rim stress rises under a full press: a third
/// of a press, so the fine rim brightens toward the pointer without
/// spreading into a band.
const double _kPrintRise = 0.35;

// A print's own moulded rim: a fine line (logical px) traced along the ink's
// edge and round its corners, its stress relative to a part's edge.
const double _kPrintRim = 1.12;
const double _kPrintSkin = 1.4;
const double _kCorner = 0.72;
const double _kPin = 0.42;
const double _kGroove = 0.12;
const double _kNotch = 0.7;

/// Keyboard focus slides a tint plate over a part: its retardation in the
/// dark field (second-order blue) and the light field (whose complement
/// reads blue), in nanometres.
const double _kTintDark = 640;
const double _kTintLight = 350;

/// The share of the tint over a part's face, by night and by day, so labels
/// keep 4.5:1. The edge's own fringe band takes all of it: a small part (a
/// box, a radio, a switch) shows its focus in its edge round a face that
/// keeps its look, so an unchecked box never reads as checked.
const double _kTintFaceDark = 0.15;
const double _kTintFaceLight = 0.22;

/// The share over the clear margin round printed ink, which carries no
/// words: the ink's own words never take the tint.
const double _kTintInkMargin = 0.85;

/// The colour of a part's face of [ground] under the focus tint slid in by
/// [focus], as the shader draws it: labels relieved to it keep a halo that
/// matches the plastic behind them.
Color polariscopeTintedFace(Color ground, MouldOptics optics, double focus) {
  if (focus <= 0 || optics.orders <= 0) return ground;
  final light = optics.lightField;
  final share = focus * (light ? _kTintFaceLight : _kTintFaceDark);
  var (r, g, b) = MichelLevyTable.instance.darkField(
    light ? _kTintLight : _kTintDark,
  );
  final dye = optics.dye;
  if (dye != null) {
    // Seen through the dye, as the shader does.
    final top = math.max(dye.r, math.max(dye.g, dye.b));
    double t(double c, double v) =>
        math.min(1.0, v * math.pow(c / top, 2.2) * 1.5);
    (r, g, b) = (t(dye.r, r), t(dye.g, g), t(dye.b, b));
  }
  double lin(double c) => math.pow(c, 2.2).toDouble();
  double srgb(double c) => math.pow(c.clamp(0.0, 1.0), 1 / 2.2).toDouble();
  double mixed(double c, double d) =>
      light ? lin(c) * (1 - share * d) : 1 - (1 - lin(c)) * (1 - share * d);
  return Color.from(
    alpha: ground.a,
    red: srgb(mixed(ground.r, r)),
    green: srgb(mixed(ground.g, g)),
    blue: srgb(mixed(ground.b, b)),
  );
}

/// How far printed ink pulls back under focus, so the tint shows round it
/// as an even band, never under it.
const double kTintPull = 3;

/// Paints a part's material under its child.
class PolariscopeSurface extends SingleChildRenderObjectWidget {
  /// A surface of [mould] seen through [optics], loaded by [stress].
  const PolariscopeSurface({
    super.key,
    required this.mould,
    required this.optics,
    this.stress,
    this.cue = 0,
    super.child,
  });

  /// The part's moulding.
  final Mould mould;

  /// How far a mouse resting on it shows (0 to 1): a quiet cue in the
  /// moulding, no interference colour, and no load.
  final double cue;

  /// How the theme shows the material.
  final MouldOptics optics;

  /// The part's live loads and focus, or null for none.
  final PolariscopeStress? stress;

  @override
  RenderPolariscopeSurface createRenderObject(BuildContext context) =>
      RenderPolariscopeSurface(
        mould: mould,
        optics: optics,
        stress: stress,
        cue: cue,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPolariscopeSurface renderObject,
  ) {
    renderObject
      ..mould = mould
      ..optics = optics
      ..stress = stress
      ..cue = cue
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }
}

/// The render object of [PolariscopeSurface].
class RenderPolariscopeSurface extends RenderProxyBox {
  /// A render object of the given values.
  RenderPolariscopeSurface({
    required this._mould,
    required this._optics,
    this._stress,
    this._cue = 0,
    required this._textDirection,
  });

  /// How far the resting mouse's cue shows.
  double get cue => _cue;
  double _cue;
  set cue(double value) {
    if (value == _cue) return;
    _cue = value;
    _changed();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('cue', _cue, defaultValue: 0.0))
      ..add(FlagProperty('overlay', value: _mould.overlay, ifTrue: 'overlay'));
  }

  /// The part's moulding.
  Mould get mould => _mould;
  Mould _mould;
  set mould(Mould value) {
    if (value == _mould) return;
    final rehost = value.inherit != _mould.inherit;
    _mould = value;
    if (rehost && attached) {
      _leaveHost();
      _findHost();
    }
    _changed();
  }

  /// How the theme shows the material.
  MouldOptics get optics => _optics;
  MouldOptics _optics;
  set optics(MouldOptics value) {
    if (value == _optics) return;
    _optics = value;
    _changed();
  }

  /// The live loads.
  PolariscopeStress? get stress => _stress;
  PolariscopeStress? _stress;
  set stress(PolariscopeStress? value) {
    if (value == _stress) return;
    if (attached) _stress?.removeListener(_changed);
    _stress = value;
    if (attached) _stress?.addListener(_changed);
    _changed();
  }

  /// The reading direction (an error notch sits on the starting edge).
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  RenderPolariscopeSurface? _host;
  final Set<RenderPolariscopeSurface> _riders = <RenderPolariscopeSurface>{};
  ui.FragmentShader? _shader;
  Paint? _paint;
  final Float32List _u = Float32List(PolariscopeMaterial.uniformFloats);

  void _changed() {
    markNeedsPaint();
    for (final r in _riders) {
      r._changed();
    }
  }

  void _onReady() => markNeedsPaint();

  /// Whether it is drawn now: a [Mould.clear] part only while it holds a
  /// load or the focus tint.
  bool get drawn {
    if (size.isEmpty || _mould.opacity <= 0) return false;
    if (!_mould.clear) return true;
    final s = _stress;
    return _cue > 0 || s != null && (s.loads.isNotEmpty || s.focus > 0);
  }

  /// The values the material's program is given for the part as it stands:
  /// tests read the outline's and the ink's corners from them.
  @visibleForTesting
  Float32List get debugUniforms {
    _write(Offset.zero);
    return Float32List.fromList(_u);
  }

  /// The corner radius the part is drawn with: its own, or for a nested part
  /// the one its holder's outline gives ([nestedRadius]); never more than
  /// half its shorter side.
  double get drawnRadius {
    final own = _mould.nested
        ? nestedRadius(this, Offset.zero & size) ?? _mould.radius
        : _mould.radius;
    return math.min(own, size.shortestSide / 2);
  }

  /// The corner radius of the ink of [print], [pull] further in under the
  /// focus tint: the part's less the inset ([concentric]).
  double printRadius(MouldPrint print, {double pull = 0}) =>
      concentric(drawnRadius, print.inset + pull);

  void _findHost() {
    if (!_mould.inherit) return;
    var node = parent;
    while (node != null && node is! RenderPolariscopeSurface) {
      node = node.parent;
    }
    _host = node as RenderPolariscopeSurface?;
    _host?._riders.add(this);
  }

  void _leaveHost() {
    _host?._riders.remove(this);
    _host = null;
  }

  // A surface with no child (a hover cue, a plate behind marks) has no
  // baseline. Flutter 3.47's proxy asks its base class when the child gives
  // none, and the base class asserts that dry layout is unsupported.
  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(constraints, baseline);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _stress?.addListener(_changed);
    PolariscopeMaterial.ready.addListener(_onReady);
    _findHost();
  }

  @override
  void detach() {
    _stress?.removeListener(_changed);
    PolariscopeMaterial.ready.removeListener(_onReady);
    _leaveHost();
    super.detach();
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }

  /// The loads this part carries: its own, its moulding's, and those of the
  /// part it rests on, in its own coordinates.
  List<PolariscopeLoad> get carried {
    final own = <PolariscopeLoad>[...?_stress?.loads, ..._mould.loads];
    final host = _host;
    if (host == null || !host.attached) return own;
    final from = host.carried;
    if (from.isEmpty) return own;
    final toHost = getTransformTo(host);
    final toMe = Matrix4.tryInvert(toHost);
    if (toMe == null) return own;
    return [
      ...own,
      for (final l in from)
        PolariscopeLoad(
          MatrixUtils.transformPoint(toMe, l.position),
          l.force,
          l.core,
          tip: l.tip,
        ),
    ];
  }

  Rect _drawRect(Offset offset) => switch (_mould.shape) {
    MouldShape.part => (offset & size).inflate(1),
    MouldShape.window => (offset & size).inflate(_mould.rim),
    MouldShape.ring => offset & size,
  };

  @override
  Rect get paintBounds => _drawRect(Offset.zero);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (drawn) {
      _stress?.beforePaint?.call();
      final program = PolariscopeMaterial.programOrNull;
      final lut = PolariscopeMaterial.colorTableOrNull;
      if (program != null && lut != null) {
        final shader = _shader ??= program.fragmentShader();
        _write(offset);
        for (var i = 0; i < _u.length; i++) {
          shader.setFloat(i, _u[i]);
        }
        shader.setImageSampler(0, lut, filterQuality: FilterQuality.low);
        // After the sampler: a debug build checks a shader's samplers as
        // it is set on a paint.
        _paint ??= PolariscopePaint.forShader(shader);
        context.canvas.drawRect(_drawRect(offset), _paint!);
      } else {
        _paintPlain(context.canvas, offset);
      }
    }
    super.paint(context, offset);
  }

  // Without the program (widget tests): the body and its outline.
  void _paintPlain(Canvas canvas, Offset offset) {
    final m = _mould;
    final a = m.opacity;
    switch (m.shape) {
      case MouldShape.part:
        final rr = RRect.fromRectAndRadius(
          offset & size,
          Radius.circular(drawnRadius),
        );
        canvas.drawRRect(
          rr,
          Paint()
            ..style = m.overlay ? PaintingStyle.stroke : PaintingStyle.fill
            ..color = m.ground.withValues(alpha: m.ground.a * a),
        );
        final ink = m.print;
        if (ink != null) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              (offset & size).deflate(ink.inset),
              Radius.circular(printRadius(ink)),
            ),
            Paint()..color = ink.color.withValues(alpha: ink.color.a * a),
          );
        }
      case MouldShape.window:
        final rr = RRect.fromRectAndRadius(
          offset & size,
          Radius.circular(m.radius),
        );
        canvas.drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = m.ground.withValues(alpha: m.ground.a * a),
        );
      case MouldShape.ring:
        break;
    }
  }

  double _sst(double a, double b, double x) {
    final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  // The dye's transmission (its tint, brightest channel full) in eight bits
  // a channel, packed whole in one float: + for a part of dyed resin, - for
  // a part whose focus glow alone passes the dye.
  static double _packDye(Color dye, {required bool body}) {
    final top = math.max(dye.r, math.max(dye.g, dye.b));
    int ch(double c) => (c / top * 255).round().clamp(0, 255);
    final v = 1 + ch(dye.r) * 65536 + ch(dye.g) * 256 + ch(dye.b);
    return body ? v.toDouble() : -v.toDouble();
  }

  void _write(Offset offset) {
    final u = _u..fillRange(0, _u.length, 0);
    final m = _mould;
    final o = _optics;
    final w = size.width;
    final h = size.height;
    final rim = m.shape == MouldShape.window ? m.rim : 0.0;
    final gw = w;
    final gh = h;
    final shapeId = switch (m.shape) {
      MouldShape.part => m.overlay ? -1.0 : 0.0,
      MouldShape.window => 1.0,
      MouldShape.ring => 3.0,
    };
    final radius = m.shape == MouldShape.part
        ? drawnRadius
        : math.min(m.radius, math.min(gw, gh) / 2);
    // uGeo
    u[0] = gw;
    u[1] = gh;
    u[2] = radius;
    u[3] = shapeId;
    // uOpt
    final k = m.annealed ? 0.0 : o.orders * m.thickness;
    u[4] = k;
    u[5] = o.lightField ? 1 : 0;
    u[6] = o.devicePixelRatio;
    u[7] = m.opacity.clamp(0.0, 1.0);
    // uOrigin
    final rtl = _textDirection == TextDirection.rtl;
    u[8] = offset.dx;
    u[9] = offset.dy;
    u[10] = m.shape == MouldShape.window ? rim : 1;
    u[11] = rtl ? -1 : 1;
    // uGround
    final g = m.ground;
    u[12] = g.r;
    u[13] = g.g;
    u[14] = g.b;
    // A mouse resting on a key or an item: its cue (uCue) in the first
    // order's greys. A clear item holds no stress of its own under it: its
    // outline shows with the cue.
    final c = _cue;
    final residual = m.clear ? 0.0 : m.residual;
    final edge = m.clear ? c : (m.residual > 0 ? 1.0 : 0.0);
    u[15] = o.silhouette * (m.annealed ? 0.7 : edge);
    // uEdge
    final mn = math.min(gw, gh);
    final thin = m.plate ? 0.7 : 0.6 + 0.4 * ((mn - 20) / 20).clamp(0.0, 1.0);
    u[16] = _kEdge * residual * o.residual * thin;
    u[17] = _kSkin;
    u[18] = _kCorner;
    u[19] = m.print != null ? _kPrintRise : 0;
    // uAna
    final s = _stress;
    final focus = m.annealed ? 0.0 : (s?.focus ?? 0);
    u[20] = focus;
    final face = o.lightField ? _kTintFaceLight : _kTintFaceDark;
    // A printed part's words are on its ink: the clear plastic round the ink
    // carries none, so it takes most of the tint, the plate alone (< 0).
    u[21] = m.print != null || (s?.focusInked ?? false)
        ? -_kTintInkMargin
        : face;
    u[22] = m.ringInner;
    u[23] = o.lightField ? _kTintLight : _kTintDark;
    // uJig
    final box = s?.focusBox;
    if (focus > 0 && box != null) {
      u[24] = box.center.dx - gw / 2;
      u[25] = box.center.dy - gh / 2;
      u[26] = math.max(4, box.width / 2);
      u[27] = math.max(4, math.min(gh / 2, box.height / 2));
    }
    // uHole0, uHole1
    for (var i = 0; i < math.min(2, m.pins.length); i++) {
      final p = m.pins[i];
      u[28 + i * 4] = p.center.dx;
      u[29 + i * 4] = p.center.dy;
      u[30 + i * 4] = p.radius + 0.5;
      u[31 + i * 4] = p.tight ? _kPin : 0;
    }
    // uSlot
    final slot = m.slot;
    if (slot != null) {
      final hw = slot.height / 2;
      u[36] = slot.left + hw;
      u[37] = slot.right - hw;
      u[38] = slot.center.dy;
      u[39] = hw;
    }
    // uGroove
    for (var i = 0; i < 4; i++) {
      u[40 + i] = i < m.grooves.length ? m.grooves[i] * gw : -1;
    }
    // uGrooveP
    u[44] = _kGroove;
    u[45] = 7;
    u[46] = 1.3;
    u[47] = 0;
    // uNotch
    if (m.notch && m.shape != MouldShape.ring) {
      u[48] = rtl ? gw : 0;
      u[49] = gh / 2;
      // Small enough that its root and the field round it (6 px past the
      // root) end clear of a field's text, 14 px in.
      u[50] = (gh * 0.3).clamp(4.0, 5.0);
      // A small part (a check box) is mostly notch: fewer orders keep it
      // calm while it still reads as cut.
      final small = (math.min(gw, gh) / 36).clamp(0.6, 1.0);
      u[51] = k > 0 ? math.max(_kNotch, 1.0 / math.max(k, 0.01)) * small : 0;
    }
    // uTicks: none (52..55)
    // Loads: own (with their edges) first, then carried ones.
    final own = <PolariscopeLoad>[...?s?.loads, ...m.loads]
      ..sort((a, b) => b.force.compareTo(a.force));
    final all = carried;
    final ownCount = math.min(own.length, 4);
    final loads = <(PolariscopeLoad, bool)>[
      for (var i = 0; i < ownCount; i++) (own[i], true),
      for (final l in all.skip(own.length).take(4 - ownCount)) (l, false),
    ];
    for (var i = 0; i < 4; i++) {
      final b = 56 + i * 4;
      if (i >= loads.length || m.annealed) {
        u[b + 3] = 1;
        continue;
      }
      final (l, mine) = loads[i];
      final p = l.position;
      u[b] = p.dx;
      u[b + 1] = p.dy;
      u[b + 2] = l.force * o.press;
      // A pointer's tip load goes as a negative core.
      u[b + 3] = l.tip ? -math.max(l.core, 0.6) : l.core;
      if (mine && m.shape == MouldShape.part && l.tip) {
        // A fingertip is no edge load: its rings close against the outline,
        // fading only in the last third of a core.
        u[72 + i * 4] = 0;
        u[73 + i * 4] = 0;
        u[74 + i * 4] = 0;
        u[75 + i * 4] = 0;
        u[88 + i] = l.core / 3;
      } else if (mine && m.shape == MouldShape.part) {
        final e = _edgeLoad(p, l.core, gw, gh);
        u[72 + i * 4] = e.$1;
        u[73 + i * 4] = e.$2;
        u[74 + i * 4] = e.$3;
        u[75 + i * 4] = e.$4;
        u[88 + i] = _edgeBand(p, l.core, gw, gh, radius, e.$3);
      }
    }
    // uPrint, uPrintC
    final ink = m.print;
    if (ink != null && m.shape == MouldShape.part) {
      u[92] = gw / 2;
      u[93] = gh / 2;
      // Focused, the ink pulls back: the tint shows round it, never under it.
      final pull = kTintPull * focus;
      u[94] = math.max(0.5, gw / 2 - ink.inset - pull);
      u[95] = math.max(0.5, gh / 2 - ink.inset - pull);
      u[96] = ink.color.r;
      u[97] = ink.color.g;
      u[98] = ink.color.b;
      u[99] = concentric(radius, ink.inset + pull);
      // uPrintR: the print's own moulded rim, and whether its ink keeps its
      // hue.
      u[100] = _kEdge * o.residual * _kPrintRim;
      u[101] = _kPrintSkin;
      // A danger ink, and a print in a dyed key ink, keep their hue.
      final dyedInk = o.dye != null && ink.color == o.key;
      u[102] = ink.keepsHue || dyedInk ? 1 : 0;
    }
    final dye = o.dye;
    if (dye != null && (m.dyed || focus > 0)) {
      u[103] = _packDye(dye, body: m.dyed && !m.annealed);
    }
    // uCue
    if (c > 0) {
      u[104] = c;
      u[105] = _kCueRim;
      u[106] = debugPolariscopeCueStyle == 2 ? _kCueFace : 0;
      u[107] = _kCueWidth;
    }
  }

  // The nearest free edge of a load: its inward normal, how much the load
  // follows Flamant (a load at the edge), and its distance.
  (double, double, double, double) _edgeLoad(
    Offset p,
    double c,
    double w,
    double h,
  ) {
    final d = [p.dx, w - p.dx, p.dy, h - p.dy];
    const n = [(1.0, 0.0), (-1.0, 0.0), (0.0, 1.0), (0.0, -1.0)];
    var i = 0;
    for (var j = 1; j < 4; j++) {
      if (d[j] < d[i]) i = j;
    }
    final near = math.max(d[i], 0.0);
    final far = math.max(d[i ^ 1], 0.0);
    final wt = (1 - _sst(0.3 * c, 1.2 * c, near)) * _sst(1.5 * c, 3 * c, far);
    return (n[i].$1, n[i].$2, wt, near);
  }

  // The band over which a load's field fades toward the outline, so every
  // fringe closes inside the plastic.
  double _edgeBand(
    Offset p,
    double c,
    double w,
    double h,
    double r,
    double flamant,
  ) {
    final rr = c * 6;
    final qx = (p.dx - w / 2).abs() - w / 2 + r;
    final qy = (p.dy - h / 2).abs() - h / 2 + r;
    final dep = math.max(
      0.0,
      -(math.sqrt(math.pow(math.max(qx, 0), 2) + math.pow(math.max(qy, 0), 2)) +
          math.min(math.max(qx, qy), 0) -
          r),
    );
    return math.max(dep, 1.5 * c) * (1 - flamant) * _sst(0, 0.5 * rr, rr - dep);
  }
}
