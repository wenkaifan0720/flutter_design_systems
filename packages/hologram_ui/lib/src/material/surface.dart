import 'dart:math' as math;
// The render object's fields sit behind public setters that repaint, so its
// constructor assigns them rather than taking initializing formals.
// ignore_for_file: prefer_initializing_formals

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'light.dart';
import 'program.dart';

/// The band at the bottom edge of a surface of [size] that lights up with the
/// keyboard focus. It goes along the straight part between corners of [radius],
/// and at least half the width.
Rect hologramEmitter(Size size, double radius) {
  final r = math.min(radius, size.shortestSide / 2);
  final half = math.max(size.width / 2 - r, size.width / 4);
  return Rect.fromLTRB(
    size.width / 2 - half,
    size.height - hologramEmitterDepth,
    size.width / 2 + half,
    size.height,
  );
}

/// The height of the band for the keyboard focus, in logical pixels.
const double hologramEmitterDepth = 2.5;

/// How far a bracket goes from a corner along each side when the border is
/// drawn as brackets ([HologramEffects.outline]): round the corner of [radius]
/// and a little further, more on a large surface, and never past the middle.
double hologramBracket(Size size, double radius) {
  final short = size.shortestSide;
  final round = math.min(radius, short / 2);
  return math.min(short / 2, math.max(round + 4, (short * .28).clamp(6, 16)));
}

/// A surface of light behind [child], as all components of Hologram use it.
///
/// It has the light of its [kind] and moves to a new one when its [states]
/// change. A press sends one band of light up through it, an error shakes it
/// once, and the keyboard focus lights a bar at its bottom edge. With [build]
/// it appears from the bottom up, and shows [child] at the end.
///
/// [child] is drawn over the light, always clear.
///
/// ```dart
/// HologramSurface(
///   kind: HologramSurfaceKind.plane,
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Today')),
/// )
/// ```
///
/// {@category Material}
class HologramSurface extends StatefulWidget {
  /// A surface of [kind] in these [states].
  const HologramSurface({
    super.key,
    this.kind = HologramSurfaceKind.plane,
    this.states = const <WidgetState>{},
    this.tone,
    this.color,
    this.effects,
    this.radius,
    this.light,
    this.build,
    this.buildDown = false,
    this.raised = false,
    this.child,
  });

  /// The kind of surface.
  final HologramSurfaceKind kind;

  /// Its states: hovered, focused, pressed, selected, disabled and error.
  final Set<WidgetState> states;

  /// The status whose colour it takes.
  final HologramTone? tone;

  /// Its colour, instead of the theme's or that of [tone]. With an error it is
  /// still the danger colour.
  final Color? color;

  /// Its effects, instead of the theme's.
  final HologramEffects? effects;

  /// The corner radius; null uses that of [light], or of [kind].
  final double? radius;

  /// The light itself, instead of the one for [kind] and [states], for a
  /// component of your own.
  final HologramLight? light;

  /// How much of it has appeared, 0 to 1; null shows all of it.
  final Animation<double>? build;

  /// Whether it appears from the top down, as a menu below its button, instead
  /// of from the bottom up.
  final bool buildDown;

  /// Whether it lies over other things, as a floating button or a badge on an
  /// icon, and covers what is behind it. Menus, dialogs and sheets always do.
  final bool raised;

  /// What is on the surface.
  final Widget? child;

  @override
  State<HologramSurface> createState() => _HologramSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<HologramSurfaceKind>('kind', kind))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(EnumProperty<HologramTone>('tone', tone, defaultValue: null))
      ..add(FlagProperty('raised', value: raised, ifTrue: 'raised'));
  }
}

