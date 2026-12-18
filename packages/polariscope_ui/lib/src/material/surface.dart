import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/bands.dart';
import '../theme/dye.dart';
import '../theme/theme.dart';
import 'lut.dart';
import 'program.dart';
import 'resting.dart';
import 'stress.dart';
import 'merge.dart';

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

/// How the material shows in a theme: the field, the plastic's orders, the
/// moulding stress, the device's pixels.
@immutable
class MouldOptics {
  /// Optics of the given values.
  const MouldOptics({
    required this.lightField,
    required this.orders,
    required this.press,
    required this.silhouette,
    required this.devicePixelRatio,
    this.dye,
    this.key,
    this.onKey,
    this.danger,
    this.onDanger,
    this.bands = PolariscopeBands.none,
    this.bandCap = 1,
  });

  /// The accent dye's tint, or null for clear plastic.
  final Color? dye;

  /// The key ink: with a [dye], a print in it is dyed and keeps its hue.
  final Color? key;

  /// The words on the key ink.
  final Color? onKey;

  /// The danger ink, and the words on it.
  final Color? danger;

  /// The words on the danger ink.
  final Color? onDanger;

  /// The colour each piece holds at rest.
  final PolariscopeBands bands;

  /// The most of it the theme's reading inks stand on ([bandCapOf]).
  final double bandCap;

  /// The luminance a face printed in [ink] keeps on the far side of, so the
  /// words on it read at 4.5:1, and whether that is a floor (the ink is
  /// lighter than its words) or a ceiling.
  (double, {bool floor}) boundOf(Color ink) {
    final i = ink.computeLuminance();
    final words = ink == key
        ? onKey
        : ink == danger
        ? onDanger
        : null;
    final w = words?.computeLuminance() ?? (i > 0.18 ? 0.004 : 0.96);
    const least = 4.6;
    return w < i
        ? (math.min(least * (w + 0.05) - 0.05, i), floor: true)
        : (math.max((w + 0.05) / least - 0.05, i), floor: false);
  }

  /// Parallel polarisers (day) rather than crossed (night).
  final bool lightField;

  /// Orders a full press shows.
  final double orders;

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
      other.press == press &&
      other.silhouette == silhouette &&
      other.devicePixelRatio == devicePixelRatio &&
      other.dye == dye &&
      other.key == key &&
      other.onKey == onKey &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.bands == bands &&
      other.bandCap == bandCap;

  @override
  int get hashCode => Object.hash(
    lightField,
    orders,
    press,
    silhouette,
    devicePixelRatio,
    bands,
  );
}

/// A face printed in ink on a part: a primary button's, a checked box's, a
/// selected item's. Ink has no stressed edge of its own: the part's edge is
/// the only coloured boundary, and a load shows across the ink as over clear
/// plastic.
@immutable
class MouldPrint {
  /// Ink of [color] over the whole part, out to its one outline.
  const MouldPrint({required this.color, this.keepsHue = false});

  /// The ink.
  final Color color;

  /// Whether the ink's colour is its meaning (danger): the ink filters the
  /// fringes, which show through it as bands of lighter and deeper ink and
  /// never turn it another hue.
  final bool keepsHue;

  @override
  bool operator ==(Object other) =>
      other is MouldPrint && other.color == color && other.keepsHue == keepsHue;

  @override
  int get hashCode => Object.hash(color, keepsHue);
}

/// The width of the line a part's [Mould.outline] draws inside its outline,
/// logical pixels: the look's fine rim.
const double kOutlineWidth = 1.4;

