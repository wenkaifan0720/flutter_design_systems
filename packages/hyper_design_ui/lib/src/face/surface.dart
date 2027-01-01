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
import 'bend.dart';
import 'face.dart';
import 'fading.dart';
import 'ground.dart';
import 'light.dart';
import 'outline.dart';
import 'ring.dart';
import 'scene.dart' show hyperPictureOf;
import 'touch.dart';

/// A box with rounded corners behind [child], in one colour or of glass: what
/// all components are drawn on, for one of your own.
///
/// It fades to a new [face], changes its colour a little when it is hovered or
/// pressed, and gets smaller under a finger if it has a [sink].
///
/// ```dart
/// HyperSurface(
///   face: HyperFace(fill: HyperTheme.of(context).colors.card),
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Today')),
/// )
/// ```
///
/// {@category Surfaces}
class HyperSurface extends StatefulWidget {
  /// A surface that looks like [face].
  const HyperSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.feel,
    this.sink,
    this.tilts = false,
    this.washes = true,
    this.wash,
    this.hoverBy = 1,
    this.pressBy = 1,
    this.corners = HyperRoundedCorners.all,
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
  final HyperFace face;

  /// Its states: hovered, pressed and focused change how it looks.
  final Set<WidgetState> states;

  /// The values of [HyperFeel] for it; null takes those of the theme.
  final HyperFeel? feel;

  /// How small it gets under a finger, as a share of its size; null keeps its
  /// size.
  final double? sink;

  /// Whether it tilts toward the finger, as a card does.
  final bool tilts;

  /// Whether it changes its colour when it is hovered or pressed.
  final bool washes;

  /// The colour that is laid over it then; null takes `HyperColors.wash`.
  final Color? wash;

  /// How strongly it changes when it is hovered; 1 is the usual strength. In
  /// dark mode it is never less.
  final double hoverBy;

  /// How strongly it changes when it is pressed; 1 is the usual strength.
  final double pressBy;

  /// Which of its corners are round.
  final HyperRoundedCorners corners;

  /// How far the box is drawn beyond [child], such as past the edge of the
  /// screen.
  final EdgeInsets overhang;

  /// The opacity of the box, but not of [child].
  final Animation<double>? opacity;

  /// What is on it.
  final Widget? child;

  /// The colour of the text that [builder] builds.
  final Color? foreground;

  /// Builds what is on it, in place of [child], with the colour that can be
  /// read at this moment while the box fades from one colour to another.
  final Widget Function(BuildContext context, Color foreground)? builder;

  @override
  State<HyperSurface> createState() => _HyperSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('sink', sink, defaultValue: null))
      ..add(FlagProperty('tilts', value: tilts, ifTrue: 'tilts'));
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
  final _Value sink = _Value(1);
  final _Value rx = _Value(0);
  final _Value ry = _Value(0);
  final _Value radius = _Value(0);
  Color from = const Color(0x00000000);
  Color fill = const Color(0x00000000);

  // The colour that is laid over it, and the one it comes from.
  Color washFrom = const Color(0xFF000000);
  Color washFill = const Color(0xFF000000);

  late final List<_Value> all = [
    mix,
    wash,
    opacity,
    line,
    edge,
    sink,
    rx,
    ry,
    radius,
    ring,
  ];

  // The focus ring: its corners are its own, as a row is round only while it
  // has the focus.
  final _Value ring = _Value(0);
  HyperRoundedCorners ringCorners = HyperRoundedCorners.all;
  double ringSmooth = 0, ringGap = 0;

  // As in a browser, each colour counts for as much as it is seen. With
  // Color.lerp the black in a grey that one sees through would show on the way.
  Color get color {
    final t = mix.x.clamp(0.0, 1.0);
    if (mix.x == 1) return fill;
    if (from.a == fill.a) return Color.lerp(from, fill, t)!;
    final seen = ui.lerpDouble(from.a, fill.a, t)!;
    if (seen <= 0) return fill.withValues(alpha: 0);
    return Color.lerp(from, fill, fill.a * t / seen)!.withValues(alpha: seen);
  }

  Color get washColor => mix.x == 1
      ? washFill
      : Color.lerp(washFrom, washFill, mix.x.clamp(0.0, 1.0))!;

  bool get moves => all.any((value) => value.moves);

  void changed() => notifyListeners();
}

