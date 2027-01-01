import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/glass.dart';
import '../theme/motion.dart';
import '../theme/theme.dart';
import 'face.dart';
import 'fading.dart';
import 'outline.dart';
import 'shadow.dart';

/// A box with rounded corners behind [child], in one colour: what all components are drawn on, for one of your own.
///
/// It fades to a new [face] and changes its colour a little when it is hovered or pressed. If its [face] lets something
/// through, that is blurred.
///
/// ```dart
/// OneSurface(
///   face: OneFace(fill: OneTheme.of(context).colors.card),
///   child: const Padding(padding: EdgeInsets.all(18), child: Text('Today')),
/// )
/// ```
///
/// {@category Surfaces}
class OneSurface extends StatefulWidget {
  /// A surface that looks like [face].
  const OneSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.feel,
    this.washes = true,
    this.sinks = false,
    this.wash,
    this.isQuiet = false,
    this.corners = OneRoundedCorners.all,
    this.overhang = EdgeInsets.zero,
    this.opacity,
    this.child,
    this.foreground,
    this.builder,
  }) : assert(child == null || builder == null, 'child or builder, not both'),
       assert(
         (foreground == null) == (builder == null),
         'builder is given the foreground',
       );

  /// How it looks.
  final OneFace face;

  /// Its states: hovered, pressed and focused change how it looks.
  final Set<WidgetState> states;

  /// The values of [OneFeel] for it; null takes those of the theme.
  final OneFeel? feel;

  /// Whether it changes its colour when it is hovered or pressed.
  final bool washes;

  /// Whether it gets a little smaller when it is pressed, as a button does.
  final bool sinks;

  /// The colour that is laid over it then; null takes `OneColors.wash`.
  final Color? wash;

  /// Whether it is beside a chosen one, so that it changes less when it is hovered.
  final bool isQuiet;

  /// Which of its corners are round.
  final OneRoundedCorners corners;

  /// How far the box is drawn beyond [child], such as past the edge of the screen.
  final EdgeInsets overhang;

  /// The opacity of the box, but not of [child].
  final Animation<double>? opacity;

  /// What is on it.
  final Widget? child;

  /// The colour of the text that [builder] builds.
  final Color? foreground;

  /// Builds what is on it, in place of [child], with the colour that can be read at this moment while the box fades
  /// from one colour to another.
  final Widget Function(BuildContext context, Color foreground)? builder;

  @override
  State<OneSurface> createState() => _OneSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OneFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

// One number on its way to another, on a spring.
class _Value {
  _Value(this.x) : to = x;

  double x;
  double v = 0;
  double to;
  SpringSimulation? _way;
  double _since = 0;

  bool get moves => _way != null;

  void land(double value) {
    x = to = value;
    v = 0;
    _way = null;
  }

  void aim(double value, SpringDescription spring, double now) {
    if (value == to) return;
    to = value;
    _way = rawSpringSimulation(spring, from: x, to: value, velocity: v);
    _since = now;
  }

  void step(double now) {
    final way = _way;
    if (way == null) return;
    final t = now - _since;
    x = way.x(t);
    v = way.dx(t);
    if (way.isDone(t)) land(to);
  }
}

class _Numbers extends ChangeNotifier {
  final _Value mix = _Value(1);
  final _Value wash = _Value(0);
  final _Value opacity = _Value(1);
  final _Value line = _Value(0);
  final _Value edge = _Value(0);
  final _Value radius = _Value(0);
  final _Value sink = _Value(0);
  Color from = const Color(0x00000000);
  Color fill = const Color(0x00000000);

  late final List<_Value> all = [
    mix,
    wash,
    opacity,
    line,
    edge,
    radius,
    sink,
    ring,
  ];

  // The focus ring: its corners are its own, as a row is round only while it has the focus.
  final _Value ring = _Value(0);
  OneRoundedCorners ringCorners = OneRoundedCorners.all;
  double ringSmooth = 0, ringGap = 0;

  // As in a browser, each colour counts for as much as it is seen. With Color.lerp the black in a grey that one sees
  // through would show on the way.
  Color get color {
    final t = mix.x.clamp(0.0, 1.0);
    if (mix.x == 1) return fill;
    if (from.a == fill.a) return Color.lerp(from, fill, t)!;
    final seen = ui.lerpDouble(from.a, fill.a, t)!;
    if (seen <= 0) return fill.withValues(alpha: 0);
    return Color.lerp(from, fill, fill.a * t / seen)!.withValues(alpha: seen);
  }