/// The colour of a line that reads 3.5:1 against [ground]: darker by day
/// ([light]), lighter by night, the same hue. A part's [Mould.outline] takes
/// it where the material is not drawn; the material works it out per pixel.
Color outlineAgainst(Color ground, {required bool light}) {
  double lin(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double enc(double c) {
    final v = c.clamp(0.0, 1.0);
    return v <= 0.0031308
        ? v * 12.92
        : 1.055 * math.pow(v, 1 / 2.4).toDouble() - 0.055;
  }

  final rgb = [lin(ground.r), lin(ground.g), lin(ground.b)];
  final l = 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];
  final List<double> out;
  if (light) {
    final target = math.max(0.0, (l + 0.05) / 3.5 - 0.05);
    final f = l > 0 ? target / l : 0.0;
    out = [for (final c in rgb) c * f];
  } else {
    final lift = math.max(0.0, 3.5 * (l + 0.05) - 0.05 - l);
    out = [for (final c in rgb) c + lift];
  }
  return Color.from(
    alpha: ground.a,
    red: enc(out[0]),
    green: enc(out[1]),
    blue: enc(out[2]),
  );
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
    this.notch = false,
    this.print,
    this.loads = const <PolariscopeLoad>[],
    this.inherit = true,
    this.opacity = 1,
    this.nested = false,
    this.clear = false,
    this.dyed = false,
    this.bands,
    this.outline = 0,
  });

  /// How far the moulded edge stands out, 0 to 1: at 1 the line just inside
  /// the outline reads 3.5:1 against the plastic beside it, darker by day and
  /// lighter by night. For a control known by its outline alone: an empty
  /// check box, a radio's ring, a switch at off. An annealed part has none.
  final double outline;

  /// The colour the piece holds at rest, or null for the theme's.
  final PolariscopeBands? bands;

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
      other.notch == notch &&
      other.print == print &&
      listEquals(other.loads, loads) &&
      other.inherit == inherit &&
      other.opacity == opacity &&
      other.nested == nested &&
      other.clear == clear &&
      other.dyed == dyed &&
      other.bands == bands &&
      other.outline == outline;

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
    notch,
    print,
    Object.hashAll(loads),
    inherit,
    opacity,
    outline,
  );
}

// The material's constants, in units of a full press's stress.
const double _kSkin = 2.1;

const double _kGroove = 0.12;
const double _kNotch = 0.7;

/// An error notch's ring stands this far past the notch's root (its tip, 1.2
/// sizes into the edge), logical pixels.
const double kNotchRingGap = 1.5;

/// How far an error notch's ring reaches round its centre, logical pixels.
const double kNotchRingReach = 2.75;

/// Keyboard focus slides a tint plate over a part: its retardation in the
/// dark field (second-order blue) and the light field (whose complement
/// reads blue), in nanometres.
const double _kTintDark = 640;
const double _kTintLight = 350;

/// The share of the tint over a part's face, by night and by day: a faint
/// face, so focus reads as the lit edge band and never as a fill. The edge's
/// own fringe band takes all of it: a small part (a box, a radio, a switch)
/// shows its focus in its edge round a face that keeps its look, so an
/// unchecked box never reads as checked.
const double _kTintFaceDark = 0.04;
const double _kTintFaceLight = 0.06;

/// The share over a focused item's box inside a part (a place on a bar, a
/// page's dot, a group's key, an accordion's heading), by night and by day:
/// an item has no moulded edge of its own, so its box's tint is all that
/// shows its focus.
const double _kTintItemDark = 0.15;
const double _kTintItemLight = 0.22;

/// The share over the clear margin round printed ink, which carries no
/// words: the ink's own words never take the tint.
const double _kTintInkMargin = 0.85;