class _HyperSurfaceState extends State<HyperSurface>
    with SingleTickerProviderStateMixin {
  final _Numbers _n = _Numbers();
  late final Ticker _ticker = createTicker(_tick);
  double _now = 0;
  Duration _last = Duration.zero;
  HyperPointer? _pointer;
  HyperColors? _colors;

  // Its piece stays the same where glass gets a layer of its own round it.
  final GlobalKey _whole = GlobalKey(debugLabel: 'HyperSurface');
  late HyperFeel _feel;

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
  HyperLightState? _light;
  bool _lights = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _light = HyperLightScope.maybeOf(context);
    final pointer = widget.tilts || _light != null
        ? HyperTouch.maybeOf(context)
        : null;
    if (pointer != _pointer) {
      _pointer?.removeListener(_lean);
      _pointer = pointer?..addListener(_lean);
    }
    _aim();
  }

  @override
  void didUpdateWidget(HyperSurface old) {
    super.didUpdateWidget(old);
    _aim();
  }

  @override
  void dispose() {
    _pointer?.removeListener(_lean);
    if (_lights) _light?.release();
    _ticker.dispose();
    _n.dispose();
    super.dispose();
  }

  bool get _pressed =>
      widget.states.contains(WidgetState.pressed) &&
      !widget.states.contains(WidgetState.disabled);

  bool _asked = false;

  // A white piece on the page stays whiter than the page under a pointer: as
  // grey as that it would be gone.
  static bool _isPaler(HyperColors colors, HyperFace face) =>
      !colors.isDark &&
      !colors.isScene &&
      face.fill.a == 1 &&
      face.fill.computeLuminance() > colors.page.computeLuminance();

  // Half a wash lights a card up, but on black it is still black.
  double _hoverBy(HyperColors colors) =>
      colors.isDark &&
          !colors.isScene &&
          HyperGround.of(context) == HyperGroundKind.page
      ? math.max(widget.hoverBy, 1)
      : widget.hoverBy;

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
    _feel = hyperFeelOf(context, own: widget.feel);
    final colors = HyperTheme.of(context).colors;
    final first = _colors == null;
    final turned = _colors != colors;
    _colors = colors;
    _shine();
    final face = widget.face;
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final washTo = !widget.washes || off
        ? 0.0
        : _pressed
        ? (colors.isDark ? 0.12 : 0.078) * widget.pressBy
        : states.contains(WidgetState.focused) && face.line > 0
        ? (colors.isDark ? 0.12 : 0.08)
        : states.contains(WidgetState.hovered)
        ? (colors.isDark ? 0.06 : 0.05) *
              math.min(_hoverBy(colors), _isPaler(colors, face) ? 0.5 : 1)
        : 0.0;
    final wash = math.min(washTo * _feel.press!, 1.0);
    final washColor = widget.wash ?? colors.wash;
    if (face.line > 0) {
      // It keeps them until it has faded.
      if (first || mode == RawMotionMode.off || _n.line.x < 0.01) {
        _n.ring.land(face.radius);
      } else {
        _n.ring.aim(face.radius, effect(HyperMotion.pressIn), _now);
      }
      _n
        ..ringCorners = widget.corners
        ..ringSmooth = face.smooth
        ..ringGap = face.lineGap;
    }
    if (first || mode == RawMotionMode.off) {
      _n
        ..fill = face.fill
        ..washFill = washColor
        ..mix.land(1)
        ..wash.land(wash)
        ..opacity.land(face.opacity)
        ..line.land(face.line)
        ..edge.land(face.edge == null ? 0 : face.edgeWidth)
        ..radius.land(face.radius);
      _give(mode, land: true);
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
          ..washFill = washColor
          ..mix.land(1);
      } else {
        // A white wash on a dark piece turns black as the piece gets light, in
        // step with it: at once it would be a dark moment between the two.
        _n
          ..from = _n.color
          ..washFrom = _n.washColor
          ..fill = face.fill
          ..washFill = washColor
          ..mix.land(0)
          ..mix.aim(1, effect(HyperMotion.color), _now);
      }
    } else if (washColor != _n.washFill) {
      _n
        ..washFrom = washColor
        ..washFill = washColor;
    }
    _ink = _inkNow;
    _n
      ..wash.aim(
        wash,
        effect(
          _pressed
              ? HyperMotion.pressIn
              : wash > _n.wash.x
              ? HyperMotion.hoverIn
              : _n.wash.x > 0.06
              ? HyperMotion.pressOut
              : HyperMotion.hoverOut,
        ),
        _now,
      )
      ..opacity.aim(face.opacity, effect(HyperMotion.pressIn), _now)
      ..line.aim(face.line, effect(HyperMotion.pressIn), _now)
      ..edge.aim(
        face.edge == null ? 0 : face.edgeWidth,
        effect(HyperMotion.pressIn),
        _now,
      )
      ..radius.aim(face.radius, effect(HyperMotion.pressIn), _now);
    _give(mode);
    _n.changed();
    _wake();
  }

  // Turns the light up under a press on glass, and down again after it.
  void _shine() {
    final light = _light;
    if (light == null || _pressed == _lights) return;
    if (!_pressed) {
      _lights = false;
      light.release();
      return;
    }
    if (_feel.glass!.light! <= 0 ||
        !(_colors!.isScene ||
            widget.face.material == HyperMaterial.glass ||
            HyperGround.of(context) == HyperGroundKind.glass)) {
      return;
    }
    final box = context.findRenderObject();
    final at =
        _pointer?.position ??
        (box is RenderBox && box.attached && box.hasSize
            ? box.localToGlobal(box.size.center(Offset.zero))
            : null);
    if (at == null) return;
    _lights = true;
    light.press(at, still: _still);
  }

  bool get _still => RawMotionScope.of(context) != RawMotionMode.full;

  // The size and the tilt a press asks for. Under Reduce Motion a piece stays
  // where it is.
  void _give(RawMotionMode mode, {bool land = false}) {
    final give = _feel.give!;
    final still = mode != RawMotionMode.full;
    final down = _pressed && !still;
    final size = down && give.sinks ? widget.sink ?? 1 : 1.0;
    var rx = 0.0, ry = 0.0;
    if (down && widget.tilts && give.tilts) {
      final box = context.findRenderObject();
      final at = _pointer?.position;
      if (at != null && box is RenderBox && box.attached && box.hasSize) {
        final place = box.globalToLocal(at);
        final x = (place.dx / box.size.width - 0.5).clamp(-0.5, 0.5);
        final y = (place.dy / box.size.height - 0.5).clamp(-0.5, 0.5);
        const most = 16 * math.pi / 180;
        rx = -y * most;
        ry = x * most;
      }
    }
    if (land) {
      _n
        ..sink.land(size)
        ..rx.land(rx)
        ..ry.land(ry);
      return;
    }
    const s = HyperMotion.sink as RawSpringMotion;
    const t = HyperMotion.tilt as RawSpringMotion;
    _n
      ..sink.aim(size, s.spring, _now)
      ..rx.aim(rx, t.spring, _now)
      ..ry.aim(ry, t.spring, _now);
  }

  // The pointer moved: the tilt follows it, once a frame.
  void _lean() {
    final at = _pointer?.position;
    // Under Reduce Motion the light stays where the finger came down.
    if (_lights && at != null && !_still) _light?.light.move(at);
    if (_asked || !_pressed || !widget.tilts) return;
    _asked = true;
    SchedulerBinding.instance
      ..scheduleFrameCallback((_) {
        _asked = false;
        if (!mounted) return;
        _give(RawMotionScope.of(context));
        _wake();
      })
      ..ensureVisualUpdate();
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
    final colors = HyperTheme.of(context).colors;
    // The first piece of what fades in fades by itself, and what is on it as
    // one picture.
    final fading = HyperFading.maybeOf(context);
    final child = widget.builder?.call(context, _ink!) ?? widget.child;
    final material = widget.face.material;
    final glass =
        material == HyperMaterial.glass ||
            material == HyperMaterial.card && colors.isScene
        ? _feel.glass
        : null;
    // Only what lies on the picture itself bends it, and only where it is
    // clear: nobody sees it through a blur.
    final picture =
        glass != null &&
            material == HyperMaterial.card &&
            glass.bend! > 0 &&
            glass.bendDepth! > 0 &&
            widget.corners == HyperRoundedCorners.all
        ? hyperPictureOf(
            context,
            under: context
                .findAncestorStateOfType<_HyperSurfaceState>()
                ?.context,
          )
        : null;
    final shares = RawBackdropScope.shares;
    final piece = _Piece(
      key: shares ? _whole : null,
      numbers: _n,
      face: widget.face,
      ring: hyperRing(colors, _feel.accent ?? colors.accent),
      isDark: colors.isDark,
      isScene: colors.isScene,
      lift: _feel.lift!,
      glass: glass,
      bent: picture == null
          ? null
          : _Bent(picture.$1, picture.$2, _scrolls(context)),
      light: _light?.light,
      group: material == HyperMaterial.glass
          ? BackdropGroup.of(context)?.backdropKey
          : null,
      mirrors: Directionality.maybeOf(context) == TextDirection.rtl,
      corners: widget.corners,
      overhang: widget.overhang,
      opacity: widget.opacity ?? fading,
      child: fading == null || child == null
          ? child
          : HyperFading(
              opacity: null,
              child: FadeTransition(opacity: fading, child: child),
            ),
    );
    return shares && material == HyperMaterial.glass
        ? RawBackdropSurface(child: piece)
        : piece;
  }

  // What moves the piece over the picture without building it.
  static List<Listenable> _scrolls(BuildContext context) {
    final list = <Listenable>[];
    var near = Scrollable.maybeOf(context);
    while (near != null) {
      list.add(near.position);
      near = near.context.findAncestorStateOfType<ScrollableState>();
    }
    return list;
  }
}