  bool get moves => all.any((value) => value.moves);

  void changed() => notifyListeners();
}

class _OneSurfaceState extends State<OneSurface>
    with SingleTickerProviderStateMixin {
  final _Numbers _n = _Numbers();
  late final Ticker _ticker = createTicker(_tick);
  double _now = 0;
  Duration _last = Duration.zero;
  OneColors? _colors;
  late OneFeel _feel;

  // Its piece stays the same where one that is seen through gets a layer of its
  // own round it.
  final GlobalKey _whole = GlobalKey(debugLabel: 'OneSurface');

  // The colour of the words by now, and the one they come from; null at rest.
  Color? _ink, _fromInk;

  Color? get _inkNow => switch ((_fromInk, widget.foreground)) {
    (final from?, final to?) => RawPalette.lerpForeground(
      from,
      to,
      _n.mix.x,
      // As they are seen on the card: mixed, they are what is drawn.
      onA: Color.alphaBlend(_n.from, _colors!.card),
      onB: Color.alphaBlend(_n.fill, _colors!.card),
    ),
    (_, final to) => to,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
  }

  @override
  void didUpdateWidget(OneSurface old) {
    super.didUpdateWidget(old);
    _aim();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _n.dispose();
    super.dispose();
  }

  bool get _pressed =>
      widget.states.contains(WidgetState.pressed) &&
      !widget.states.contains(WidgetState.disabled);

  void _aim() {
    final mode = RawMotionScope.of(context);
    final policy = RawMotionPolicy(mode: mode);
    SpringDescription effect(RawMotion motion) => switch (motion) {
      RawSpringMotion(:final dampingRatio, :final stiffness) => policy.effects(
        dampingRatio: dampingRatio,
        stiffness: stiffness,
      ),
      _ => policy.effects(dampingRatio: 1, stiffness: 400),
    };
    _feel = oneFeelOf(context, own: widget.feel);
    final colors = OneTheme.of(context).colors;
    final first = _colors == null;
    final turned = _colors != colors;
    _colors = colors;
    final face = widget.face;
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final washTo = !widget.washes || off
        ? 0.0
        : _pressed
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? (widget.isQuiet && !colors.isDark ? 0.3 : 0.55)
        : 0.0;
    final wash = washTo * _feel.press!;
    final sink = widget.sinks && _pressed && mode == RawMotionMode.full
        ? math.min(_feel.press!, 4.0)
        : 0.0;
    if (face.line > 0) {
      // It keeps them until it has faded.
      if (first || mode == RawMotionMode.off || _n.line.x < 0.01) {
        _n.ring.land(face.radius);
      } else {
        _n.ring.aim(face.radius, effect(OneMotion.pressIn), _now);
      }
      _n
        ..ringCorners = widget.corners
        ..ringSmooth = face.smooth
        ..ringGap = face.lineGap;
    }
    if (first || mode == RawMotionMode.off) {
      _n
        ..fill = face.fill
        ..mix.land(1)
        ..wash.land(wash)
        ..opacity.land(face.opacity)
        ..line.land(face.line)
        ..edge.land(face.edge == null ? 0 : face.edgeWidth)
        ..radius.land(face.radius)
        ..sink.land(sink);
      _fromInk = null;
      _ink = widget.foreground;
      if (!first) _n.changed();
      return;
    }
    if (face.fill != _n.fill) {
      _fromInk = turned ? null : _ink;
      if (turned) {
        // From light to dark the page turns at once, and its pieces with it.
        _n
          ..fill = face.fill
          ..mix.land(1);
      } else {
        _n
          ..from = _n.color
          ..fill = face.fill
          ..mix.land(0)
          ..mix.aim(1, effect(OneMotion.color), _now);
      }
    }
    _ink = _inkNow;
    _n
      ..wash.aim(
        wash,
        effect(_pressed ? OneMotion.pressIn : OneMotion.pressOut),
        _now,
      )
      ..opacity.aim(face.opacity, effect(OneMotion.pressIn), _now)
      ..line.aim(face.line, effect(OneMotion.pressIn), _now)
      ..edge.aim(
        face.edge == null ? 0 : face.edgeWidth,
        effect(OneMotion.pressIn),
        _now,
      )
      ..radius.aim(face.radius, effect(OneMotion.pressIn), _now)
      ..sink.aim(
        sink,
        ((_pressed ? OneMotion.pressIn : OneMotion.comesBack)
                as RawSpringMotion)
            .spring,
        _now,
      );
    _n.changed();
    _wake();
  }

  void _wake() {
    if (_ticker.isActive || !_n.moves) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    _now += (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    for (final value in _n.all) {
      value.step(_now);
    }
    _n.changed();
    if (_inkNow case final ink when ink != _ink) setState(() => _ink = ink);
    if (!_n.moves) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = OneTheme.of(context).colors;
    // The first piece of what fades in fades by itself, and what is on it as
    // one picture.
    final fading = OneFading.maybeOf(context);
    final child = widget.builder?.call(context, _ink!) ?? widget.child;
    final shares = RawBackdropScope.shares;
    final piece = _Piece(
      key: shares ? _whole : null,
      numbers: _n,
      face: widget.face,
      wash: widget.wash ?? colors.wash,
      line: colors.ink,
      isDark: colors.isDark,
      lift: _feel.lift!,
      glass: MediaQuery.maybeHighContrastOf(context) ?? false
          ? OneGlass.solid
          : _feel.glass!,
      corners: widget.corners,
      overhang: widget.overhang,
      opacity: widget.opacity ?? fading,
      far: OneThrough.of(context),
      group: BackdropGroup.of(context)?.backdropKey,
      child: fading == null || child == null
          ? child
          : OneFading(
              opacity: null,
              child: FadeTransition(opacity: fading, child: child),
            ),
    );
    return shares && widget.face.through > 0
        ? RawBackdropSurface(child: piece)
        : piece;
  }
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    super.key,
    required this.numbers,
    required this.face,
    required this.wash,
    required this.line,
    required this.isDark,
    required this.lift,
    required this.glass,
    required this.corners,
    required this.overhang,
    required this.opacity,
    required this.far,
    required this.group,
    super.child,
  });

  final _Numbers numbers;
  final OneFace face;
  final Color wash, line;
  final bool isDark;
  final double lift;
  final OneGlass glass;
  final OneRoundedCorners corners;
  final EdgeInsets overhang;
  final Animation<double>? opacity;
  final Animation<double> far;

  // Pieces of one group share what they blur.
  final BackdropKey? group;

  // How much of what lies behind comes through.
  double get through =>
      (face.through * glass.through! * far.value).clamp(0.0, 1.0);

  bool get blurs => through > 0 && glass.blur! > 0;

  @override
  RenderOneSurface createRenderObject(BuildContext context) =>
      RenderOneSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderOneSurface box) =>
      box._set(this);
}