class _HologramSurfaceState extends State<HologramSurface>
    with TickerProviderStateMixin {
  late final AnimationController _move = AnimationController(vsync: this)
    ..value = 1;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );
  late final AnimationController _jitter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 170),
  );
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 130),
  );
  HologramLight? _from;
  HologramLight? _to;
  double _seed = 0;
  double _dropRow = -9999;
  final math.Random _random = math.Random();

  HologramLight get _now {
    final to = _to!;
    final from = _from;
    if (from == null) return to;
    return HologramLight.lerp(
      from,
      to,
      Curves.easeOutCubic.transform(_move.value),
    );
  }

  HologramLight _target(HologramThemeData theme) {
    final light = _light(theme);
    return widget.raised ? light.copyWith(blank: 1) : light;
  }

  HologramLight _light(HologramThemeData theme) {
    final own = widget.light;
    if (own != null) return own.copyWith(radius: widget.radius);
    final light = HologramLight.of(
      widget.kind,
      widget.states,
      colors: theme.colors,
      effects: widget.effects ?? theme.effects,
      tone: widget.tone,
      radius: widget.radius,
    );
    final color = widget.color;
    if (color == null || widget.states.contains(WidgetState.error)) {
      return light;
    }
    return light.copyWith(light: color);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _retarget(null);
  }

  @override
  void didUpdateWidget(HologramSurface old) {
    super.didUpdateWidget(old);
    _retarget(old);
  }

  void _retarget(HologramSurface? old) {
    final theme = HologramTheme.of(context);
    final next = _target(theme);
    if (_to == null) {
      _to = next;
      return;
    }
    if (next == _to) return;
    final mode = RawMotionScope.of(context);
    final reduced = mode != RawMotionMode.full;
    final was = old?.states ?? const <WidgetState>{};
    final now = widget.states;
    bool added(WidgetState s) => now.contains(s) && !was.contains(s);
    bool removed(WidgetState s) => !now.contains(s) && was.contains(s);
    var ms = 150;
    if (added(WidgetState.pressed)) {
      ms = 90;
    } else if (removed(WidgetState.pressed)) {
      ms = 160;
    } else if (added(WidgetState.hovered)) {
      ms = 140;
    } else if (removed(WidgetState.hovered)) {
      ms = 220;
    }
    if (reduced) ms = math.min(ms, 120);
    _from = _now;
    _to = next;
    if (mode == RawMotionMode.off) {
      _move.value = 1;
    } else {
      _move
        ..duration = Duration(milliseconds: ms)
        ..forward(from: 0);
    }
    if (reduced) return;
    final effects = widget.effects ?? theme.effects;
    if (added(WidgetState.pressed)) {
      _pulse.forward(from: 0);
      if (effects.dropsOnPress) {
        _dropRow = (_random.nextInt(6) + 3).toDouble();
        _drop.forward(from: 0);
      }
    }
    if (added(WidgetState.error) && effects.instability > 0) {
      _jitter.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _pulse.dispose();
    _jitter.dispose();
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final build = widget.build;
    final listenable = Listenable.merge([
      _move,
      _pulse,
      _jitter,
      _drop,
      ?build,
    ]);
    return AnimatedBuilder(
      animation: listenable,
      child: widget.child,
      builder: (context, child) {
        final b = build == null ? 1.0 : build.value.clamp(0.0, 1.0);
        final pulse = _pulse.isAnimating ? _pulse.value * 1.06 : -1.0;
        var jitter = 0.0;
        if (_jitter.isAnimating) {
          final step = (_jitter.value * 4).floor();
          _seed = step + 1.0;
          jitter =
              1.6 *
              math.min(2.0, (widget.effects ?? theme.effects).instability) *
              (1 - _jitter.value);
        }
        return _SurfacePaint(
          light: _now,
          pulse: pulse,
          build: b,
          buildDown: widget.buildDown,
          jitter: jitter,
          seed: _seed,
          // A dimmer row, not a dark tear.
          drop: _drop.isAnimating ? 0.3 : 0,
          dropRow: _dropRow,
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          // A surface that builds keeps its clip once built (clipping
          // nothing), so its content is never rebuilt when the build ends.
          // The words are projected once the plane is all but whole (the
          // last ~65 ms of the build), so its edge never cuts through them.
          // A clip, not a fade: a fading layer would need a program of its
          // own on the first open.
          child: build == null || child == null
              ? child
              : hologramOnceBuilt(b, child),
        );
      },
    );
  }
}

/// Shows [child] once the surface that it is on is there as far as [built], 0
/// to 1, says: all but whole. Not exported.
Widget hologramOnceBuilt(double built, Widget child) => ClipRect(
  clipper: built >= 0.97 ? null : const _Unbuilt(),
  clipBehavior: built >= 0.97 ? Clip.none : Clip.hardEdge,
  child: child,
);

class _Unbuilt extends CustomClipper<Rect> {
  const _Unbuilt();

  @override
  Rect getClip(Size size) => Rect.zero;