// The picture under a piece, the box it fills and what moves the piece on it.
class _Bent {
  _Bent(this.picture, this.scene, this.scrolls)
    : changes = Listenable.merge([picture, HyperBend.isReady, ...scrolls]);

  final HyperPicture picture;
  final RenderBox? Function() scene;
  final List<Listenable> scrolls;
  final Listenable changes;

  @override
  bool operator ==(Object other) =>
      other is _Bent &&
      other.picture == picture &&
      listEquals(other.scrolls, scrolls);

  @override
  int get hashCode => Object.hash(picture, Object.hashAll(scrolls));
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    super.key,
    required this.numbers,
    required this.face,
    required this.ring,
    required this.isDark,
    required this.isScene,
    required this.lift,
    required this.glass,
    required this.bent,
    required this.light,
    required this.group,
    required this.mirrors,
    required this.corners,
    required this.overhang,
    required this.opacity,
    super.child,
  });

  final _Numbers numbers;
  final HyperFace face;
  final Color ring;
  final bool isDark, isScene;
  final double lift;

  /// Its glass; null for one colour.
  final HyperGlass? glass;

  /// The image that its edge bends; null for a flat edge.
  final _Bent? bent;

  /// The light of a finger that presses near it.
  final HyperLight? light;

  /// Surfaces with the same key share their blur.
  final BackdropKey? group;

  /// Whether the light comes from the other side, for a language that is read
  /// from right to left.
  final bool mirrors;

  final HyperRoundedCorners corners;
  final EdgeInsets overhang;
  final Animation<double>? opacity;

  /// Whether what is behind it shows through, blurred.
  bool get blurs {
    final own = glass;
    return own != null &&
        face.material == HyperMaterial.glass &&
        own.blur! > 0 &&
        face.fill.a * own.tint! < 0.995;
  }

  @override
  RenderHyperSurface createRenderObject(BuildContext context) =>
      RenderHyperSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderHyperSurface box) =>
      box._set(this);
}

