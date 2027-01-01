import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'drift.dart';
import 'face.dart';
import 'lights.dart';
import 'motion.dart';
import 'patches.dart';
import 'program.dart';
import 'sight.dart';
import 'touch.dart';

/// A rounded box whose edge can be lit: what all components are drawn on, for
/// one of your own.
///
/// It is lit under the mouse, where it is pressed, around its edge while
/// [busy], and at one edge if its [face] has a flare.
///
/// ```dart
/// AuroraSurface(
///   face: AuroraFace(fill: AuroraTheme.of(context).colors.panel),
///   child: const Padding(padding: EdgeInsets.all(20), child: Text('Today')),
/// )
/// ```
///
/// {@category Light}
class AuroraSurface extends StatefulWidget {
  /// A surface that looks like [face].
  const AuroraSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.effects,
    this.busy = false,
    this.running = false,
    this.caret,
    this.seed,
    this.opacity,
    this.overhang = EdgeInsets.zero,
    this.child,
  });

  /// How it looks.
  final AuroraFace face;

  /// Its states: hovered and pressed light its edge, and focused shows the line
  /// of the keyboard focus.
  final Set<WidgetState> states;

  /// The settings of the light; null takes the theme's.
  final AuroraEffects? effects;

  /// Whether it is working: light then runs around its edge.
  final bool busy;

  /// Whether it stands for something that is running, such as a timer: its
  /// colours then move slowly.
  final bool running;

  /// Where a text caret is, from an [AuroraCaret]: the light is then below it.
  final ValueListenable<Offset?>? caret;

  /// A number that decides where the colours are along the edge; null takes it
  /// from the place on the page.
  final double? seed;

  /// The opacity of the box and its light, but not of [child].
  final Animation<double>? opacity;

  /// How far the box is drawn beyond [child], such as past the edge of the
  /// screen.
  final EdgeInsets overhang;

  /// What is on it.
  final Widget? child;

  @override
  State<AuroraSurface> createState() => _AuroraSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('running', value: running, ifTrue: 'running'));
  }
}