/// The render object of a [OneSurface].
///
/// {@category Surfaces}
class RenderOneSurface extends RenderProxyBox {
  RenderOneSurface._(this._piece);

  _Piece _piece;

  final LayerHandle<TransformLayer> _smaller = LayerHandle();
  final LayerHandle<ClipRRectLayer> _round = LayerHandle();
  final LayerHandle<ClipPathLayer> _smooth = LayerHandle();
  final LayerHandle<BackdropFilterLayer> _behind = LayerHandle();
  final LayerHandle<RawBackdropBlurLayer> _shared = LayerHandle();

  late bool _blurs = _piece.blurs;

  @override
  bool get alwaysNeedsCompositing => _blurs;

  void _look() {
    if (_blurs != _piece.blurs) {
      _blurs = _piece.blurs;
      markNeedsCompositingBitsUpdate();
    }
    if (_piece.face.through > 0) markNeedsPaint();
  }

  void _set(_Piece piece) {
    final old = _piece;
    _piece = piece;
    if (attached) {
      if (old.far != piece.far) {
        old.far.removeListener(_look);
        piece.far.addListener(_look);
      }
      if (old.numbers != piece.numbers) {
        old.numbers.removeListener(markNeedsPaint);
        piece.numbers.addListener(markNeedsPaint);
      }
      if (old.opacity != piece.opacity) {
        old.opacity?.removeListener(markNeedsPaint);
        piece.opacity?.addListener(markNeedsPaint);
      }
    }
    if (old.overhang != piece.overhang) markNeedsLayout();
    _look();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _piece.numbers.addListener(markNeedsPaint);
    _piece.opacity?.addListener(markNeedsPaint);
    _piece.far.addListener(_look);
    _look();
  }