/// Whether Flutter makes a new image of each clip that isn't a rounded box, in
/// every frame of a scroll, as a web build without WebAssembly does. For tests.
@visibleForTesting
bool? debugHyperPicturesClips;

bool get _picturesClips => debugHyperPicturesClips ?? (kIsWeb && !kIsWasm);

/// The render object of a [HyperSurface].
///
/// {@category Surfaces}
class RenderHyperSurface extends RenderProxyBox {
  RenderHyperSurface._(this._piece);

  _Piece _piece;
  final LayerHandle<TransformLayer> _tilt = LayerHandle();
  final LayerHandle<ClipRRectLayer> _round = LayerHandle();
  final LayerHandle<ClipPathLayer> _smooth = LayerHandle();
  final LayerHandle<BackdropFilterLayer> _behind = LayerHandle();
  final LayerHandle<RawBackdropBlurLayer> _shared = LayerHandle();

  // Whether the light was on it in the last frame.
  bool _lit = false;

  ui.FragmentShader? _shader;

  @override
  bool get alwaysNeedsCompositing => _piece.blurs;

  void _set(_Piece piece) {
    final old = _piece;
    _piece = piece;
    if (old.blurs != piece.blurs) markNeedsCompositingBitsUpdate();
    if (attached) {
      if (old.numbers != piece.numbers) {
        old.numbers.removeListener(markNeedsPaint);
        piece.numbers.addListener(markNeedsPaint);
      }
      if (old.opacity != piece.opacity) {
        old.opacity?.removeListener(markNeedsPaint);
        piece.opacity?.addListener(markNeedsPaint);
      }
      if (old.light != piece.light) {
        old.light?.removeListener(_light);
        piece.light?.addListener(_light);
      }
      if (old.bent != piece.bent) {
        old.bent?.changes.removeListener(markNeedsPaint);
        piece.bent?.changes.addListener(markNeedsPaint);
      }
    }
    if (old.overhang != piece.overhang) markNeedsLayout();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _piece.numbers.addListener(markNeedsPaint);
    _piece.opacity?.addListener(markNeedsPaint);
    _piece.light?.addListener(_light);
    _piece.bent?.changes.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _piece.bent?.changes.removeListener(markNeedsPaint);
    _piece.numbers.removeListener(markNeedsPaint);
    _piece.opacity?.removeListener(markNeedsPaint);
    _piece.light?.removeListener(_light);
    super.detach();
  }