class _AuroraSurfaceState extends State<AuroraSurface>
    with SingleTickerProviderStateMixin {
  AuroraMotion? _motion;
  late final Ticker _ticker = createTicker(_tick);
  // When it moved last; null once it stands still in sight.
  Duration? _last;
  AuroraPointer? _pointer;
  bool _moves = false;
  bool _instant = false;
  AuroraColors? _colors;

  RenderAuroraSurface? get _render =>
      context.findRenderObject() as RenderAuroraSurface?;

  @override
  void initState() {
    super.initState();
    widget.caret?.addListener(_caretMoved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pointer = AuroraTouch.maybeOf(context);
    if (pointer != _pointer) {
      _pointer?.removeListener(_pointerMoved);
      _pointer = pointer?..addListener(_pointerMoved);
    }
    _aim();
  }

  @override
  void didUpdateWidget(AuroraSurface old) {
    super.didUpdateWidget(old);
    if (old.caret != widget.caret) {
      old.caret?.removeListener(_caretMoved);
      widget.caret?.addListener(_caretMoved);
    }
    _aim();
  }

  @override
  void dispose() {
    widget.caret?.removeListener(_caretMoved);
    _pointer?.removeListener(_pointerMoved);
    AuroraDrift.remove(_drift);
    _ticker.dispose();
    super.dispose();
  }

  void _aim() {
    final mode = RawMotionScope.of(context);
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final goal = AuroraGoal(
      face: !off && states.contains(WidgetState.focused)
          ? widget.face.copyWith(line: 1)
          : widget.face,
      effects: auroraEffectsOf(context, own: widget.effects),
      hovered: !off && states.contains(WidgetState.hovered),
      pressed: !off && states.contains(WidgetState.pressed),
      busy: widget.busy,
      running: widget.running,
      still: rawReduceMotionOf(context),
    );
    _instant = mode == RawMotionMode.off;
    final motion = _motion;
    if (motion == null) {
      _motion = AuroraMotion(goal);
    } else {
      final before = motion.goal;
      if (before != goal) {
        motion.goal = goal;
        // A press that ended on the piece goes out along its edge; one a
        // scroll or a drag took away does not.
        if (before.pressed && !goal.pressed && !off) {
          if (!(_pointer?.isDown ?? false)) motion.spread(_place());
        }
        _wake();
      }
    }
    final colors = AuroraTheme.of(context).colors;
    if (colors != _colors) {
      if (_colors != null) {
        _motion!.recolor();
        _render?.markNeedsPaint();
      }
      _colors = colors;
    }
    final drifts =
        goal.running && goal.effects.light! > 0 && goal.effects.drift! > 0;
    // Nothing moves by itself on a page that is covered.
    final moves =
        (drifts || goal.busy) &&
        !goal.still &&
        TickerMode.valuesOf(context).enabled &&
        AuroraSight.of(context);
    if (moves != _moves) {
      _moves = moves;
      if (moves) {
        AuroraDrift.add(_drift);
      } else {
        AuroraDrift.remove(_drift);
      }
    }
  }

  // The pointer from the piece's own top left.
  Offset? _place() {
    final at = _pointer?.position;
    final box = _render;
    if (at == null || box == null || !box.attached || !box.hasSize) return null;
    return box.globalToLocal(at);
  }

  void _pointerMoved() {
    final motion = _motion!;
    motion.pointer = _place();
    if (widget.states.contains(WidgetState.hovered) ||
        widget.states.contains(WidgetState.pressed) ||
        motion.touch > 0) {
      _wake();
    }
  }

  void _caretMoved() {
    final at = widget.caret?.value;
    final box = _render;
    final motion = _motion;
    if (box == null || motion == null || !box.attached || !box.hasSize) return;
    motion.caret = at == null ? null : box.globalToLocal(at).dx;
    _wake();
  }

  void _wake() {
    if (_instant) {
      _motion!.land();
      _render?.lightMoved();
      return;
    }
    if (_ticker.isActive) return;
    _ticker.start();
    // Started in a frame it moves from that one.
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      _last ??= binding.currentFrameTimeStamp;
    }
  }

  void _tick(Duration elapsed) {
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    final ms = (now - (_last ?? now)).inMicroseconds / 1000;
    _last = now;
    final motion = _motion!;
    final box = _render;
    final live = motion.step(ms);
    box?.lightMoved();
    if (live || elapsed == Duration.zero) return;
    final goesOn = motion.runs && _moves;
    if (goesOn && (box?.isInView ?? false)) return;
    _ticker.stop();
    // Back in sight, it is where it would be.
    if (!goesOn) _last = null;
  }

  void _drift(double ms) {
    if (_ticker.isActive) return;
    final box = _render;
    if (box == null || !box.isInView) return;
    final motion = _motion!;
    if (motion.goal.busy) {
      _wake();
      return;
    }
    motion.drift(ms);
    box.lightMoved();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    return _Piece(
      motion: _motion!,
      lights: widget.face.lights ?? theme.lights,
      isLight: !theme.colors.isDark,
      radius: widget.face.radius,
      lift: widget.face.lift,
      rim: widget.face.rim,
      shadows: widget.face.shadows,
      seed: widget.seed,
      opacity: widget.opacity,
      overhang: widget.overhang,
      devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
      highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: widget.child,
    );
  }
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.motion,
    required this.lights,
    required this.isLight,
    required this.radius,
    required this.lift,
    required this.rim,
    required this.shadows,
    required this.seed,
    required this.opacity,
    required this.overhang,
    required this.devicePixelRatio,
    required this.highContrast,
    required this.textDirection,
    super.child,
  });

  final AuroraMotion motion;
  final AuroraLights lights;
  final bool isLight;
  final double radius;
  final double lift;
  final BorderSide? rim;
  final List<BoxShadow>? shadows;
  final double? seed;
  final Animation<double>? opacity;
  final EdgeInsets overhang;
  final double devicePixelRatio;
  final bool highContrast;
  final TextDirection textDirection;

  @override
  RenderAuroraSurface createRenderObject(BuildContext context) =>
      RenderAuroraSurface._(motion).._set(this);

  @override
  void updateRenderObject(BuildContext context, RenderAuroraSurface box) =>
      box._set(this);
}