  @override
  bool shouldReclip(_Unbuilt old) => false;
}

class _SurfacePaint extends SingleChildRenderObjectWidget {
  const _SurfacePaint({
    required this.light,
    required this.pulse,
    required this.build,
    required this.buildDown,
    required this.jitter,
    required this.seed,
    required this.drop,
    required this.dropRow,
    required this.textDirection,
    super.child,
  });

  final HologramLight light;
  final double pulse;
  final double build;
  final bool buildDown;
  final double jitter;
  final double seed;
  final double drop;
  final double dropRow;
  final TextDirection textDirection;

  @override
  RenderHologramSurface createRenderObject(BuildContext context) =>
      RenderHologramSurface(
          light: light,
          devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        )
        ..moment = _moment
        ..textDirection = textDirection;

  HologramMoment get _moment => (
    pulse: pulse,
    build: build,
    buildDown: buildDown,
    jitter: jitter,
    seed: seed,
    drop: drop,
    dropRow: dropRow,
    opacity: 1,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderHologramSurface renderObject,
  ) {
    renderObject
      ..light = light
      ..moment = _moment
      ..textDirection = textDirection
      ..devicePixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  }
}

/// What plays over a surface's [HologramLight] for a moment. Not exported.
typedef HologramMoment = ({
  double pulse,
  double build,
  bool buildDown,
  double jitter,
  double seed,
  double drop,
  double dropRow,
  double opacity,
});

const HologramMoment _still = (
  pulse: -1,
  build: 1,
  buildDown: false,
  jitter: 0,
  seed: 0,
  drop: 0,
  dropRow: -9999,
  opacity: 1,
);

/// Paints a [HologramLight] behind its child with Hologram's shader.
///
/// {@category Material}
class RenderHologramSurface extends RenderProxyBox {
  /// Paints [light].
  RenderHologramSurface({
    required HologramLight light,
    double devicePixelRatio = 1,
    RenderBox? child,
  }) : _light = light,
       _devicePixelRatio = devicePixelRatio,
       super(child);

  /// The light.
  HologramLight get light => _light;
  HologramLight _light;
  set light(HologramLight value) {
    if (value == _light) return;
    _light = value;
    markNeedsPaint();
  }

  /// What plays over it at the moment. Not exported.
  HologramMoment get moment => _moment;
  HologramMoment _moment = _still;
  set moment(HologramMoment value) {
    if (value == _moment) return;
    _moment = value;
    markNeedsPaint();
  }

  /// The text direction: from right to left, the line of a rail is on the other
  /// side.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection = TextDirection.ltr;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// Device pixels per logical pixel, as the scan lines are whole device pixels
  /// apart.
  double get devicePixelRatio => _devicePixelRatio;
  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  ui.FragmentShader? _shader;
  final Float32List _u = Float32List(HologramProgram.floats);
  bool _asked = false;

  @override
  void dispose() {
    if (_shader case final shader?) rawDisposeShader(shader);
    _shader = null;
    super.dispose();
  }

  @override
  Rect get paintBounds => (Offset.zero & size).inflate(_light.margin);