  @override
  void dispose() {
    _tilt.layer = null;
    _dropGlass();
    if (_shader case final shader?) rawDisposeShader(shader);
    super.dispose();
  }

  void _dropGlass() {
    _round.layer = null;
    _smooth.layer = null;
    _behind.layer = null;
    _shared.layer = null;
  }

  // The light changed: a piece out of its reach stays as it is.
  void _light() {
    final light = _piece.light!;
    if (_piece.glass == null || !hasSize) return;
    if (light.strength > 0 &&
        _box.inflate(HyperLight.reach).contains(globalToLocal(light.at))) {
      markNeedsPaint();
    } else if (_lit) {
      markNeedsPaint();
    }
  }

  Rect get _box => _piece.overhang.inflateRect(Offset.zero & size);

  @override
  Rect get paintBounds => _box.inflate(
    math.max(_reach(_piece.face.shadows), switch (_piece.face.lift) {
      HyperLift.none || HyperLift.modal => 5,
      HyperLift.low => 60,
      HyperLift.high => 100,
    }),
  );

  Matrix4? get _transform {
    final n = _piece.numbers;
    if (n.sink.x == 1 && n.rx.x == 0 && n.ry.x == 0) return null;
    final middle = size.center(Offset.zero);
    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / 900))
      ..scaleByDouble(n.sink.x, n.sink.x, 1, 1)
      ..rotateX(n.rx.x)
      ..rotateY(n.ry.x)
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
      _tilt.layer = null;
      _paint(context, offset);
    } else {
      _tilt.layer = context.pushTransform(
        needsCompositing,
        offset,
        transform,
        _paint,
        oldLayer: _tilt.layer,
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
    final shown =
        n.opacity.x.clamp(0.0, 1.0) *
        (_piece.opacity?.value ?? 1).clamp(0.0, 1.0);
    final outline = HyperOutline(
      _box.shift(offset),
      math.max(0, n.radius.x),
      smooth: face.smooth,
      corners: _piece.corners,
    );
    final own = n.color;
    final cover = glass == null ? own.a : math.min(own.a * glass.tint!, 1.0);
    final alpha = cover * shown;
    final color = (glass?.color ?? own).withValues(alpha: alpha);
    final shows = glass == null ? alpha > 0.002 : shown > 0.002;
    if (face.shadows case final own?) {
      if (shown > 0.002) {
        _paintOwn(context.canvas, outline, own, shown, isClear: cover < 0.995);
      }
    } else if (face.lift != HyperLift.none &&
        face.lift != HyperLift.modal &&
        _piece.lift > 0 &&
        shows) {
      _paintShadow(context.canvas, outline, shown);
    }
    var bent = 0.0;
    if (_piece.blurs && shows) {
      _paintBehind(context, outline, color.withValues(alpha: cover), shown);
    } else {
      _dropGlass();
      if (glass != null && shows) {
        bent = _paintBend(context.canvas, outline, shown);
      }
      if (alpha > 0.002) outline.draw(context.canvas, Paint()..color = color);
    }
    final canvas = context.canvas;
    _lit = false;
    // A menu or a dialog nobody sees through is no glass.
    if (glass != null && shows && face.fill.a < 0.995) {
      _paintLight(canvas, outline, glass.light! * shown);
      if (face.edge == null && face.rim == null && glass.rim! > 0) {
        // A bent edge has a rim of the picture's own colours already.
        _paintRim(canvas, outline, glass.rim! * shown * (1 - 0.85 * bent));
      }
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
      outline.draw(
        context.canvas,
        Paint()
          ..color = n.washColor.withValues(
            alpha: n.wash.x.clamp(0.0, 1.0) * shown,
          ),
      );
    }
    if (n.line.x > 0.01) {
      HyperOutline(
            outline.rect,
            math.max(0, n.ring.x),
            smooth: n.ringSmooth,
            corners: n.ringCorners,
          )
          .deflate(-n.ringGap - 1.25)
          .draw(
            context.canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = _piece.ring.withValues(
                alpha: _piece.ring.a * n.line.x.clamp(0.0, 1.0),
              ),
          );
    }
  }

  // Its edge, 7.5 wide, shows the picture from up to 45 further inside, and
  // that much narrower. Drawn before the tint, which then covers all of the
  // piece alike. How much of it was: it comes and goes with the ground.
  double _paintBend(Canvas canvas, HyperOutline outline, double shown) {
    final bent = _piece.bent;
    final image = bent?.picture.image;
    final scene = bent?.scene();
    if (image == null || scene == null || !scene.attached) return 0;
    final shader = _shader ??= HyperBend.shader();
    final strength = bent!.picture.strength;
    if (shader == null || strength <= 0) return 0;
    final before = bent.picture.before ?? const Color(0x00000000);
    final glass = _piece.glass!;
    final box = outline.rect;
    final radius = math.min(outline.radius, box.shortestSide / 2);
    final deep = math.min(7.5 * glass.bendDepth!, math.max(radius, 1.0));
    final ground =
        box.topLeft -
        _box.topLeft -
        MatrixUtils.transformPoint(getTransformTo(scene), Offset.zero);
    shader
      ..setFloat(0, box.left)
      ..setFloat(1, box.top)
      ..setFloat(2, box.width)
      ..setFloat(3, box.height)
      ..setFloat(4, ground.dx)
      ..setFloat(5, ground.dy)
      ..setFloat(6, scene.size.width)
      ..setFloat(7, scene.size.height)
      ..setFloat(8, radius)
      ..setFloat(9, deep)
      ..setFloat(10, 45 * glass.bend!)
      ..setFloat(11, 0.55 * glass.rim!)
      ..setFloat(12, shown)
      ..setFloat(13, strength)
      ..setFloat(14, before.r * before.a)
      ..setFloat(15, before.g * before.a)
      ..setFloat(16, before.b * before.a)
      ..setFloat(17, before.a)
      ..setImageSampler(0, image, filterQuality: FilterQuality.low);
    outline.draw(canvas, Paint()..shader = shader);
    return strength;
  }

  // How far the shadows a style gives reach.
  static double _reach(List<BoxShadow>? shadows) => [
    for (final shadow in shadows ?? const <BoxShadow>[])
      shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
  ].fold(0, math.max);

  // The shadows a style gives. Round a piece that lets its ground through they
  // show round it alone.
  static void _paintOwn(
    Canvas canvas,
    HyperOutline outline,
    List<BoxShadow> shadows,
    double shown, {
    required bool isClear,
  }) {
    if (isClear) {
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(outline.rect.inflate(_reach(shadows) + 1))
            ..addPath(outline.toPath(), Offset.zero),
        );
    }
    for (final shadow in shadows) {
      hyperPaintOwnShadow(canvas, outline, shadow, shown);
    }
    if (isClear) canvas.restore();
  }

  // What lies behind, blurred and a little more vivid, under the tint.
  void _paintBehind(
    PaintingContext context,
    HyperOutline outline,
    Color tint,
    double shown,
  ) {
    // The blur is whole from the start and fades in with the rest: one that
    // grows costs the graphics card a new program at every few steps.
    final lift = _piece.face.lift;
    final sigma =
        switch (lift) {
          HyperLift.modal => 24.0,
          HyperLift.high => 20.0,
          _ => 16.0,
        } *
        _piece.glass!.blur!;
    final box = outline.rect;
    // A dark piece takes more from the middle tones than from the light ones,
    // and only then comes the tint.
    final deepens = _piece.isDark && !_piece.isScene;
    // Pieces of one group have their blur together in a browser where it has the
    // same colours: each is tinted by itself then.
    final tintsAfter =
        deepens || RawBackdropScope.shares && _piece.group != null;
    final colors = _under(
      tintsAfter ? const Color(0x00000000) : tint,
      _piece.glass!.vividness! *
          (deepens
              ? switch (lift) {
                  HyperLift.modal => 2.05,
                  HyperLift.high => 1.7,
                  _ => 1.9,
                }
              : _piece.isScene
              ? 1.3
              : 1.15),
      deepens ? (0.34, 0.66, 0) : (0.2126, 0.7152, 0.0722),
    );
    void deepen(Canvas canvas) {
      final all = box.inflate(1);
      if (deepens) {
        canvas.drawRect(
          all,
          Paint()
            ..blendMode = BlendMode.softLight
            ..color = const Color(0xFF474747),
        );
      }
      if (tintsAfter) canvas.drawRect(all, Paint()..color = tint);
    }

    if (RawBackdropScope.shares) {
      _round.layer = null;
      _smooth.layer = null;
      _behind.layer = null;
      final layer = _shared.layer ??= RawBackdropBlurLayer();
      layer
        ..outline = outline.smooth < 0.01 ? outline.toRRect() : outline.toPath()
        ..sigma = sigma
        ..colors = colors
        ..grouped = _piece.group != null
        ..opacity = shown;
      context.pushLayer(
        layer,
        (context, _) => deepen(context.canvas),
        Offset.zero,
      );
      return;
    }
    _shared.layer = null;
    void behind(PaintingContext context, Offset _) {
      final layer = _behind.layer ??= BackdropFilterLayer();
      layer
        ..filter = ui.ImageFilter.compose(
          outer: ColorFilter.matrix(colors),
          inner: ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.mirror,
          ),
        )
        ..backdropKey = _piece.group;
      context.pushLayer(layer, (context, _) {
        deepen(context.canvas);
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
        outline.toRRect(),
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

  // Colours [by] times as far from their [grey], with [tint] over them. Both in
  // one step: a strong colour is not cut off before the tint calms it.
  static List<double> _under(
    Color tint,
    double by,
    (double, double, double) grey,
  ) {
    final through = 1 - tint.a;
    final r = grey.$1 * (1 - by) * through;
    final g = grey.$2 * (1 - by) * through;
    final b = grey.$3 * (1 - by) * through;
    final own = by * through;
    final over = tint.a * 255;
    return [
      r + own, g, b, 0, tint.r * over, //
      r, g + own, b, 0, tint.g * over, //
      r, g, b + own, 0, tint.b * over, //
      0, 0, 0, 1, 0, //
    ];
  }

  // The light under a finger near it.
  void _paintLight(Canvas canvas, HyperOutline outline, double strength) {
    final light = _piece.light;
    if (light == null || light.strength <= 0 || strength <= 0) return;
    final at = globalToLocal(light.at) + (outline.rect.topLeft - _box.topLeft);
    if (!outline.rect.inflate(HyperLight.reach).contains(at)) return;
    _lit = true;
    final most =
        (_piece.isScene
            ? 0.34
            : _piece.isDark
            ? 0.2
            : 0.5) *
        math.min(strength, 2) *
        light.strength;
    // One gradient however it moves and however strong it is: a browser keeps each.
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..drawPath(
        outline.toPath().shift(-at),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, math.min(most, 1))
          ..shader = RawGradient.radial(
            Offset.zero,
            HyperLight.reach,
            const [
              Color(0xFFFFFFFF),
              Color(0x6BFFFFFF),
              Color(0x1AFFFFFF),
              Color(0x00FFFFFF),
            ],
            const [0, 0.3, 0.65, 1],
          ),
      )
      ..restore();
  }

  // A thin line of light just inside the edge. On a page with a look of its
  // own it is strong at the corner the light comes from and at the one across
  // from it, and weak at the other two. Everywhere else it is as much brighter
  // than the glass all the way round.
  void _paintRim(Canvas canvas, HyperOutline outline, double strength) {
    if (!_piece.isScene) {
      outline
          .deflate(0.4)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8
              ..blendMode = BlendMode.plus
              ..color = Color.fromRGBO(
                255,
                255,
                255,
                math.min(strength / 10, 1),
              ),
          );
      return;
    }
    final isCard = _piece.face.material == HyperMaterial.card;
    final (strong, weak) = isCard ? (0.34, 0.07) : (0.62, 0.14);
    Color white(double share) => Color.fromRGBO(
      255,
      255,
      255,
      math.min((weak + (strong - weak) * share) * strength, 1),
    );
    final box = outline.rect;
    final middle = box.center;
    // The same gradient wherever the page has scrolled to.
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..drawPath(
        outline.deflate(0.5).toPath().shift(-middle),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = RawGradient.sweep(
            Offset.zero,
            [
              white(0.05),
              white(0.8),
              white(0.4),
              white(0),
              white(0.3),
              white(1),
              white(0.75),
              white(0.1),
              white(0.05),
            ],
            const [0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1],
            TileMode.clamp,
            0,
            2 * math.pi,
            // Laid over the box, so that its corners stay where they are on a
            // long bar too.
            Float64List.fromList([
              box.width / 2 * (_piece.mirrors ? -1 : 1), 0, 0, 0, //
              0, box.height / 2, 0, 0, //
              0, 0, 1, 0, //
              0, 0, 0, 1, //
            ]),
          ),
      )
      ..restore();
  }

  void _paintShadow(Canvas canvas, HyperOutline outline, double shown) {
    final dark = _piece.isDark;
    final high = _piece.face.lift == HyperLift.high;
    final glow = _piece.face.glow;
    final strength = shown * _piece.lift;
    final under = glow ?? const Color(0xFF000000);
    final box = outline.rect;
    // A bar's is wide and soft. What is no higher than a line of the bar at
    // the top has a smaller one.
    final (a, down, soft) = glow != null
        ? (0.28, 4.0, 8.0)
        : high
        ? (0.1, 4.0, 11.0)
        : box.shortestSide < 50
        ? (0.08, 1.5, 8.0)
        : (0.09, 4.0, 17.0);
    // Of quarter circles, whatever the piece's corners are.
    final round = HyperOutline(
      box,
      outline.radius,
      corners: outline.corners,
    ).toRRect();
    // Only round the piece: some of them let the page through. Where its corners
    // are such circles the shadow is drawn round it; other ones are cut out of it.
    // A web build without WebAssembly makes a picture of such a clip for every
    // frame, so there the shadow is drawn whole and the piece taken out of it.
    final fits = outline.smooth < 0.01;
    final takesOut = !fits && _picturesClips;
    if (fits) {
      canvas.save();
    } else if (takesOut) {
      canvas.saveLayer(box.inflate(soft * 3 + down + 1), Paint());
    } else {
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(box.inflate(120))
            ..addPath(outline.toPath(), Offset.zero),
        );
    }
    paintSoftShadow(
      canvas,
      round,
      color: under.withValues(alpha: math.min(a * strength, 1)),
      sigma: soft,
      offset: Offset(0, down),
      outside: fits,
    );
    // Glass has its rim; a solid piece gets a hair of shadow, or of light.
    final solid = _piece.glass == null || _piece.glass!.rim == 0;
    if (glow == null && !dark && solid) {
      paintSoftShadow(
        canvas,
        round,
        color: Color.fromRGBO(
          0,
          0,
          0,
          math.min((high ? 0.10 : 0.08) * strength, 1),
        ),
        sigma: 0.51,
        outside: fits,
      );
    }
    if (takesOut) outline.draw(canvas, Paint()..blendMode = BlendMode.dstOut);
    canvas.restore();
    if (glow == null && dark && solid) {
      outline
          .deflate(0.25)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.5
              ..color = Color.fromRGBO(
                255,
                255,
                255,
                math.min((high ? 0.10 : 0.08) * strength, 1),
              ),
          );
    }
  }
}