/// The render object of an [AuroraSurface].
///
/// {@category Light}
class RenderAuroraSurface extends RenderProxyBox {
  RenderAuroraSurface._(this._motion);

  final AuroraMotion _motion;
  AuroraLights _lights = AuroraLights.boreal;
  bool _isLight = false;
  double _radius = 0;
  double _lift = 0;
  BorderSide? _rim;
  List<BoxShadow>? _shadows;
  double? _seed;
  Animation<double>? _opacity;
  EdgeInsets _overhang = EdgeInsets.zero;
  double _dpr = 1;
  bool _strong = false;
  TextDirection _direction = TextDirection.ltr;

  void _set(_Piece piece) {
    if (piece.opacity != _opacity) {
      if (attached) _opacity?.removeListener(lightMoved);
      _opacity = piece.opacity;
      if (attached) _opacity?.addListener(lightMoved);
      markNeedsPaint();
    }
    if (piece.overhang != _overhang) {
      _overhang = piece.overhang;
      markNeedsLayout();
    }
    if (piece.lights == _lights &&
        piece.isLight == _isLight &&
        piece.radius == _radius &&
        piece.lift == _lift &&
        piece.rim == _rim &&
        listEquals(piece.shadows, _shadows) &&
        piece.seed == _seed &&
        piece.devicePixelRatio == _dpr &&
        piece.highContrast == _strong &&
        piece.textDirection == _direction) {
      return;
    }
    _lights = piece.lights;
    _isLight = piece.isLight;
    _radius = piece.radius;
    _lift = piece.lift;
    _rim = piece.rim;
    _shadows = piece.shadows;
    if (piece.seed != _seed) _own = null;
    _seed = piece.seed;
    _dpr = piece.devicePixelRatio;
    _strong = piece.highContrast;
    _direction = piece.textDirection;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity?.addListener(lightMoved);
  }

  @override
  void detach() {
    _opacity?.removeListener(lightMoved);
    super.detach();
  }

  static final AuroraNumbers _numbers = AuroraNumbers();
  ui.FragmentShader? _shader;
  ui.FragmentShader? _shade;
  // The piece's own picture while it is lit or on its way.
  PictureLayer? _picture;
  Offset _offset = Offset.zero;
  bool _asked = false;
  // Where along the edge its colours stand, set when it is first lit.
  double? _own;

  /// Whether it is on the screen.
  bool get isShown => attached && (_picture?.attached ?? false);

  /// Whether some of it can be seen.
  bool get isInView => isShown && auroraInView(this);

  // It keeps a picture of its own while its light can move.
  bool _apart = false;

  @override
  bool get alwaysNeedsCompositing => _apart;

  bool get _lit => _motion.lit && AuroraProgram.programOrNull != null;

  // What moves by itself has a picture of its own: light, and the line that
  // runs round a busy piece without light.
  bool get _moves => _lit || _motion.busy > 0.003;

  /// Draws only the light again.
  void lightMoved() {
    if (!attached || !hasSize) return;
    final moves = _moves;
    if (moves != _apart) {
      _apart = moves;
      markNeedsCompositingBitsUpdate();
      markNeedsPaint();
      return;
    }
    final picture = _picture;
    if (!moves || picture == null || !picture.attached) {
      markNeedsPaint();
      return;
    }
    picture.picture = _record();
    owner?.requestVisualUpdate();
  }