  @override
  void detach() {
    _piece.numbers.removeListener(markNeedsPaint);
    _piece.opacity?.removeListener(markNeedsPaint);
    _piece.far.removeListener(_look);
    super.detach();
  }

  @override
  void dispose() {
    _smaller.layer = null;
    _dropBlur();
    super.dispose();
  }

  void _dropBlur() {
    _round.layer = null;
    _smooth.layer = null;
    _behind.layer = null;
    _shared.layer = null;
  }

  Rect get _box => _piece.overhang.inflateRect(Offset.zero & size);

  @override
  Rect get paintBounds => _box.inflate(
    math.max(oneShadowReach(_piece.face.shadows), switch (_piece.face.lift) {
      OneLift.none => 5,
      OneLift.slight => 14,
      OneLift.low => 34,
      OneLift.high => 56,
    }),
  );

  // A button of 76 gets 2.8 narrower under a press, a wide one never more than
  // 8.
  double get _scale {
    final sink = _piece.numbers.sink.x;
    return sink == 0 || size.isEmpty
        ? 1
        : 1 - sink * math.min(0.037, 8 / size.width);
  }

  Matrix4? get _transform {
    final scale = _scale;
    if (scale == 1) return null;
    final middle = size.center(Offset.zero);
    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final own = _transform;
    if (own != null) transform.multiply(own);
    super.applyPaintTransform(child, transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final transform = _transform;
    if (transform == null) {
      _smaller.layer = null;
      _paint(context, offset);
    } else {
      _smaller.layer = context.pushTransform(
        needsCompositing,
        offset,
        transform,
        _paint,
        oldLayer: _smaller.layer,
      );
    }
  }

  void _paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) {
      super.paint(context, offset);
      return;
    }
    final n = _piece.numbers;
    final face = _piece.face;
    final glass = _piece.glass;
    final through = _piece.through;
    final shown =
        n.opacity.x.clamp(0.0, 1.0) *
        (_piece.opacity?.value ?? 1).clamp(0.0, 1.0);
    final outline = OneOutline(
      _box.shift(offset),
      math.max(0, n.radius.x),
      smooth: face.smooth,
      corners: _piece.corners,
    );
    final own = face.through > 0 ? glass.tint ?? n.color : n.color;
    final cover = n.color.a * (1 - through);
    final alpha = cover * shown;
    final lifted =
        face.lift != OneLift.none && _piece.lift > 0 && alpha > 0.002;
    if (face.shadows case final own?) {
      if (shown > 0.002) {
        onePaintStyleShadows(
          context.canvas,
          outline,
          own,
          shown,
          isClear: cover < 0.995,
        );
      }
    } else if (lifted) {
      _paintShadow(context.canvas, outline, shown);
    }
    if (_blurs && shown > 0.002) {
      _paintBehind(context, outline, own.withValues(alpha: cover), shown);
    } else {
      _dropBlur();
      if (alpha > 0.002) {
        outline.draw(
          context.canvas,
          Paint()..color = own.withValues(alpha: alpha),
        );
      }
    }
    final canvas = context.canvas;
    if (lifted && face.edge == null && face.rim == null) {
      // A button on the page has hardly any.
      final least = face.lift == OneLift.slight ? 0.3 : 1.0;
      _paintLight(canvas, outline, shown * glass.edge! * least);
    }
    final edge = face.edge;
    if (face.rim == null && edge != null && n.edge.x > 0.05) {
      final width = n.edge.x;
      outline
          .deflate(width / 2)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width
              ..color = edge.withValues(alpha: edge.a * shown),
          );
    }
    super.paint(context, offset);
    if (face.rim case final rim?
        when rim.style != BorderStyle.none && shown > 0.002) {
      outline
          .deflate(rim.width / 2)
          .draw(
            context.canvas,
            rim.toPaint()
              ..color = rim.color.withValues(alpha: rim.color.a * shown),
          );
    }
    // Over what stands on it too: the whole piece gets darker.
    if (n.wash.x > 0.001) {
      final wash = _piece.wash;
      outline.draw(
        context.canvas,
        Paint()
          ..color = wash.withValues(
            alpha: (wash.a * n.wash.x).clamp(0.0, 1.0) * shown,
          ),
      );
    }
    if (n.line.x > 0.01) {
      OneOutline(
            outline.rect,
            math.max(0, n.ring.x),
            smooth: n.ringSmooth,
            corners: n.ringCorners,
          )
          .deflate(-n.ringGap - 1)
          .draw(
            context.canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _piece.line.withValues(
                alpha: _piece.line.a * n.line.x.clamp(0.0, 1.0),
              ),
          );
    }
  }

  // What lies behind, blurred and more vivid, under the piece's own colour.
  void _paintBehind(
    PaintingContext context,
    OneOutline outline,
    Color tint,
    double shown,
  ) {
    // The blur is whole from the start and fades in with the rest: one that
    // grows costs the graphics card a new program at every few steps.
    final bar = _piece.face.lift == OneLift.low;
    final sigma = (bar ? 17.0 : 24.0) * _piece.glass.blur!;
    final box = outline.rect;
    // Pieces of one group have their blur together in a browser where it has the
    // same colours: each is tinted by itself then.
    final tintsAfter = RawBackdropScope.shares && _piece.group != null;
    final colors = _under(
      tintsAfter ? const Color(0x00000000) : tint,
      1 + (bar ? 0.8 : 2.1) * _piece.glass.vividness!,
    );
    if (RawBackdropScope.shares) {
      _round.layer = null;
      _smooth.layer = null;
      _behind.layer = null;
      final layer = _shared.layer ??= RawBackdropBlurLayer();
      layer
        ..outline = outline.smooth < 0.01 ? outline.circles : outline.toPath()
        ..sigma = sigma
        ..colors = colors
        ..grouped = _piece.group != null
        ..opacity = shown;
      context.pushLayer(layer, (context, _) {
        if (!tintsAfter) return;
        context.canvas.drawRect(box.inflate(1), Paint()..color = tint);
      }, Offset.zero);
      return;
    }
    _shared.layer = null;
    void behind(PaintingContext context, Offset _) {
      final layer = _behind.layer ??= BackdropFilterLayer();
      layer.backdropKey = _piece.group;
      layer.filter = ui.ImageFilter.compose(
        outer: ColorFilter.matrix(colors),
        inner: ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.mirror,
        ),
      );
      context.pushLayer(layer, (context, _) {
        context.canvas.drawRect(
          box.inflate(1),
          Paint()
            ..blendMode = BlendMode.dstIn
            ..color = Color.fromRGBO(0, 0, 0, shown),
        );
      }, Offset.zero);
    }

    if (outline.smooth < 0.01) {
      _smooth.layer = null;
      _round.layer = context.pushClipRRect(
        true,
        Offset.zero,
        box,
        outline.circles,
        behind,
        oldLayer: _round.layer,
      );
    } else {
      _round.layer = null;
      _smooth.layer = context.pushClipPath(
        true,
        Offset.zero,
        box,
        outline.toPath(),
        behind,
        oldLayer: _smooth.layer,
      );
    }
  }

  // Colours [by] times as far from their grey, with [tint] over them. Both in
  // one step: a strong colour is not cut off before the tint calms it.
  static List<double> _under(Color tint, double by) {
    final left = 1 - tint.a;
    final r = 0.2126 * (1 - by) * left;
    final g = 0.7152 * (1 - by) * left;
    final b = 0.0722 * (1 - by) * left;
    final own = by * left;
    final over = tint.a * 255;
    return [
      r + own, g, b, 0, tint.r * over, //
      r, g + own, b, 0, tint.g * over, //
      r, g, b + own, 0, tint.b * over, //
      0, 0, 0, 1, 0, //
    ];
  }

  // A thin line of light just inside the edge of what floats.
  void _paintLight(Canvas canvas, OneOutline outline, double strength) {
    if (strength <= 0) return;
    final dark = _piece.isDark;
    outline
        .deflate(dark ? 0.5 : 0.4)
        .draw(
          canvas,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = dark ? 1 : 0.8
            ..color = Color.fromRGBO(
              255,
              255,
              255,
              math.min((dark ? 0.055 : 0.7) * strength, 1),
            ),
        );
  }

  void _paintShadow(Canvas canvas, OneOutline outline, double shown) =>
      onePaintShadow(
        canvas,
        outline,
        _piece.face.lift,
        strength: shown * _piece.lift,
        isDark: _piece.isDark,
        edged: _piece.face.edge != null,
      );
}