/// The colour of a part's face of [ground] under the focus tint slid in by
/// [focus], as the shader draws it: labels relieved to it keep a halo that
/// matches the plastic behind them. An [item]'s box takes an item's share.
Color polariscopeTintedFace(
  Color ground,
  MouldOptics optics,
  double focus, {
  bool item = false,
}) {
  if (focus <= 0 || optics.orders <= 0) return ground;
  final light = optics.lightField;
  final share =
      focus *
      (item
          ? (light ? _kTintItemLight : _kTintItemDark)
          : (light ? _kTintFaceLight : _kTintFaceDark));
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

/// A piece of Polariscope plastic, as it makes itself known to the parts
/// inside it: [maybeOf] finds the one a part lies in. Every Polariscope part
/// is one for what lies in it.
///
/// ```dart
/// Builder(
///   builder: (context) {
///     final bands = PolariscopePlastic.maybeOf(context)?.bands;
///     return Text('Strength ${bands?.strength ?? 0}');
///   },
/// )
/// ```
///
/// {@category Theme}
final class PolariscopePlastic {
  PolariscopePlastic._();

  RenderPolariscopeSurface? _surface;

  /// The piece of plastic [context] lies in, or null for none.
  static PolariscopePlastic? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PieceScope>()?.plastic;

  /// The bands the piece shows at rest: its own, or those of the piece it is
  /// cut from; null while it is not laid out.
  PolariscopeBands? get bands {
    final s = _surface;
    return s == null || !s.attached ? null : s._bands;
  }
}

/// Paints a part's material under its child, and makes the part a piece of
/// plastic for the parts inside it ([PolariscopePlastic]).
class PolariscopeSurface extends StatefulWidget {
  /// A surface of [mould] seen through [optics], loaded by [stress].
  const PolariscopeSurface({
    super.key,
    required this.mould,
    required this.optics,
    this.stress,
    this.link,
    this.kind,
    this.child,
  });

  /// The part's moulding.
  final Mould mould;

  /// How the theme shows the material.
  final MouldOptics optics;

  /// The part's live loads and focus, or null for none.
  final PolariscopeStress? stress;

  /// Ties it to words laid out beside it, not in it ([PlasticScope]).
  final PlasticLink? link;

  /// The kind of part, as the theme's [PolariscopeThemeData.merges]
  /// names it: its widget type.
  final Object? kind;

  /// What lies on the part.
  final Widget? child;

  @override
  State<PolariscopeSurface> createState() => _PolariscopeSurfaceState();
}

class _PolariscopeSurfaceState extends State<PolariscopeSurface> {
  final PolariscopePlastic _plastic = PolariscopePlastic._();

  @override
  Widget build(BuildContext context) {
    final mould = widget.mould;
    final host = mould.inherit ? PolariscopePlastic.maybeOf(context) : null;
    // An item with no plastic of its own (a menu's row) is always the piece
    // it lies in; a part given bands of its own is always its own piece.
    final merges =
        host != null &&
        (mould.clear ||
            (mould.bands == null &&
                mergeOf(context, widget.kind) == PolariscopeMerge.merge));
    final child = widget.child;
    return _PolariscopeSurfaceBox(
      mould: mould,
      optics: widget.optics,
      stress: widget.stress,
      link: widget.link,
      plastic: _plastic,
      host: host,
      merges: merges,
      child: child == null
          ? null
          : _PieceScope(plastic: _plastic, child: child),
    );
  }
}

// A piece making itself known to the parts inside it.
class _PieceScope extends InheritedWidget {
  const _PieceScope({required this.plastic, required super.child});

  final PolariscopePlastic plastic;

  @override
  bool updateShouldNotify(_PieceScope oldWidget) =>
      !identical(plastic, oldWidget.plastic);
}

class _PolariscopeSurfaceBox extends SingleChildRenderObjectWidget {
  const _PolariscopeSurfaceBox({
    required this.mould,
    required this.optics,
    required this.stress,
    required this.link,
    required this.plastic,
    required this.host,
    required this.merges,
    super.child,
  });

  final Mould mould;
  final MouldOptics optics;
  final PolariscopeStress? stress;
  final PlasticLink? link;
  final PolariscopePlastic plastic;
  final PolariscopePlastic? host;
  final bool merges;

  @override
  RenderPolariscopeSurface createRenderObject(BuildContext context) =>
      RenderPolariscopeSurface(
          mould: mould,
          optics: optics,
          stress: stress,
          view: RestingScope.maybeOf(context),
          ticking: TickerMode.valuesOf(context).enabled,
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        )
        ..link = link
        ..plastic = plastic
        ..host = host
        ..merges = merges;

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPolariscopeSurface renderObject,
  ) {
    renderObject
      ..mould = mould
      ..optics = optics
      ..stress = stress
      ..view = RestingScope.maybeOf(context)
      ..ticking = TickerMode.valuesOf(context).enabled
      ..link = link
      ..plastic = plastic
      ..host = host
      ..merges = merges
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }
}

/// The plastic under words that are laid out beside it.
class PlasticLink {
  RenderPolariscopeSurface? _surface;
  final Set<OnPlastic> _marks = <OnPlastic>{};
}

/// The words in [child] lie on the [PolariscopeSurface] with the same [link].
class PlasticScope extends SingleChildRenderObjectWidget {
  /// Ties [child] to the plastic of [link].
  const PlasticScope({super.key, required this.link, required super.child});

  /// The tie: a part's own, the same for as long as it lives.
  final PlasticLink link;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlasticScope(link);
}

class _RenderPlasticScope extends RenderProxyBox {
  _RenderPlasticScope(this.link);

  final PlasticLink link;
}