  @override
  void performLayout() {
    super.performLayout();
    // Not in paint: what is laid out unseen, as an app that waits for its shaders,
    // may be painted only after this one has come.
    if (!_asked && AuroraProgram.programOrNull == null) {
      _asked = true;
      AuroraProgram.load().then((program) {
        if (program != null) lightMoved();
      });
    }
    final first = _motion.size.isEmpty;
    _motion.size = _drawn;
    if (first) _motion.land();
    final moves = _moves;
    if (moves != _apart) {
      _apart = moves;
      markNeedsCompositingBitsUpdate();
    }
  }

  @override
  void dispose() {
    if (_shader case final shader?) rawDisposeShader(shader);
    _shader = null;
    if (_shade case final shader?) rawDisposeShader(shader);
    _shade = null;
    _picture = null;
    super.dispose();
  }

  @override
  Rect get paintBounds => (-_overhang.topLeft & _drawn).inflate(
    math.max(_shadows == null ? _lift * 3 : _shadowReach, _outer),
  );

  // How far the shadows of a style reach.
  double get _shadowReach => [
    for (final shadow in _shadows ?? const <BoxShadow>[])
      shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
  ].fold(0, math.max);

  // The box as it is drawn.
  Size get _drawn => _overhang.inflateSize(size);

  @override
  void paint(PaintingContext context, Offset offset) {
    _offset = offset - _overhang.topLeft;
    if (!size.isEmpty) {
      if (_shadows case final own?) {
        _paintStyleShadows(context.canvas, own);
      } else if (_lift > 0) {
        _paintShadow(context.canvas);
      }
      if (_apart) {
        final layer = _picture = PictureLayer(paintBounds.shift(offset));
        layer.picture = _record();
        context.addLayer(layer);
      } else {
        _picture = null;
        _paintBox(context.canvas);
      }
    }
    super.paint(context, offset);
  }

  // The piece's opacity; the box and its light have the fill's too.
  double get _whole => _motion.opacity * (_opacity?.value ?? 1).clamp(0.0, 1.0);

  double get _alpha => _whole * _motion.alpha;

  // What shows of the line of focus: a piece without a face at rest has it too.
  double get _shown => (_opacity?.value ?? 1).clamp(0.0, 1.0);

  // For Increase Contrast a hairline is a line that shows by itself.
  double get _hairline {
    final own = _motion.hairline;
    return _strong && own > 0.001 ? math.max(own, _isLight ? 0.55 : 0.42) : own;
  }

  double get _corner => math.min(_radius, _drawn.shortestSide / 2);

  void _paintShadow(Canvas canvas) {
    final a = _alpha * (_isLight ? 0.18 : 0.6);
    if (a <= 0) return;
    final sigma = _lift * 1.2;
    final rect = (_offset & _drawn).shift(Offset(0, _lift * 0.4));
    final program = AuroraProgram.programOrNull;
    canvas.save();
    _keepOutside(canvas, sigma * 3 + _lift);
    if (program == null) {
      paintSoftShadow(
        canvas,
        RRect.fromRectAndRadius(rect, Radius.circular(_corner)),
        color: Color.fromRGBO(0, 0, 0, a),
        sigma: sigma,
      );
      return canvas.restore();
    }
    // The one program draws it too: a browser would need seven others for a
    // blur, and build them while the first menu opens.
    final shader = _shade ??= program.fragmentShader();
    _numbers
      ..box(rect.center.dx, rect.center.dy, rect.width / 2, rect.height / 2)
      ..shape(_corner, _dpr, a, light: _isLight)
      ..shadow(sigma)
      ..edges = 0
      ..rays = 0
      ..write(shader);
    canvas
      ..drawRect(
        rect.inflate(sigma * 3),
        Paint()
          ..shader = shader
          ..isAntiAlias = false,
      )
      ..restore();
  }

