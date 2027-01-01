import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'glass.dart' show GlassScope;
import 'lens.dart' show LensRim;
import 'page.dart';
import 'programs.dart';
import 'run.dart' show Moves;
import 'slab.dart' show wayUp;
import 'squircle.dart';
import 'strips.dart' show PageLook;
import 'style.dart' show isGlass;

/// The magnifier of a field: a drop of clear glass that comes out of the line while a finger holds the caret or pulls a handle, and shows the
/// words under the finger a quarter larger. None where the platform in force has a pointer. Light or dark as [brightness] says; null follows the
/// platform. Not exported.
TextMagnifierConfiguration glassMagnifier(Brightness? brightness) =>
    switch (brightness) {
      null => _plain,
      Brightness.light => _light,
      Brightness.dark => _dark,
    };

final _plain = _drop(null),
    _light = _drop(Brightness.light),
    _dark = _drop(Brightness.dark);

TextMagnifierConfiguration _drop(Brightness? brightness) =>
    TextMagnifierConfiguration(
      magnifierBuilder: (context, controller, info) =>
          switch (RawPlatformScope.of(context)) {
            TargetPlatform.iOS || TargetPlatform.android => _Magnifier(
              controller: controller,
              info: info,
              dark:
                  (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
                  Brightness.dark,
            ),
            _ => null,
          },
    );

/// How the drop comes and goes, as Apple's. Seconds and points.
abstract final class MagnifierMotion {
  /// How large it is at rest.
  static const size = Size(114, 88);

  /// How much larger it shows the words.
  static const zoom = 1.25;

  /// How far its middle stands over the middle of the line.
  static const above = 75.0;

  /// How long it takes until it stands still, and to go.
  static const comes = .8, goes = .16;

  /// How far past its words' room in the field it still shows the page.
  static const beside = 8.0;

  /// How far below the line a finger may be.
  static const below = 48.0;

  /// How much of it there is [time] after it came: of its size, and of its way up from the line.
  static double grown(double time) =>
      1 - (1 + _rate * time) * math.exp(-_rate * time);
  static const _rate = 16.0;

  /// How much of its colours.
  static double there(double time) => math.min(time / .2, 1);

  /// As it has grown it sways once: wider and flatter by this share, 1 at the most.
  static double sway(double time) {
    final t = (time - .48) / .13;
    return math.exp(-t * t);
  }

  /// How much wider and how much flatter that is.
  static const wider = .07, flatter = .06;

  /// How much of it is left, [gone] of its way out.
  static double left(double gone) => 1 - .65 * math.pow(gone.clamp(0, 1), 1.4);
}

class _Magnifier extends StatefulWidget {
  const _Magnifier({
    required this.controller,
    required this.info,
    required this.dark,
  });

  final MagnifierController controller;
  final ValueNotifier<MagnifierInfo> info;
  final bool dark;

  @override
  State<_Magnifier> createState() => _MagnifierState();
}

class _MagnifierState extends State<_Magnifier>
    with SingleTickerProviderStateMixin {
  static Duration _for(double seconds) =>
      Duration(microseconds: (seconds * 1e6).round());

  late final _life = AnimationController(
    vsync: this,
    duration: _for(MagnifierMotion.comes),
    reverseDuration: _for(MagnifierMotion.goes),
  );

  // How far the finger lies beside the caret: one that pulls a handle may have taken it at its side.
  late final double _beside = () {
    final info = widget.info.value,
        beside = info.globalGesturePosition.dx - info.caretRect.center.dx;
    return beside.abs() > 24 ? 0.0 : beside;
  }();

  Moves _moves = Moves.all;

  // How far it had come when it was sent away.
  double _from = 1;

  // Whether it is gone because the finger is too far below. Else what has sent it away wants it gone for good.
  bool _away = false;

  @override
  void initState() {
    super.initState();
    widget.controller.animationController = _life;
    widget.info.addListener(_place);
    _life.addStatusListener((status) {
      if (status == AnimationStatus.reverse) _from = _life.value;
    });
    GlassPrograms.news.addListener(_place);
    _life.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _moves = Moves.of(context);
    if (_moves == Moves.none) {
      _life.duration = _life.reverseDuration = Duration.zero;
    }
  }

  @override
  void dispose() {
    GlassPrograms.news.removeListener(_place);
    widget.info.removeListener(_place);
    if (widget.controller.animationController == _life) {
      widget.controller.animationController = null;
    }
    _life.dispose();
    super.dispose();
  }

  // Apple's goes as the finger leaves the line downwards, and comes back with it.
  void _place() {
    final info = widget.info.value, controller = widget.controller;
    if (info.globalGesturePosition.dy - info.caretRect.center.dy >
        MagnifierMotion.below) {
      if (controller.shown) {
        _away = true;
        controller.hide(removeFromOverlay: false);
      }
    } else if (_away) {
      _away = false;
      _life.forward();
    }
    setState(() {});
  }

  // What of the page is in its middle: the line, where the finger is. At the field's sides it shows no more of what lies beside the field.
  Offset _focus(MagnifierInfo info) {
    final half = MagnifierMotion.size.width / 2 / MagnifierMotion.zoom;
    final x = info.globalGesturePosition.dx - _beside,
        field = info.fieldBounds,
        left = field.left - MagnifierMotion.beside + half,
        right = field.right + MagnifierMotion.beside - half;
    return Offset(
      left > right ? field.center.dx : x.clamp(left, right),
      info.caretRect.center.dy,
    );
  }

  @override
  Widget build(BuildContext context) {
    final at = _focus(widget.info.value);
    final glass =
        isGlass(context) &&
        !GlassScope.reduceTransparencyOf(context) &&
        GlassPrograms.ready &&
        GlassPrograms.of(.lens) != null &&
        context.findAncestorWidgetOfExactType<GlassScope>() != null;
    return IgnorePointer(
      child: ExcludeSemantics(
        // From one line to the next it goes in a moment.
        child: TweenAnimationBuilder<Offset>(
          tween: Tween(end: at),
          duration: _moves == Moves.none
              ? Duration.zero
              : const Duration(milliseconds: 45),
          curve: Curves.easeOut,
          builder: (context, at, _) => AnimatedBuilder(
            animation: _life,
            builder: (context, _) => _shown(context, at, glass: glass),
          ),
        ),
      ),
    );
  }

  Widget _shown(BuildContext context, Offset at, {required bool glass}) {
    final going = _life.status == AnimationStatus.reverse,
        time = (going ? _from : _life.value) * MagnifierMotion.comes,
        gone = going && _from > 0 ? 1 - _life.value / _from : 0.0,
        moves = _moves == Moves.all,
        left = moves ? MagnifierMotion.left(gone) : 1.0,
        size = (moves ? MagnifierMotion.grown(time) : 1) * left,
        sway = moves ? MagnifierMotion.sway(time) : 0.0,
        there =
            (_moves == Moves.none ? 1 : MagnifierMotion.there(time)) *
            (1 - gone);
    if (_life.isDismissed || there <= 0) return const SizedBox.expand();
    const rest = MagnifierMotion.size, edge = 10.0;
    final screen = MediaQuery.sizeOf(context),
        half = rest.width / 2,
        middle = Offset(
          screen.width < rest.width + 2 * edge
              ? screen.width / 2
              : at.dx.clamp(edge + half, screen.width - edge - half),
          at.dy - MagnifierMotion.above * size,
        ),
        box = Rect.fromCenter(
          center: middle,
          width: rest.width * size * (1 + MagnifierMotion.wider * sway),
          height: rest.height * size * (1 - MagnifierMotion.flatter * sway),
        ),
        // No further out than the words' own size: the lens shows nothing from past its own.
        zoom = math.max(
          MagnifierMotion.zoom * left * left * left,
          1.05,
        );
    if (box.height < 4) return const SizedBox.expand();
    if (glass) {
      return MagnifierDrop(
        box: box,
        focus: at,
        zoom: zoom,
        there: there,
        dark: widget.dark ? 1 : 0,
        dpr: MediaQuery.devicePixelRatioOf(context),
      );
    }
    // Without glass it is a plain one with a hairline round it.
    return Stack(
      children: [
        Positioned.fromRect(
          rect: box,
          child: RawMagnifier(
            size: box.size,
            focalPointOffset: at - box.center,
            magnificationScale: zoom,
            decoration: MagnifierDecoration(
              opacity: there,
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(box.shortestSide / 2),
                side: BorderSide(
                  color: widget.dark
                      ? const Color(0x40FFFFFF)
                      : const Color(0x26000000),
                ),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  offset: Offset(0, 5),
                  blurRadius: 14,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The drop as it is drawn in one frame. Not exported.
class MagnifierDrop extends LeafRenderObjectWidget {
  /// Draws it at [box], in the points of the screen.
  const MagnifierDrop({
    super.key,
    required this.box,
    required this.focus,
    required this.zoom,
    required this.there,
    required this.dark,
    required this.dpr,
  });

  /// Where it is.
  final Rect box;

  /// What of the page is in its middle.
  final Offset focus;

  /// How much larger it shows that, how much of it there is, how dark the interface is, and device pixels per point.
  final double zoom, there, dark, dpr;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderDrop(this);

  @override
  void updateRenderObject(BuildContext context, _RenderDrop renderObject) =>
      renderObject
        .._widget = this
        ..markNeedsPaint();
}

class _RenderDrop extends RenderBox {
  _RenderDrop(this._widget);

  MagnifierDrop _widget;
  final _layer = LayerHandle<_DropLayer>();

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final layer = _layer.layer ??= _DropLayer();
    layer.set(_widget, offset);
    context.pushLayer(layer, (context, offset) {}, offset);
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

// The lens's shader, without words of its own and with the page under the line in it.
class _DropLayer extends PaneLayer implements Pane {
  static const _rim = LensRim(
    far: 9,
    steep: 2.2,
    reach: 17,
    back: 1.5,
    backReach: 5,
    shrink: 0,
    step: 1.1,
    fringe: 9,
    side: .5,
    ends: 1,
  );

  // No words: a picture with nothing on it.
  static final ui.Image _none = () {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder);
    final picture = recorder.endRecording(), image = picture.toImageSync(4, 4);
    picture.dispose();
    return image;
  }();

  Rect _box = Rect.zero;
  Offset _focus = Offset.zero;
  double _zoom = 1, _there = 1, _dark = 0, _dpr = 1;

  ui.FragmentShader? _shader;
  ui.Picture? _picture;
  PageShot? _shot;
  List<double>? _toPage;

  void set(MagnifierDrop drop, Offset offset) {
    _box = drop.box.shift(offset);
    _focus = drop.focus + offset;
    _zoom = drop.zoom;
    _there = drop.there;
    _dark = drop.dark;
    _dpr = drop.dpr;
    _forget();
  }

  void _forget() {
    _picture?.dispose();
    _picture = null;
  }

  // The page can change under it while it stands.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) => [this];

  @override
  Iterable<GlassProgram> get programs => const [.lens];

  Matrix4 _turn(PageLayer page) =>
      Matrix4.diagonal3Values(page.dpr, page.dpr, 1)
        ..multiply(wayUp(this, page));

  // The part of the page that is seen in it.
  Rect get _seen => Rect.fromCenter(
    center: _focus,
    width: _box.width / _zoom,
    height: _box.height / _zoom,
  ).inflate(2);

  @override
  Rect sight(PageLayer page) => MatrixUtils.transformRect(_turn(page), _seen);

  @override
  Rect focus(PageLayer page) => sight(page);

  // Glass anywhere in what it shows is part of that, as a field of glass is.
  @override
  Rect box(PageLayer page) =>
      MatrixUtils.transformRect(_turn(page), _box.expandToInclude(_seen));

  @override
  List<PageLook> looks(PageLayer page, Rect area) => [
    (part: area, sigma: 0, within: null, mirrored: false),
  ];

  @override
  double shrink(PageLayer page) => 1;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (builder is! PageRecorder) return;
    final program = GlassPrograms.of(.lens);
    if (program == null || !builder.sees(this)) return _forget();
    final page = builder.page, shot = builder.shot(this), to = _way(page);
    if (_picture == null ||
        !identical(shot, _shot) ||
        !listEquals(to, _toPage)) {
      _forget();
      _shot = shot;
      _toPage = to;
      _picture = _draw(program, shot, to);
    }
    builder.glass(MatrixUtils.transformRect(_turn(page), _box), () {
      final share = (255 * _there).round();
      if (share < 255) forOneFrame(builder, builder.pushOpacity(share));
      builder.addPicture(Offset.zero, _picture!);
      if (share < 255) builder.pop();
    });
  }

  // Its device pixels on the page: two axes, and where its first would lie if it stood over what it shows.
  List<double> _way(PageLayer page) {
    final m = _turn(page),
        k = 1 / _dpr,
        from = _focus - _box.size.center(Offset.zero);
    final o = MatrixUtils.transformPoint(m, from),
        x = MatrixUtils.transformPoint(m, from + Offset(k, 0)) - o,
        y = MatrixUtils.transformPoint(m, from + Offset(0, k)) - o;
    return [x.dx, x.dy, y.dx, y.dy, o.dx, o.dy];
  }

  ui.Picture _draw(ui.FragmentProgram program, PageShot shot, List<double> to) {
    final shader = _shader ??= program.fragmentShader(),
        shade = _rim.shade,
        size = _box.size * _dpr,
        map = shot.map(0);
    // As lens.frag numbers them.
    final values = <double>[
      size.width, size.height, _dpr, 1, //
      to[4], to[5], 0, 0, //
      ...to.take(4), //
      _dark, 1, 1, 1, //
      0, 0, 4, 4, //
      0, 1, 1, 0, //
      0, 0, 0, 0, //
      0, 1, _rim.step, _rim.fringe, //
      1, 1, _rim.side, 0, //
      _rim.back, _rim.backReach, _rim.reach, 1, //
      ...map.take(4), //
      0, _rim.far, _rim.steep, _rim.backSteep, //
      _rim.shrink, _rim.shrinkReach, _rim.veil, 0, //
      ui.lerpDouble(shade.day, shade.night, _dark)!, //
      shade.depth, shade.drop, shade.inner, //
      shade.outer, 1 / _zoom, 1 / _zoom, 0, //
      0, 0, _rim.tones, 0, //
      _rim.line, _rim.ink, 0, 0, //
      0, 0, 0, 0, //
      ...map.skip(4), //
      ...map,
    ];
    for (final (i, v) in values.indexed) {
      shader.setFloat(i, v);
    }
    final page = shot.look(0).image;
    for (final (i, image) in [page, _none, page].indexed) {
      shader.setImageSampler(i, image, filterQuality: ui.FilterQuality.low);
    }
    final recorder = ui.PictureRecorder(),
        canvas = ui.Canvas(recorder),
        shape = RSuperellipse.fromRectAndRadius(
          _box,
          Radius.circular(_box.shortestSide / 2),
        );
    Squircle.draw(
      canvas,
      shape.shift(const Offset(0, 6)),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, ui.lerpDouble(.13, .3, _dark)!)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    Squircle.cut(canvas, shape);
    canvas
      ..translate(_box.left, _box.top)
      ..scale(1 / _dpr)
      ..drawRect(Offset.zero & size, GlassPrograms.paint(shader));
    return recorder.endRecording();
  }

  @override
  void dispose() {
    _forget();
    _shader?.dispose();
    super.dispose();
  }
}