/// Words or a mark on a [RenderPolariscopeSurface]: painted again as the
/// loads on the plastic change, whatever layers lie between.
mixin OnPlastic on RenderBox {
  RenderPolariscopeSurface? _plastic;
  PlasticLink? _link;

  /// How hard the plastic is pressed under this box and close to it, 0 to 1:
  /// a hover's soft load counts for none.
  double get pressUnder {
    final plastic = _link?._surface ?? _plastic;
    if (plastic == null || !plastic.attached) return 0;
    final loads = plastic.carried;
    if (loads.isEmpty) return 0;
    final box = MatrixUtils.transformRect(
      getTransformTo(plastic),
      Offset.zero & size,
    );
    return loads.fold(0, (most, l) => math.max(most, l.pressUnder(box)));
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var node = parent;
    while (node != null) {
      if (node is _RenderPlasticScope) {
        _link = node.link.._marks.add(this);
        break;
      }
      if (node is RenderPolariscopeSurface) {
        _plastic = node.._marks.add(this);
        break;
      }
      node = node.parent;
    }
  }

  @override
  void detach() {
    _link?._marks.remove(this);
    _plastic?._marks.remove(this);
    _link = null;
    _plastic = null;
    super.detach();
  }
}

/// The render object of [PolariscopeSurface].
class RenderPolariscopeSurface extends RenderProxyBox {
  /// A render object of the given values.
  RenderPolariscopeSurface({
    required this._mould,
    required this._optics,
    this._stress,
    this._view,
    this._ticking = true,
    required this._textDirection,
  });

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<PolariscopeLoad>(
        'loads',
        _stress?.loads,
        defaultValue: null,
        ifEmpty: 'none',
      ),
    );
  }

  /// The part's moulding.
  Mould get mould => _mould;
  Mould _mould;
  set mould(Mould value) {
    if (value == _mould) return;
    _mould = value;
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

  /// The handle the parts inside it find it by ([PolariscopePlastic.maybeOf]).
  PolariscopePlastic? get plastic => _plastic;
  PolariscopePlastic? _plastic;
  set plastic(PolariscopePlastic? value) {
    if (identical(value, _plastic)) return;
    if (identical(_plastic?._surface, this)) _plastic!._surface = null;
    _plastic = value;
    value?._surface = this;
  }

  /// The piece it lies in ([PolariscopePlastic.maybeOf]); null for none.
  PolariscopePlastic? get host => _hostPlastic;
  PolariscopePlastic? _hostPlastic;
  set host(PolariscopePlastic? value) {
    if (identical(value, _hostPlastic)) return;
    _hostPlastic = value;
    if (attached) {
      _leaveHost();
      _findHost();
    }
    _changed();
  }

  /// Whether it is cut from the piece it lies in ([host]) and shows that
  /// piece's bands, or is a piece of its own.
  bool get merges => _merges;
  bool _merges = true;
  set merges(bool value) {
    if (value == _merges) return;
    _merges = value;
    _changed();
  }

  /// The tie to words beside it.
  PlasticLink? get link => _link;
  PlasticLink? _link;
  set link(PlasticLink? value) {
    if (value == _link) return;
    if (_link?._surface == this) _link!._surface = null;
    _link = value;
    if (attached) _link?._surface = this;
  }

  /// Where the plastic is seen from, or null for straight ahead.
  RestingView? get view => _view;
  RestingView? _view;
  set view(RestingView? value) {
    if (value == _view) return;
    if (attached) _view?.removeListener(_onView);
    _view = value;
    if (attached) _view?.addListener(_onView);
    _onView();
  }

  /// Whether its bands may drift ([TickerMode]).
  bool get ticking => _ticking;
  bool _ticking;
  set ticking(bool value) {
    if (value == _ticking) return;
    _ticking = value;
    if (value && drawn) markNeedsPaint();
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
  final Set<OnPlastic> _marks = <OnPlastic>{};
  ui.FragmentShader? _shader;
  Paint? _paint;
  final Float32List _u = Float32List(PolariscopeMaterial.uniformFloats);

  void _repaint() {
    markNeedsPaint();
    for (final m in _marks) {
      m.markNeedsPaint();
    }
    for (final m in _link?._marks ?? const <OnPlastic>{}) {
      m.markNeedsPaint();
    }
  }

  void _changed() {
    _repaint();
    if (_lends || _shares) {
      // The part it lies on shows its load, and passes it to all it holds.
      _host!._changed();
      return;
    }
    _ridersChanged();
  }

  void _ridersChanged() {
    for (final r in _riders) {
      r._repaint();
      r._ridersChanged();
    }
  }

  // Whether the part it lies on shows its loads: an item (a menu's row, a
  // day, a chart's field) has no plastic of its own, so a load on it bends
  // the bands of the whole piece, past the item's own box.
  bool get _lends {
    final host = _host;
    return _mould.clear && host != null && host.attached && _bands.strength > 0;
  }

  // Whether it shows the bands of the piece it lies in (a key in a dialog):
  // then a load on it loads that piece's field too, so the bands round it
  // move across its edge with those on it.
  bool get _shares =>
      !_mould.clear && !identical(piece, this) && _bands.strength > 0;

  // The loads put on this part: its own, its moulding's, and those of the
  // parts on it that lend or share theirs, in its coordinates; but for those
  // of [skip], which has its own.
  List<PolariscopeLoad> get _put => _putBut(null);

  List<PolariscopeLoad> _putBut(RenderPolariscopeSurface? skip) => [
    ...?_stress?.loads,
    ..._mould.loads,
    for (final r in _riders)
      if (r._lends || (r._shares && !identical(r, skip)))
        for (final l in r._put)
          PolariscopeLoad(
            MatrixUtils.transformPoint(r.getTransformTo(this), l.position),
            l.force,
            l.core,
            tip: l.tip,
          ),
  ];

  void _onReady() => markNeedsPaint();

  /// The share of its resting colour the piece shows ([Calm]).
  double get calm => _calm;
  double _calm = 1;
  set calm(double v) {
    if (v == _calm) return;
    _calm = v;
    if (attached) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (attached) markNeedsPaint();
      });
    }
  }

  void _onView() {
    final b = _bands;
    if (b.strength > 0 && b.shift > 0 && drawn) markNeedsPaint();
  }

  // The piece whose frozen stress this one shows. A top-level piece (a card,
  // a dialog, a sheet, a menu, a bar) is one cast sheet: whatever lies in it
  // (a key, a field, a chip, a row, a card on a sheet) shows its bands at
  // that place, through its own dye if it has one ([merges], as the nearest
  // scope and the theme choose). A part that does not merge, one
  // given bands of its own, or one with nothing round it, is a piece of its
  // own.
  /// The piece of plastic this one belongs to.
  RenderPolariscopeSurface get piece {
    final host = _host;
    if (host == null || !host.attached || !_merges) return this;
    return host.piece;
  }

  PolariscopeBands get _bands {
    final p = piece;
    return p._mould.bands ?? p._optics.bands;
  }

  // The number the piece was cast with: from its size and its place in the
  // page's layout, so no two pieces are alike, and a piece keeps its own as
  // the page scrolls, slides in or is built again.
  double get _cast {
    if (_number case final n?) return n;
    var x = 0.0;
    var y = 0.0;
    var slivers = 0;
    RenderObject node = this;
    while (true) {
      final up = node.parent;
      if (up == null) break;
      switch (node.parentData) {
        case BoxParentData(:final offset):
          x += offset.dx;
          y += offset.dy;
        case SliverMultiBoxAdaptorParentData(:final layoutOffset):
          y += layoutOffset ?? 0;
        case SliverPhysicalContainerParentData():
          var before = 0;
          up.visitChildren((child) {
            if (identical(child, node)) slivers += before;
            before++;
          });
      }
      node = up;
    }
    // An integer mix that stays within 32 bits on the web too.
    var h = 17;
    for (final v in [
      (x / 4).round(),
      (y / 4).round(),
      (size.width / 4).round(),
      (size.height / 4).round(),
      slivers,
    ]) {
      h = (h * 31 + v) & 0xFFFFF;
      h = ((h ^ (h >> 7)) * 1103) & 0xFFFFF;
    }
    return _number = (h % 4093).toDouble();
  }

  double? _number;

  // Brings the piece's flow to where it has wandered by now, and asks for the
  // next step while it can be seen.
  void _drift() {
    final view = _view;
    if (view == null || _mould.annealed) return;
    final bands = _bands;
    final piece = this.piece;
    // What is read closely stays still: data, and a long list.
    final speed =
        view.still || !_ticking || piece.calm < 1 || bands.strength <= 0
        ? 0.0
        : bands.drift * (1 - (piece.size.height - 420) / 160).clamp(0.0, 1.0);
    piece._wanderTo(view.now, speed);
    if (speed <= 0) return;
    final seen = localToGlobal(Offset.zero) & size;
    if (seen.overlaps(Offset.zero & view.screen)) view.driftOn(this);
  }

  // How long its flow has wandered, in seconds at Polariscope's own speed. It
  // adds up from frame to frame, at most a tenth of a second at a time: a
  // piece that comes back into sight, or whose speed changes, goes on from
  // where it was.
  double _wandered = 0;
  Duration? _drawnAt;

  void _wanderTo(Duration now, double speed) {
    final last = _drawnAt;
    _drawnAt = now;
    if (last == null || speed <= 0) return;
    final passed = (now - last).inMicroseconds / 1e6;
    _wandered += speed * passed.clamp(0.0, 0.1);
  }

  // Where the wander has brought the angles of its flow: each swings by two
  // slow waves whose lengths never meet again, so no loop shows.
  void _writeWander(Float32List u, double number) {
    double part(double v) => v - v.floorToDouble();
    final pace = 0.8 + 0.45 * part(number * 0.7548777);
    const rounds = [0.6180340, 0.7320508, 0.2360680, 0.6457513];
    const seconds = [37.0, 29.0, 41.0, 33.0];
    for (var i = 0; i < 4; i++) {
      final from = 2 * math.pi * part(number * rounds[i] + 0.29 * i);
      final turn = 2 * math.pi * pace * _wandered / seconds[i];
      double swing(double t) =>
          math.sin(t + from) + 0.5 * math.sin(1.618034 * t + 2.3 * from);
      u[44 + i] = 1.5 * (swing(turn) - swing(0));
    }
  }

  // An item that lies on no part (a day on the page) is there only while it is
  // touched: its plastic comes and goes with the load.
  double get _presence => _mould.clear && _host == null && _mould.loads.isEmpty
      ? _stress?.presence ?? 0
      : 1;

  void _writeResting(Float32List u) {
    if (_mould.annealed) return;
    // A link's or a swipe's plastic is clear until it is touched.
    if (_mould.residual == 0 && !_mould.clear && _mould.print == null) return;
    final bands = _bands;
    final piece = this.piece;
    final s = piece.size;
    // A filled part cut from a piece (ink, or a body of dye) shows the piece's
    // bands where they run, at its own strength, and is covered all over as
    // its ink is: its own cover says how much of the piece's whole flow it
    // takes, so it never goes plain in the quiet middle of a dialog or a card.
    final filled =
        !identical(piece, this) && (_mould.print != null || _mould.dyed);
    final mine = filled ? _mould.bands ?? _optics.bands : bands;
    // A box too small for bands would read as a colour it was given; in ink
    // it has one already.
    final tiny = _mould.print != null
        ? 1.0
        : (((filled ? size : s).shortestSide - 22) / 10).clamp(0.0, 1.0);
    // A long plate is a list, and lies calmer.
    final long =
        1 - 0.35 * (((filled ? size : s).height - 420) / 160).clamp(0.0, 1.0);
    final cap = _optics.bandCap;
    final strength =
        math.min(mine.strength, cap) *
        (filled ? calm : piece.calm) *
        long *
        tiny *
        _presence;
    if (strength <= 0) return;
    final view = _view;
    final o = piece == this
        ? Offset.zero
        : MatrixUtils.transformPoint(getTransformTo(piece), Offset.zero);
    final at = localToGlobal(Offset.zero);
    final screen = view?.screen ?? Size.zero;
    // Each piece is seen from where it lies: the eye is over the middle.
    final c = at - o + s.center(Offset.zero);
    final lean = view == null || view.still || screen.isEmpty
        ? Offset.zero
        : Offset(c.dx / screen.width - 0.5, c.dy / screen.height - 0.5);
    final tilt = view?.tilt ?? Offset.zero;
    // uDrift
    if (piece._wandered > 0) piece._writeWander(u, piece._cast);
    // uFilm
    u[96] = strength;
    u[97] = at.dx - o.dx;
    u[98] = (tilt.dx + lean.dx * 0.8) * bands.shift;
    u[99] = (tilt.dy + lean.dy * 0.8) * bands.shift;
    // uFilmBox
    u[100] = s.width;
    u[101] = s.height;
    u[102] = o.dx;
    u[103] = o.dy;
    // uFilmR. One sun shines on all of the page.
    u[104] = piece._mould.shape == MouldShape.part ? piece.drawnRadius : 0;
    u[105] = piece._cast;
    u[106] = at.dy - o.dy - (view?.slide ?? 0) * bands.shift;
    u[107] = math.min(bands.cover, 1);
    // uEdge.x: a filled part's own cover, 1 more (0: the piece's).
    if (filled) u[16] = 1 + math.min(mine.cover, 1);
    // uPrintR
    u[92] = bands.width;
    u[93] = bands.colors;
    // uGrooveP: the most colour a resting mouse may bring.
    u[39] = cap * (0.4 + 0.6 * piece.calm);
  }

  /// Whether it is drawn now: a [Mould.clear] part only while it holds a
  /// load or the focus tint.
  bool get drawn {
    if (size.isEmpty || _mould.opacity <= 0) return false;
    if (!_mould.clear) return true;
    final s = _stress;
    if ((s?.focus ?? 0) > 0) return true;
    return !_lends &&
        (_mould.loads.isNotEmpty || (s?.loads.isNotEmpty ?? false));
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
      concentric(drawnRadius, pull);

  void _findHost() {
    final host = _hostPlastic?._surface;
    if (host == null || identical(host, this)) return;
    _host = host;
    host._riders.add(this);
  }

  void _leaveHost() {
    // An item that goes while it is loaded takes its load with it.
    if (_lends && (_stress?.loads.isNotEmpty ?? false)) {
      _host!.markNeedsPaint();
    }
    _host?._riders.remove(this);
    _host = null;
  }

  // A surface with no child (a plate behind marks) has no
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
    _view?.addListener(_onView);
    _link?._surface = this;
    _findHost();
  }

  @override
  void detach() {
    _stress?.removeListener(_changed);
    PolariscopeMaterial.ready.removeListener(_onReady);
    _view?.removeListener(_onView);
    if (_link?._surface == this) _link!._surface = null;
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
  List<PolariscopeLoad> get carried => _carriedBut(null);

  // The same, but for the loads of [skip] that come back from the parts it
  // rests on: it has them as its own.
  List<PolariscopeLoad> _carriedBut(RenderPolariscopeSurface? skip) {
    final own = _lends ? const <PolariscopeLoad>[] : _putBut(skip);
    final host = _host;
    if (host == null || !host.attached) return own;
    final from = host._carriedBut(this);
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
      _drift();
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
          Paint()..color = m.ground.withValues(alpha: m.ground.a * a),
        );
        final line = m.annealed ? 0.0 : m.outline.clamp(0.0, 1.0);
        if (line > 0) {
          final edge = outlineAgainst(m.ground, light: _optics.lightField);
          canvas.drawRRect(
            rr.deflate(kOutlineWidth / 2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = kOutlineWidth
              ..color = Color.lerp(m.ground, edge, line)!.withValues(alpha: a),
          );
        }
        final ink = m.print;
        if (ink != null) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              offset & size,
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
      MouldShape.part => 0.0,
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
    u[7] = m.opacity.clamp(0.0, 1.0) * PolariscopePaint.opacityScale;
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
    u[15] = o.silhouette * (m.annealed ? 0.7 : (m.residual > 0 ? 1 : 0));
    // uEdge
    u[17] = _kSkin;
    u[18] = m.annealed ? 0 : m.outline.clamp(0.0, 1.0);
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
      // An item's box carries its focus by its tint alone.
      if (u[21] >= 0) u[21] = o.lightField ? _kTintItemLight : _kTintItemDark;
      // A plain item that reaches the part's edge is a slice of it (a
      // group's key, a split button's half): its tint runs out past that
      // edge, its corners outside the part: the part's own outline rounds
      // it there, and it cuts square at its neighbours. A print's band keeps
      // its rounded box.
      const e = 0.5;
      final slice =
          u[21] >= 0 &&
          (box.left <= e ||
              box.top <= e ||
              box.right >= gw - e ||
              box.bottom >= gh - e);
      if (slice) {
        final j = Rect.fromLTRB(
          box.left <= e ? -gw : box.left,
          box.top <= e ? -gh : box.top,
          box.right >= gw - e ? 2 * gw : box.right,
          box.bottom >= gh - e ? 2 * gh : box.bottom,
        );
        u[24] = j.center.dx - gw / 2;
        u[25] = j.center.dy - gh / 2;
        u[26] = math.max(4, j.width / 2);
        u[27] = math.max(4, j.height / 2);
      } else {
        u[24] = box.center.dx - gw / 2;
        u[25] = box.center.dy - gh / 2;
        u[26] = math.max(4, box.width / 2);
        u[27] = math.max(4, math.min(gh / 2, box.height / 2));
      }
    }
    // uSlot
    final slot = m.slot;
    if (slot != null) {
      final hw = slot.height / 2;
      u[28] = slot.left + hw;
      u[29] = slot.right - hw;
      u[30] = slot.center.dy;
      u[31] = hw;
    }
    // uGroove
    for (var i = 0; i < 4; i++) {
      u[32 + i] = i < m.grooves.length ? m.grooves[i] * gw : -1;
    }
    // uGrooveP
    u[36] = _kGroove;
    u[37] = 7;
    u[38] = 1.3;
    u[39] = 0;
    // uNotch
    if (m.notch && m.shape != MouldShape.ring) {
      u[40] = rtl ? gw : 0;
      u[41] = gh / 2;
      // Small enough that its root and the ring ahead of it end 2 px short
      // of a field's text, 14 px in.
      u[42] = (gh * 0.3).clamp(3.5, 4.0);
      // A small part (a check box) is mostly notch: fewer orders keep it
      // calm while it still reads as cut.
      final small = (math.min(gw, gh) / 36).clamp(0.6, 1.0);
      u[43] = k > 0 ? math.max(_kNotch, 1.0 / math.max(k, 0.01)) * small : 0;
    }
    // Loads: own (with their edges) first, then carried ones.
    final own = (_lends ? <PolariscopeLoad>[] : _put)
      ..sort((a, b) => b.force.compareTo(a.force));
    final all = carried;
    final ownCount = math.min(own.length, 4);
    final loads = <(PolariscopeLoad, bool)>[
      for (var i = 0; i < ownCount; i++) (own[i], true),
      for (final l in all.skip(own.length).take(4 - ownCount)) (l, false),
    ];
    for (var i = 0; i < 4; i++) {
      final b = 48 + i * 4;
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
        u[64 + i * 4] = 0;
        u[65 + i * 4] = 0;
        u[66 + i * 4] = 0;
        u[67 + i * 4] = 0;
        u[80 + i] = l.core / 3;
      } else if (mine && m.shape == MouldShape.part) {
        final e = _edgeLoad(p, l.core, gw, gh);
        u[64 + i * 4] = e.$1;
        u[65 + i * 4] = e.$2;
        u[66 + i * 4] = e.$3;
        u[67 + i * 4] = e.$4;
        var band = _edgeBand(p, l.core, gw, gh, radius, e.$3);
        // By day the light field shows a soft load's first order faintly. A
        // small round piece (a calendar's day, a page dot, an icon key) is
        // shallower than the band, which would fade the load everywhere in
        // it: there its field fades from the load's own depth to the outline.
        if (o.lightField &&
            (gw - gh).abs() < 1 &&
            radius >= gw / 2 - 0.5 &&
            gw / 2 < 1.5 * l.core) {
          band = math.min(band, math.max(_depth(p, gw, gh, radius), 3));
        }
        u[80 + i] = band;
      }
    }
    // uPrint, uPrintC
    final ink = m.print;
    if (ink != null && m.shape == MouldShape.part) {
      u[84] = gw / 2;
      u[85] = gh / 2;
      // Focused, the ink pulls back: the tint shows round it, never under it.
      final pull = kTintPull * focus;
      u[86] = math.max(0.5, gw / 2 - pull);
      u[87] = math.max(0.5, gh / 2 - pull);
      u[88] = ink.color.r;
      u[89] = ink.color.g;
      u[90] = ink.color.b;
      u[91] = concentric(radius, pull);
      // uPrintR: the luminance its words need it to keep, negative for a
      // neutral ink, and 2 more where that is a floor. An ink with a hue
      // (danger, a dye's, a key of one's own) keeps it.
      final hued = ink.keepsHue || (o.dye != null && ink.color == o.key);
      final (least, :floor) = o.boundOf(ink.color);
      final bound = math.max(least, 0.001) + (floor ? 2 : 0);
      u[94] = hued || polariscopeHueOf(ink.color).$2 ? bound : -bound;
    }
    final dye = o.dye;
    if (dye != null && (m.dyed || focus > 0)) {
      u[95] = _packDye(dye, body: m.dyed && !m.annealed);
    }
    _writeResting(u);
    u[15] *= _presence;
    // The moulded edge draws a part's outline: a small control's, and a
    // window's, dark enough to find by day.
    if (o.lightField) {
      final least = size.shortestSide;
      u[15] *= m.shape == MouldShape.window || least <= 32 && !m.plate
          ? 3.1
          : (m.plate || m.clear ? 1 : 1.9);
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
    final dep = _depth(p, w, h, r);
    return math.max(dep, 1.5 * c) * (1 - flamant) * _sst(0, 0.5 * rr, rr - dep);
  }

  // How deep [p] lies inside the rounded box w x h of corner radius r.
  double _depth(Offset p, double w, double h, double r) {
    final qx = (p.dx - w / 2).abs() - w / 2 + r;
    final qy = (p.dy - h / 2).abs() - h / 2 + r;
    return math.max(
      0.0,
      -(math.sqrt(math.pow(math.max(qx, 0), 2) + math.pow(math.max(qy, 0), 2)) +
          math.min(math.max(qx, qy), 0) -
          r),
    );
  }
}