  // Shadows that reach [reach] fall round the box alone where it lets its ground
  // through.
  void _keepOutside(Canvas canvas, double reach) {
    if (_motion.alpha >= 0.995 && !_motion.goal.face.bare) return;
    final box = _box;
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.outerRect.inflate(reach + 1))
        ..addRRect(box),
    );
  }

  void _paintStyleShadows(Canvas canvas, List<BoxShadow> shadows) {
    final shown = _whole;
    if (shown <= 0.002 || shadows.isEmpty) return;
    final box = _box;
    canvas.save();
    _keepOutside(canvas, _shadowReach);
    for (final shadow in shadows) {
      paintBoxShadow(
        canvas,
        RawCornerBorder.outsetRRect(box, shadow.spreadRadius),
        shadow.copyWith(
          color: shadow.color.withValues(alpha: shadow.color.a * shown),
        ),
      );
    }
    canvas.restore();
  }

  RRect get _box =>
      RRect.fromRectAndRadius(_offset & _drawn, Radius.circular(_corner));

  static void _stroke(
    Canvas canvas,
    RRect edge,
    double width,
    double shade,
    double alpha,
  ) => canvas.drawRRect(
    edge,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = Color.from(
        alpha: alpha.clamp(0.0, 1.0),
        red: shade,
        green: shade,
        blue: shade,
      ),
  );

  // An edge with a colour that says something: what is wrong.
  void _paintEdge(Canvas canvas, RRect box, Color color) => canvas.drawRRect(
    box.deflate(0.5),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = color.withValues(alpha: color.a * _alpha),
  );

  // The line of a style, under the light; what is wrong colours it.
  void _paintRim(Canvas canvas, RRect box, BorderSide rim) {
    final says = _motion.goal.face.edge;
    final none = rim.style == BorderStyle.none;
    if (none && says == null) return;
    final color = says ?? rim.color;
    final width = none ? 1.0 : rim.width;
    canvas.drawRRect(
      box.deflate(width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color.withValues(alpha: color.a * _whole),
    );
  }

  // The piece without light: a rounded box, its hairline and the line of
  // focus.
  void _paintBox(Canvas canvas) {
    final m = _motion;
    final box = _box;
    _paintGround(canvas, box);
    if (m.busy > 0.003) _paintRunner(canvas, box, _whole * m.busy);
    _paintFocus(canvas, box, _shown);
  }

  // The grey of the box and the line on its edge.
  void _paintGround(Canvas canvas, RRect box) {
    final m = _motion;
    final a = _alpha;
    if (a > 0.002) {
      canvas.drawRRect(
        box,
        Paint()
          ..color = Color.from(
            alpha: a,
            red: m.red,
            green: m.green,
            blue: m.blue,
          ),
      );
      if (_rim != null) {
        // Drawn below: a clear box has it too.
      } else if (m.goal.face.edge case final color?) {
        _paintEdge(canvas, box, color);
      } else if (_hairline > 0.001) {
        // White over the grey by just the share that adds the hairline to it.
        final grey = (m.red + m.green + m.blue) / 3;
        final share = _isLight
            ? _hairline
            : math.min(1.0, _hairline / math.max(1 - grey, 0.05));
        _stroke(canvas, box.deflate(0.5), 1, _isLight ? 0.05 : 1, a * share);
      }
    }
    if (_rim case final rim?) _paintRim(canvas, box, rim);
  }

  // The line of focus, in 3 to 1 against a plain edge that it takes the place
  // of; for Increase Contrast as strong as the ink. The shader has it too.
  double get _focusInk =>
      _strong ? (_isLight ? 0.07 : 0.93) : (_isLight ? 0.35 : 0.78);

  // Whether the line of focus stands round the piece and not on its edge: on a
  // face of the line's own shade it would not show, and an edge that is a line
  // itself, with a colour, a style's or a strong hairline, keeps its own. A lit
  // piece as small as a dot is all edge, and would lose its light.
  bool get _focusOutside {
    final m = _motion;
    return _rim != null ||
        _lit && _drawn.shortestSide < 12 ||
        (m.goal.face.edge != null && !_lit) ||
        m.goal.face.hairline >= 0.3 ||
        m.alpha * m.opacity > 0.5 &&
            ((m.red + m.green + m.blue) / 3 - _focusInk).abs() < 0.4;
  }

  void _paintFocus(Canvas canvas, RRect box, double alpha) {
    final m = _motion;
    if (m.line * alpha <= 0.001) return;
    final ink = _focusInk;
    // For Increase Contrast the line is twice as wide.
    final width = _strong ? auroraFocusLine * 2 : auroraFocusLine;
    final edge = _focusOutside
        ? RawCornerBorder.outsetRRect(box, _outer - width / 2)
        : box.deflate(width / 2);
    _stroke(canvas, edge, width, ink, alpha * m.line);
  }

  // Work goes on, without light: a short line runs round the edge. Under
  // Reduce Motion the whole edge is a line.
  void _paintRunner(Canvas canvas, RRect box, double alpha) {
    final dark = (_motion.red + _motion.green + _motion.blue) / 3 < 0.5;
    final shade = dark ? 0.93 : 0.07;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _runnerLine
      ..strokeCap = StrokeCap.round;
    final edge = box.deflate(_runnerLine / 2);
    if (_motion.goal.still) {
      canvas.drawRRect(
        edge,
        paint
          ..color = Color.from(
            alpha: alpha * 0.5,
            red: shade,
            green: shade,
            blue: shade,
          ),
      );
      return;
    }
    final path = (Path()..addRRect(edge)).computeMetrics().single;
    final whole = path.length;
    final from = _motion.head * whole;
    const steps = 6;
    final step = whole * 0.3 / steps;
    for (var i = 0; i < steps; i++) {
      // Faint at its tail, white at its head.
      final start = (from - (i + 1) * step) % whole;
      paint
        ..strokeCap = i == 0 ? StrokeCap.round : StrokeCap.butt
        ..color = Color.from(
          alpha: alpha * (1 - i / steps),
          red: shade,
          green: shade,
          blue: shade,
        );
      canvas.drawPath(path.extractPath(start, start + step), paint);
      if (start + step > whole) {
        canvas.drawPath(path.extractPath(0, start + step - whole), paint);
      }
    }
  }

  ui.Picture _record() {
    final recorder = ui.PictureRecorder();
    final rect = _offset & _drawn;
    final canvas = Canvas(recorder);
    if (_lit && _rim != null) {
      // The program draws the box and its light as one: under a style's line the
      // box is plain paint, and the light lies on both.
      if (_motion.goal.face.bare) {
        _paintRim(canvas, _box, _rim!);
      } else {
        _paintGround(canvas, _box);
      }
      _paintLight(canvas, rect);
      _paintFocus(canvas, _box, _shown);
    } else if (_lit) {
      _paintLight(canvas, rect);
      // The program draws the line of focus on the edge, as strong as the face.
      if (_focusOutside) {
        _paintFocus(canvas, _box, _shown);
      } else if (!_motion.goal.face.bare && _alpha < 0.99 * _shown) {
        _paintFocus(canvas, _box, _shown - _alpha);
      }
      if (_motion.goal.face.edge case final color?) {
        _paintEdge(canvas, _box, color);
      }
    } else {
      _paintBox(canvas);
    }
    return recorder.endRecording();
  }

  void _paintLight(Canvas canvas, Rect rect) {
    final shader = _shader ??= AuroraProgram.programOrNull!.fragmentShader();
    final m = _motion;
    final n = _numbers;
    final Size(width: w, height: h) = _drawn;
    final r = _corner;
    final effects = m.goal.effects;
    final rise = effects.rise!;
    final set = auroraLinear(_lights);
    final seed = _own ??= _seed ?? _placeSeed();
    final ruled = _rim != null;
    final bare = m.goal.face.bare || ruled;
    n
      ..box(rect.center.dx, rect.center.dy, w / 2, h / 2)
      ..shape(r, _dpr, bare ? _whole : _alpha, light: _isLight)
      ..fill(bare ? -1 : m.red, m.green, m.blue, m.light)
      ..edge(
        ruled ? 0 : _hairline,
        _focusOutside ? 0 : m.line,
        auroraFocusLine,
        m.open,
      )
      ..touch(
        m.follow.dx - w / 2,
        m.follow.dy - h / 2,
        m.touch,
        (math.min(w, h) * 1.15).clamp(34.0, 150.0) *
            (1 + 0.35 * ((m.touch - 0.62) / 0.4).clamp(0.0, 1.0)),
      )
      ..ring(m.middle.dx - w / 2, m.middle.dy - h / 2, m.reach, m.ring)
      ..fall(effects.falloff!, rise)
      ..noClip()
      ..edges = 0
      ..rays = 0;
    if (m.open + m.touch + m.ring + m.busy > 0.003) {
      auroraPatches(n, w, h, r, seed, m.phase, effects.reach!, set);
    }
    final shape = m.shape;
    if (shape != null && m.flare > 0.001) {
      if (shape.followsEnd) {
        final reversed = _direction == TextDirection.rtl;
        auroraTail(n, w, m.phase, set, reversed: reversed);
        n
          ..head(m.head, m.busy, m.flare, below: true)
          ..hot((reversed ? -1 : 1) * w / 2, 16, 0, 0)
          ..hang(1, 0);
      } else {
        final share = shape.at.resolve(_direction).x;
        final most = shape.maxWidth;
        var half = w / 2;
        if (most != null) half = math.min(half, most / 2);
        half = math.max(10, half * shape.width);
        // On a low piece the curtain and its colours stay under the words.
        final low = shape.curtain > 0;
        // A narrow panel's folds are closer, so its hem hangs lower.
        final curtain =
            math.min(shape.curtain, h * 0.17) *
            math.pow(math.min(1, half / 522), 0.3) *
            effects.curtain! *
            m.flare;
        final high = shape.height ?? math.min(64, h * 0.62);
        final x =
            share * w / 2 +
            m.at +
            (curtain > 0
                ? math.min(60, half * 0.1) * math.sin(m.phase * 0.42)
                : 0);
        auroraRays(
          n,
          x,
          half,
          (low ? math.min(high, h * 0.7) : high) *
              m.grown *
              math.max(rise, 0.05),
          seed,
          m.phase,
          shape.fold,
          shape.shift,
          set,
        );
        n
          ..head(m.head, m.busy, m.flare, below: !shape.fromTop)
          ..hot(
            x,
            half * 0.42,
            0.85 * shape.white,
            curtain * (1 + 0.10 * math.sin(m.phase * 0.8)),
          )
          // Two running panels show two moments of it.
          ..hang(half, m.phase + seed * 7.3);
      }
    } else {
      n
        ..head(m.head, m.busy, 0, below: true)
        ..hot(0, 1, 0, 0)
        ..hang(1, 0);
    }
    n.write(shader);
    canvas.drawRect(
      rect.inflate(1),
      Paint()
        ..shader = shader
        ..isAntiAlias = false,
    );
  }

  // Two pieces side by side show different colours, and one shows the same
  // ones each time.
  // By where it stands in the page, however far that is scrolled, so a part has
  // the same colours each time it comes back.
  double _placeSeed() {
    RenderBox from = this;
    var at = Offset.zero;
    while (true) {
      final view = RenderAbstractViewport.maybeOf(from.parent);
      if (view is! RenderBox) break;
      final place = view!.getOffsetToReveal(
        from,
        0,
        rect: Offset.zero & from.size,
        axis: Axis.vertical,
      );
      at += place.rect.topLeft + Offset(0, place.offset);
      from = view as RenderBox;
    }
    at += from.localToGlobal(Offset.zero);
    return ((at.dx * 0.13 + at.dy * 0.21).round() % 97).toDouble();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('lit', value: _motion.lit, ifTrue: 'lit'))
      ..add(DiagnosticsProperty<AuroraFace>('face', _motion.goal.face));
  }
}

/// How wide the line of the keyboard focus is.
const double auroraFocusLine = 1;

// The line that runs round a piece at work without light.
const double _runnerLine = 1.6;

// How far the line of focus stands out from a piece whose face is as bright
// as the line, its width included.
const double _outer = 3;