  @override
  bool get alwaysNeedsCompositing => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) {
      super.paint(context, offset);
      return;
    }
    final program = HologramProgram.programOrNull;
    if (program == null) {
      _paintStandIn(context.canvas, offset);
      if (!_asked) {
        _asked = true;
        HologramProgram.load().then((p) {
          if (p != null && attached) markNeedsPaint();
        });
      }
    } else {
      _paintLight(context.canvas, offset, program);
    }
    super.paint(context, offset);
  }

  void _paintLight(Canvas canvas, Offset offset, ui.FragmentProgram program) {
    final shader = _shader ??= program.fragmentShader();
    final l = _light;
    final m = _moment;
    final rect = offset & size;
    final margin = l.margin;
    final rtl = _textDirection == TextDirection.rtl;
    // The raster's pitch in whole device pixels, so every line is as thick.
    final pitchPx = math.max(
      2.0,
      (l.pitch * _devicePixelRatio).roundToDouble(),
    );
    final pitch = pitchPx / _devicePixelRatio;
    final u = _u;
    u[0] = rect.left;
    u[1] = rect.top;
    u[2] = rect.width;
    u[3] = rect.height;
    u[4] = l.radius;
    u[5] = margin;
    u[6] = _devicePixelRatio;
    u[7] = m.seed;
    u[8] = l.sides.top;
    u[9] = rtl ? l.sides.left : l.sides.right;
    u[10] = l.sides.bottom;
    u[11] = rtl ? l.sides.right : l.sides.left;
    u[12] = l.light.r;
    u[13] = l.light.g;
    u[14] = l.light.b;
    u[15] = l.night ? 0 : 1;
    u[16] = l.core.r;
    u[17] = l.core.g;
    u[18] = l.core.b;
    u[19] = m.opacity;
    u[20] = l.fill;
    u[21] = l.ink;
    u[22] = l.edge;
    u[23] = l.bloom;
    u[24] = l.bloomRadius;
    u[25] = l.raster;
    u[26] = pitch;
    u[27] = l.banding;
    u[28] = l.bandPeriod;
    u[29] = l.rise;
    u[30] = l.base;
    u[31] = l.beam;
    u[32] = m.pulse;
    u[33] = m.build;
    u[34] = m.buildDown ? -1 : 1;
    u[35] = m.jitter;
    u[36] = l.cone;
    u[37] = l.fringe;
    u[38] = 0; // the raster's phase: the layer's own grid, shared by its parts
    u[39] = 0;
    u[40] = m.drop;
    u[41] = m.dropRow + (rect.top / pitch).floorToDouble();
    u[42] = l.inkInLightMode && !l.night ? 1 : 0;
    u[43] = hologramEmitter(size, l.radius).width / 2;
    u[44] = l.panel.r;
    u[45] = l.panel.g;
    u[46] = l.panel.b;
    u[47] = l.blank;
    u[48] = l.outline;
    u[49] = hologramBracket(size, l.radius);
    for (var i = 0; i < HologramProgram.floats; i++) {
      shader.setFloat(i, u[i]);
    }
    canvas.drawRect(
      rect.inflate(margin),
      Paint()
        ..shader = shader
        ..isAntiAlias = false,
    );
  }

  // Before the program has loaded (and in a widget test, which cannot load
  // a package's shaders): the shape's fill and edge in plain paint.
  void _paintStandIn(Canvas canvas, Offset offset) {
    final l = _light;
    final rect = offset & size;
    final r = math.min(l.radius, size.shortestSide / 2);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(r));
    if (l.blank > 0) {
      canvas.drawRRect(rr, Paint()..color = l.panel.withValues(alpha: l.blank));
    }
    final fill = l.night ? l.fill : math.max(l.ink, 0.0);
    if (fill > 0) {
      canvas.drawRRect(
        rr,
        Paint()..color = l.light.withValues(alpha: fill.clamp(0.0, 1.0)),
      );
    }
    if (l.edge > 0) {
      void line(double share) => canvas.drawRRect(
        rr.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = l.light.withValues(
            alpha: (l.edge * 0.8).clamp(0.0, 1.0) * share,
          ),
      );
      if (l.outline >= 1) {
        line(1);
      } else {
        // Whole in the square at each corner, the rest between them.
        final arm = Size.square(hologramBracket(size, l.radius));
        final corners = Path();
        for (final corner in [
          rect.topLeft,
          rect.topRight - Offset(arm.width, 0),
          rect.bottomLeft - Offset(0, arm.height),
          rect.bottomRight - Offset(arm.width, arm.height),
        ]) {
          corners.addRect(corner & arm);
        }
        canvas
          ..save()
          ..clipPath(corners);
        line(1);
        canvas.restore();
        if (l.outline > 0) {
          canvas
            ..save()
            ..clipPath(
              Path()
                ..fillType = PathFillType.evenOdd
                ..addRect(rect)
                ..addPath(corners, Offset.zero),
            );
          line(l.outline);
          canvas.restore();
        }
      }
    }
    // The emitter, the bottom edge: burnt into a bar by focus, a little
    // brighter at rest under a base.
    final emitter = hologramEmitter(size, l.radius).shift(offset);
    final burn = math.max(l.beam, l.base * 0.6 * l.outline);
    if (burn > 0) {
      canvas.drawRect(
        l.beam > 0
            ? emitter
            : Rect.fromLTRB(
                emitter.left,
                emitter.bottom - 1.5,
                emitter.right,
                emitter.bottom,
              ),
        Paint()..color = l.light.withValues(alpha: burn.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HologramLight>('light', light));
  }
}
