/// Blurs what is behind a widget, like glass, in a way that is fast in a browser.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'clip_rrect.dart';
import 'internal/drawn_ahead.dart';
import 'internal/flutter_portal.dart';
import 'internal/steady_round.dart';
import 'shapes.dart' show RawCornerBorder;

/// Put this round your app to make the glass in it ([RawBackdropBlur]) much faster on the web.
///
/// There, Flutter blurs every [BackdropFilter] again in each frame. In this scope a blur is kept while nothing behind
/// it changes.
///
/// [color] is the background of the app and must be opaque. On other platforms this only paints that color.
///
/// {@category Shapes & painting}
class RawBackdropScope extends StatelessWidget {
  /// Shares the blurs of the glass in [child].
  const RawBackdropScope({required this.color, required this.child, super.key});

  /// The background of the app, which must be opaque.
  final Color color;

  /// The app.
  final Widget child;

  /// Whether blurs are shared: only on the web.
  static bool get shares => kDebugMode ? debugShares ?? kIsWeb : kIsWeb;

  /// Replaces [shares] in a test, in debug mode. Set it back to null at the end.
  @visibleForTesting
  static bool? debugShares;

  /// What the glass cost in the last frame, for tests: how many `blurs` were made, and how many areas of glass were
  /// blurred `alone` or used a `kept` picture. `made` is the number of pictures kept since the app started.
  @visibleForTesting
  static ({int blurs, int alone, int kept, int made}) get debugFrame => (
    blurs: _ScopeLayer._blurs,
    alone: _ScopeLayer._alone,
    kept: _ScopeLayer._drawn,
    made: _ScopeLayer._made,
  );

  /// How large, in pixels, the blur of a pane of [sigma] is drawn where a point has
  /// [fine] pixels, for tests: the web engine has a program for each range of them.
  @visibleForTesting
  static double debugBlurDrawn(double sigma, double fine) =>
      sigma * fine * _ScopeLayer._small(sigma, fine);

  @override
  Widget build(BuildContext context) => shares
      ? _Scope(
          color: color,
          pixels: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
          child: child,
        )
      : ColoredBox(color: color, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color));
  }
}

/// Put this round a widget with glass, such as a card or a bar, together with all that is on the glass.
///
/// On the web, in a [RawBackdropScope], a change on the glass then doesn't blur the background again. On other
/// platforms it does nothing.
///
/// Put a [BackdropGroup] round bars and buttons that float side by side, so that they don't blur each other.
///
/// {@category Shapes & painting}
class RawBackdropSurface extends StatelessWidget {
  /// Marks [child] as one widget with glass.
  const RawBackdropSurface({required this.child, super.key});

  /// The glass with all that is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawBackdropScope.shares
      ? _Surface(group: BackdropGroup.of(context)?.backdropKey, child: child)
      : child;
}

/// Glass: blurs what is behind it by [sigma], with [shape] as its edge and [child] on top.
///
/// It fills the space it gets. On the web, put a [RawBackdropScope] round the app to make it fast; on other platforms
/// it is a [BackdropFilter].
///
/// ```dart
/// const RawBackdropSurface(
///   child: Stack(
///     children: [
///       Positioned.fill(
///         child: RawBackdropBlur(sigma: 24, shape: StadiumBorder()),
///       ),
///       Padding(padding: EdgeInsets.all(16), child: Text('Now playing')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Shapes & painting}
class RawBackdropBlur extends StatelessWidget {
  /// Blurs what is behind it by [sigma].
  const RawBackdropBlur({
    required this.sigma,
    this.colors,
    this.shape = const RoundedRectangleBorder(),
    this.grouped = false,
    this.mask,
    this.child,
    super.key,
  });

  /// How much it blurs, as in [ui.ImageFilter.blur].
  final double sigma;

  /// The 20 numbers of a [ColorFilter.matrix] that changes the colours of the blur; null changes nothing.
  final List<double>? colors;

  /// The shape of the glass.
  final ShapeBorder shape;

  /// Whether it is one of many side by side, such as cards in a list. It then ignores what is only near it and not
  /// behind it, which is faster.
  ///
  /// Leave it false for a bar with a page that scrolls behind it.
  final bool grouped;

  /// Fades the glass and [child] by the alpha of a gradient; null doesn't. Use this and not a [ShaderMask] or an
  /// [Opacity] round the glass, which would stop the blur.
  final Gradient? mask;

  /// The content on the glass, cut to [shape].
  final Widget? child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('sigma', sigma))
      ..add(IterableProperty<double>('colors', colors, defaultValue: null))
      ..add(DiagnosticsProperty<ShapeBorder>('shape', shape))
      ..add(FlagProperty('grouped', value: grouped, ifTrue: 'grouped'))
      ..add(DiagnosticsProperty<Gradient>('mask', mask, defaultValue: null));
  }

  static ui.ImageFilter _filter(
    double sigma,
    List<double>? colors, [
    TileMode beyond = TileMode.mirror,
  ]) {
    // Always composed: Flutter 3.50 on the web drops a colour filter on its own
    // from a backdrop.
    final inner = sigma > 0
        ? ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: beyond)
        : ui.ImageFilter.matrix(Matrix4.identity().storage);
    return colors == null
        ? inner
        : ui.ImageFilter.compose(
            outer: ColorFilter.matrix(colors),
            inner: inner,
          );
  }

  // [_filter] for a drawing that is opaque everywhere but may end within a pixel:
  // what the blur takes in from beyond its end is left out of the mean, so that
  // the glass is not clear at the window's edge.
  static ui.ImageFilter _whole(double sigma, List<double>? colors) {
    final all = <double>[
      for (var row = 0; row < 4; row++)
        for (var i = 0; i < 5; i++)
          if (colors != null)
            switch (i) {
              3 => 0,
              4 => colors[row * 5 + 4] + 255 * colors[row * 5 + 3],
              _ => colors[row * 5 + i],
            }
          else if (row == 3)
            i == 4 ? 255 : 0
          else
            i == row ? 1 : 0,
    ];
    // Beyond the window a browser goes on with its last pixels.
    return _filter(sigma, all, TileMode.clamp);
  }

  // For a drawing of the page, or of a layer [apart], which may be clear.
  static ui.ImageFilter _within(
    double sigma,
    List<double>? colors, {
    required bool apart,
  }) => apart ? _filter(sigma, colors, TileMode.decal) : _whole(sigma, colors);

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.maybeOf(context);
    if (RawBackdropScope.shares) {
      return _Blur(
        sigma: sigma,
        colors: colors,
        shape: shape,
        direction: direction,
        grouped: grouped,
        mask: mask,
        child: child,
      );
    }
    final filter = _filter(sigma, colors);
    var inside = child ?? const SizedBox.expand();
    if (mask case final mask?) {
      inside = CustomPaint(
        foregroundPainter: _Mask(mask, direction),
        child: inside,
      );
    }
    final blurred = grouped
        ? BackdropFilter.grouped(filter: filter, child: inside)
        : BackdropFilter(filter: filter, child: inside);
    return switch (shape) {
      RoundedRectangleBorder(borderRadius: BorderRadius.zero) => ClipRect(
        child: blurred,
      ),
      RoundedRectangleBorder(:final borderRadius) => RawClipRRect(
        borderRadius: borderRadius,
        child: blurred,
      ),
      _ => ClipPath(
        clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
        child: blurred,
      ),
    };
  }
}

class _Mask extends CustomPainter {
  const _Mask(this.mask, this.direction);

  final Gradient mask;
  final TextDirection? direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    (Offset.zero & size).inflate(1),
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = mask.createShader(
        Offset.zero & size,
        textDirection: direction,
      ),
  );

  @override
  bool shouldRepaint(_Mask old) =>
      old.mask != mask || old.direction != direction;
}

class _Scope extends SingleChildRenderObjectWidget {
  const _Scope({required this.color, required this.pixels, super.child});

  final Color color;
  final double pixels;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScope(color, pixels, ahead: DrawnAhead.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderScope renderObject) =>
      renderObject
        ..color = color
        ..pixels = pixels;
}

class _RenderScope extends RenderProxyBox {
  _RenderScope(this._color, this._pixels, {required this.ahead});

  final bool ahead;

  Color _color;
  set color(Color to) {
    if (to == _color) return;
    _color = to;
    markNeedsPaint();
  }

  double _pixels;
  set pixels(double to) {
    if (to == _pixels) return;
    _pixels = to;
    markNeedsPaint();
  }

  final LayerHandle<_ScopeLayer> _layer = LayerHandle<_ScopeLayer>();

  // The colour, in a layer of its own: what else is painted anew here (a route
  // that opens) leaves it the picture it was, and with it what cards show of it.
  final LayerHandle<PictureLayer> _ground = LayerHandle<PictureLayer>();
  Color? _drawn;

  PictureLayer _groundOf(Rect box) {
    final last = _ground.layer;
    if (last != null && last.canvasBounds == box && _drawn == _color) {
      return last;
    }
    final recorder = ui.PictureRecorder();
    Canvas(recorder, box).drawRect(box, Paint()..color = _drawn = _color);
    return _ground.layer = PictureLayer(box)..picture = recorder.endRecording();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final layer = _layer.layer ??= _ScopeLayer();
    layer
      ..area = offset & size
      ..pixels = _pixels
      ..ahead = ahead
      ..covers = _color.a == 1;
    context.pushLayer(layer, (context, offset) {
      context.addLayer(_groundOf(offset & size));
      super.paint(context, offset);
    }, offset);
  }

  @override
  void dispose() {
    _ground.layer = null;
    _layer.layer = null;
    super.dispose();
  }
}

/// Implement this in a render object that only lays out its children and paints nothing itself.
///
/// Without it, a [RawBackdropBlur] that is [RawBackdropBlur.grouped] takes the render object for something behind the
/// glass, and blurs more often.
///
/// {@category Shapes & painting}
abstract interface class RawPaintsNothing {}

class _Surface extends SingleChildRenderObjectWidget {
  const _Surface({required this.group, super.child});

  final BackdropKey? group;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSurface(group);

  @override
  void updateRenderObject(BuildContext context, _RenderSurface renderObject) =>
      renderObject.group = group;
}

class _RenderSurface extends RenderProxyBox {
  _RenderSurface(this._group);

  BackdropKey? _group;
  set group(BackdropKey? to) {
    if (to == _group) return;
    _group = to;
    markNeedsCompositedLayerUpdate();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  OffsetLayer updateCompositedLayer({required _SurfaceLayer? oldLayer}) =>
      (oldLayer ?? _SurfaceLayer())
        ..size = size
        ..group = _group
        ..of = this;

  // What only places, clips or fades its children and paints nothing itself.
  static const Set<Type> _places = {
    RenderAnimatedOpacity,
    RenderAnimatedSize,
    RenderAspectRatio,
    RenderBlockSemantics,
    RenderClipPath,
    RenderClipRRect,
    RenderClipRect,
    RenderConstrainedBox,
    RenderExcludeSemantics,
    RenderFittedBox,
    RenderFlex,
    RenderFractionalTranslation,
    RenderIgnorePointer,
    RenderIndexedSemantics,
    RenderAbsorbPointer,
    RenderIntrinsicHeight,
    RenderIntrinsicWidth,
    RenderLimitedBox,
    RenderListBody,
    RenderMergeSemantics,
    RenderMetaData,
    RenderOffstage,
    RenderOpacity,
    RenderPadding,
    RenderPointerListener,
    RenderPositionedBox,
    RenderRepaintBoundary,
    RenderSemanticsAnnotations,
    RenderSemanticsGestureHandler,
    RenderSliverList,
    RenderSliverPadding,
    RenderSliverToBoxAdapter,
    RenderStack,
    RenderTapRegion,
    RenderTransform,
    RenderWrap,
  };

  static bool _only(RenderObject box) =>
      _places.contains(box.runtimeType) ||
      box is RawPaintsNothing ||
      // A tooltip's is one of Flutter's own.
      box is RenderMouseRegion ||
      box.runtimeType == FlutterPortal.type;

  // Whether anything in [box] may paint: not in one that only keeps a place.
  static bool _paints(RenderObject box) {
    if (!_only(box)) return true;
    var any = false;
    box.visitChildren((c) => any = any || _paints(c));
    return any;
  }

  // On how many of the layers it stands on nothing lies under it, from the
  // nearest up. The engine tells no more of a picture than the room it was given:
  // of a long column's, all of it, although there may be a heading in it alone.
  int get clear {
    var layers = 0;
    var box = Offset.zero & size;
    RenderObject node = this;
    while (true) {
      final up = node.parent;
      if (up == null ||
          !_only(up) &&
              up is! RenderAbstractViewport &&
              up is! RenderAbstractLayoutBuilderMixin) {
        return layers;
      }
      Rect within(RenderObject child, Rect r) {
        final to = Matrix4.identity();
        up.applyPaintTransform(child, to);
        return MatrixUtils.transformRect(to, r);
      }

      final at = box = within(node, box);
      // Children are painted in their order, in a viewport maybe not.
      final ordered = _places.contains(up.runtimeType);
      var free = true, before = true;
      up.visitChildren((c) {
        if (c == node) {
          before = false;
        } else if (free && (before || !ordered)) {
          free = !within(c, c.paintBounds).overlaps(at) || !_paints(c);
        }
      });
      if (!free) return layers;
      if (up.isRepaintBoundary) layers++;
      node = up;
    }
  }
}

class _SurfaceLayer extends OffsetLayer {
  Size size = Size.zero;
  BackdropKey? group;
  _RenderSurface? of;

  // Whether it floats beside [other], in one group with it.
  bool beside(_SurfaceLayer? other) =>
      other != null && other != this && group != null && group == other.group;
}

class _Blur extends SingleChildRenderObjectWidget {
  const _Blur({
    required this.sigma,
    required this.colors,
    required this.shape,
    required this.direction,
    required this.grouped,
    required this.mask,
    super.child,
  });

  final double sigma;
  final List<double>? colors;
  final ShapeBorder shape;
  final TextDirection? direction;
  final bool grouped;
  final Gradient? mask;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBlur(this);

  @override
  void updateRenderObject(BuildContext context, _RenderBlur renderObject) =>
      renderObject.of = this;
}

class _RenderBlur extends RenderProxyBox {
  _RenderBlur(this._of);

  _Blur _of;
  set of(_Blur to) {
    final from = _of;
    _of = to;
    if (to.sigma != from.sigma ||
        to.shape != from.shape ||
        to.direction != from.direction ||
        to.grouped != from.grouped ||
        to.mask != from.mask ||
        !listEquals(to.colors, from.colors)) {
      markNeedsPaint();
    }
  }

  // Made anew only when it changes: another shader is another picture.
  ui.Shader? _shaded;
  (Gradient, TextDirection?, Size)? _shadedFor;

  ui.Shader? _shader(Gradient? mask, TextDirection? direction) {
    final now = mask == null ? null : (mask, direction, size);
    if (now != _shadedFor) {
      _shadedFor = now;
      _shaded = mask?.createShader(
        Offset.zero & size,
        textDirection: direction,
      );
    }
    return _shaded;
  }

  final LayerHandle<RawBackdropBlurLayer> _layer =
      LayerHandle<RawBackdropBlurLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  Size computeSizeForNoChild(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = offset & size, shape = _of.shape;
    final layer = _layer.layer ??= RawBackdropBlurLayer();
    layer
      ..outline = switch (shape) {
        RoundedRectangleBorder(borderRadius: BorderRadius.zero) => box,
        RoundedRectangleBorder(:final borderRadius) => steadyRound(
          borderRadius.resolve(_of.direction).toRRect(box),
        ),
        // Out of a path the engine reads a round box back a millionth from round.
        _ => switch (RawCornerBorder.maybeRRect(
          shape,
          box,
          textDirection: _of.direction,
        )) {
          final round? => steadyRound(round),
          null => shape.getOuterPath(box, textDirection: _of.direction),
        },
      }
      ..sigma = _of.sigma
      ..colors = _of.colors
      ..grouped = _of.grouped
      ..mask = _shader(_of.mask, _of.direction);
    context.pushLayer(layer, super.paint, offset);
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

/// The layer of a [RawBackdropBlur], for a render object that paints its glass itself with [PaintingContext.pushLayer].
///
/// Keep it in a [LayerHandle], return true from [RenderObject.alwaysNeedsCompositing], and put a [RawBackdropSurface]
/// round the render object. Use it only when [RawBackdropScope.shares] is true, and otherwise a [BackdropFilterLayer].
///
/// {@category Shapes & painting}
class RawBackdropBlurLayer extends ContainerLayer {
  /// The shape of the glass: a [Rect], an [RRect], an [RSuperellipse] or a [Path].
  Object outline = Rect.zero;

  // What it is cut with: in a browser a round box always in the same way, whoever
  // gave it. Filled, one takes few programs as it is, and has a finer edge.
  Object get _cut => switch (outline) {
    final RRect r => steadyRound(r),
    final other => other,
  };

  /// How much it blurs, as in [ui.ImageFilter.blur].
  double sigma = 0;

  /// The 20 numbers of a [ColorFilter.matrix] that changes the colours of the blur; null changes nothing.
  List<double>? colors;

  /// Whether it ignores what is only near it ([RawBackdropBlur.grouped]).
  bool grouped = false;

  /// Fades the glass and its content by the alpha of a shader; null doesn't. It starts at the top left corner of the
  /// [outline].
  ui.Shader? mask;

  /// The opacity of the glass and its content, from 0 to 1.
  double opacity = 1;

  Rect get _bounds => switch (outline) {
    final Rect r => r,
    final RRect r => r.outerRect,
    final RSuperellipse r => r.outerRect,
    final Path p => p.getBounds(),
    _ => Rect.zero,
  };

  void _clip(Canvas c) {
    switch (_cut) {
      case final Rect r:
        c.clipRect(r, doAntiAlias: false);
      case final RRect r:
        c.clipRRect(r);
      case final RSuperellipse r:
        c.clipRSuperellipse(r);
      case final Path p:
        c.clipPath(p);
    }
  }

  void _melt(Canvas c, ui.Shader mask) {
    final box = _bounds;
    c
      ..save()
      ..translate(box.left, box.top)
      ..drawRect(
        (Offset.zero & box.size).inflate(1),
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = mask,
      )
      ..restore();
  }

  // What the scope found out about it for the frame [_turn].
  int _turn = -1;
  _ScopeLayer? _scope;
  _Space _space = _Space.none;
  Rect _box = Rect.zero;
  _Look? _look;

  // What lay behind it in the frame before, and for how many it has been so.
  int _seen = -1, _stood = 0;
  List<_Op> _behind = const [];

  // Whether that has moved or changed on the page since it is there, as under a bar
  // of a page that scrolls, and when it did so last.
  bool _slid = false;
  Duration _since = Duration.zero;

  // Whether it is in a layer of its own ([_Wrap.apart]).
  bool _apart = false;

  // Those of its group that show the same blur in this frame: the first draws them
  // all, and the others have an empty list. Null for one by itself.
  List<RawBackdropBlurLayer>? _strip;

  // Holds the pictures of the frame: the engine's layers free only those right
  // in them.
  ui.EngineLayer? _inner, _under;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void dispose() {
    _inner?.dispose();
    _under?.dispose();
    _inner = _under = null;
    super.dispose();
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    final scope = _scope,
        look = scope != null && _turn == scope._turn ? _look : null;
    final old = _inner, oldUnder = _under;
    _inner = _under = null;
    if (look is _Out) {
      engineLayer = null;
      old?.dispose();
      oldUnder?.dispose();
      return;
    }
    final strip = look is _Fresh ? _strip : null;
    if (strip != null && strip.isNotEmpty) {
      _under = _space.undo(builder);
      final recorder = ui.PictureRecorder();
      final box = _boxOf(strip);
      scope!._together(Canvas(recorder, box), strip, box);
      final picture = recorder.endRecording();
      builder
        ..addPicture(Offset.zero, picture)
        ..pop();
      picture.dispose();
    }
    final alpha = (opacity.clamp(0.0, 1.0) * 255).round();
    // The old layer isn't handed on: it may be one of another kind.
    engineLayer = switch (_cut) {
      final Rect r => builder.pushClipRect(r),
      final RRect r => builder.pushClipRRect(
        r,
        // The web's own dart:ui asks for it.
        // ignore: avoid_redundant_argument_values
        clipBehavior: Clip.antiAlias,
      ),
      final RSuperellipse r => builder.pushClipRSuperellipse(
        r,
        // The web's own dart:ui asks for it.
        // ignore: avoid_redundant_argument_values
        clipBehavior: Clip.antiAlias,
      ),
      final Path p => builder.pushClipPath(p),
      final other => throw ArgumentError.value(
        other,
        'outline',
        'is no Rect, RRect, RSuperellipse or Path',
      ),
    };
    if (look == null) {
      // By itself. What lies on it fades with it: under an opacity a backdrop
      // filter would see nothing.
      builder.pushBackdropFilter(RawBackdropBlur._filter(sigma, colors));
      addChildrenToScene(builder);
      if (alpha < 255 || mask != null) {
        final recorder = ui.PictureRecorder();
        final all = _bounds.inflate(1), c = Canvas(recorder, all);
        if (alpha < 255) {
          c.drawRect(
            all,
            Paint()
              ..blendMode = BlendMode.dstIn
              ..color = Color.fromARGB(alpha, 0, 0, 0),
          );
        }
        if (mask case final mask?) _melt(c, mask);
        final picture = recorder.endRecording();
        _inner = builder.pushOffset(0, 0);
        builder
          ..addPicture(Offset.zero, picture)
          ..pop();
        picture.dispose();
      }
      builder.pop();
    } else {
      if (alpha < 255) builder.pushOpacity(alpha);
      if (mask case final mask?) {
        builder.pushShaderMask(mask, _bounds, BlendMode.dstIn);
      }
      _inner = _space.undo(builder);
      if (look is _Kept) {
        builder.addPicture(Offset.zero, look.picture!);
      } else if (look is _Fresh && strip == null) {
        final recorder = ui.PictureRecorder();
        look.draw(Canvas(recorder, _box), _box, look.scope.pixels);
        final picture = recorder.endRecording();
        builder.addPicture(Offset.zero, picture);
        picture.dispose();
      }
      builder.pop();
      addChildrenToScene(builder);
      if (mask != null) builder.pop();
      if (alpha < 255) builder.pop();
    }
    builder.pop();
    old?.dispose();
    oldUnder?.dispose();
  }

  static Rect _boxOf(List<RawBackdropBlurLayer> panes) =>
      [for (final p in panes) p._box].reduce((a, b) => a.expandToInclude(b));

  void _fill(Canvas c, Paint paint) {
    switch (outline) {
      case final Rect r:
        c.drawRect(r, paint);
      case final RRect r:
        c.drawRRect(r, paint);
      case final RSuperellipse r:
        c.drawRSuperellipse(r, paint);
      case final Path p:
        c.drawPath(p, paint);
    }
  }
}

// Where something lies on the page: moved, or, in full, turned or larger too.
@immutable
class _Space {
  const _Space(this.dx, this.dy, [this.full]);

  static const _Space none = _Space(0, 0);

  final double dx, dy;
  final Matrix4? full;

  _Space moved(double x, double y) {
    if (x == 0 && y == 0) return this;
    final m = full;
    return m == null
        ? _Space(dx + x, dy + y)
        : _Space(0, 0, m.clone()..translateByDouble(x, y, 0, 1));
  }

  _Space turned(Matrix4 by) {
    final only = MatrixUtils.getAsTranslation(by);
    if (only != null) return moved(only.dx, only.dy);
    final m = full;
    return _Space(
      0,
      0,
      (m == null ? Matrix4.translationValues(dx, dy, 0) : m.clone())
        ..multiply(by),
    );
  }

  Rect rect(Rect r) =>
      full == null ? r.translate(dx, dy) : MatrixUtils.transformRect(full!, r);

  bool near(_Space o) {
    final a = full, b = o.full;
    if (a == null || b == null) {
      return a == null &&
          b == null &&
          (dx - o.dx).abs() < .001 &&
          (dy - o.dy).abs() < .001;
    }
    for (var i = 0; i < 16; i++) {
      if ((a.storage[i] - b.storage[i]).abs() > .0001) return false;
    }
    return true;
  }

  // Whether something in it has any size, so that there is a way back.
  bool get flat => full != null && Matrix4.tryInvert(full!) == null;

  void apply(Canvas c) =>
      full == null ? c.translate(dx, dy) : c.transform(full!.storage);

  void back(Canvas c) => full == null
      ? c.translate(-dx, -dy)
      : c.transform(Matrix4.inverted(full!).storage);

  // The page's own space again for a scene that is in this one.
  ui.EngineLayer undo(ui.SceneBuilder b) => full == null
      ? b.pushOffset(-dx, -dy)
      : b.pushTransform(Matrix4.inverted(full!).storage);
}

// A clip or an effect round what is painted.
class _Wrap {
  _Wrap(this.space, this.key, this.open, [this.close]);

  final _Space space;
  final List<Object?> key;

  // Both in [space].
  final void Function(Canvas c) open;
  final void Function(Canvas c)? close;

  // Whether the page has a layer of its own for it. A backdrop filter in one sees
  // only what was painted in it.
  bool apart = false;

  bool same(_Wrap o) =>
      identical(this, o) || space.near(o.space) && listEquals(key, o.key);
}

bool _sameWraps(List<_Wrap> a, List<_Wrap> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!a[i].same(b[i])) return false;
  }
  return true;
}

// Whether what lies in [outer] is round [inner] too.
bool _round(List<_Wrap> outer, List<_Wrap> inner) {
  if (outer.length > inner.length) return false;
  for (var i = 0; i < outer.length; i++) {
    if (!outer[i].same(inner[i])) return false;
  }
  return true;
}

// Something painted: a picture, a pane's glass, or, with neither, something that
// can't be read.
class _Op {
  _Op(this.at, this.space, this.wraps, this.bounds, {this.picture, this.home})
    : look = null,
      pane = null,
      _pane = null;

  _Op.glass(this.at, this.space, this.wraps, this.bounds, this.pane)
    : picture = null,
      home = null,
      look = pane!._look,
      _pane = (pane.outline, pane.opacity, pane.mask);

  // [o] as it is in the layer that the first [to] of its wraps end with.
  _Op.within(_Op o, int to)
    : at = o.at,
      space = o.space,
      wraps = o.wraps.sublist(to),
      bounds = o.bounds,
      picture = o.picture,
      home = o.home,
      pane = o.pane,
      look = o.look,
      _pane = o._pane;

  final int at;
  final _Space space;
  final List<_Wrap> wraps;
  final Rect bounds;
  final ui.Picture? picture;

  // The part it was painted in.
  _SurfaceLayer? part;

  // The layer it was painted on, of all that is painted together.
  final Layer? home;
  final RawBackdropBlurLayer? pane;
  final _Look? look;

  // What its pane was like in this frame, besides what it shows.
  final (Object, double, ui.Shader?)? _pane;

  bool get known => picture != null || look != null;

  bool same(_Op o) => identical(look, o.look) && known && _stands(o);

  bool _stands(_Op o) =>
      identical(picture, o.picture) &&
      identical(pane, o.pane) &&
      _pane == o._pane &&
      space.near(o.space) &&
      _sameWraps(wraps, o.wraps);

  // Whether it lies where [o] lay, a frame before. A pane under which nothing
  // moves may have got its picture since.
  bool rests(_Op o) => same(o) || pane != null && !pane!._slid && _stands(o);
}

bool _sameOps(List<_Op> a, List<_Op> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!a[i].same(b[i])) return false;
  }
  return true;
}

// The parts with glass, each with what was painted in it.
class _Part {
  _Part(this.layer, this.rect);

  final _SurfaceLayer layer;
  final Rect rect;
  final List<_Op> ops = [];

  // The layers it stands on, from the nearest up. Some are no repaint boundary's,
  // so that it stands free on as many of them as its [_RenderSurface.clear] says.
  late final List<Layer> _on = [
    for (var l = layer.parent; l != null; l = l.parent)
      if (l is OffsetLayer) l,
  ];

  late final int _clear = layer.of?.clear ?? 0;

  // Whether nothing painted on [home] lies under it.
  bool freeOf(Layer? home) {
    final i = home == null ? -1 : _on.indexOf(home);
    return i >= 0 && i < _clear;
  }
}

// A pane that is blurred for this frame alone, with its place in the page.
typedef _Drawn = ({
  RawBackdropBlurLayer pane,
  int at,
  List<_Wrap> wraps,
  _SurfaceLayer? part,
  BackdropKey group,
});

// What a pane shows.
sealed class _Look {}

// Nothing: it is out of the window, or has no size.
class _Out extends _Look {
  static final _Out only = _Out();
}

// What lies on it alone: there is nothing behind it in its layer.
class _Bare extends _Look {
  static final _Bare only = _Bare();
}

// A picture that is kept as long as what it shows stays the same.
class _Kept extends _Look {
  _Kept(this.behind, this.sigma, this.colors, this.area, {required this.apart});

  final List<_Op> behind;
  final double sigma;
  final List<double>? colors;

  // Whether it is one of a layer, not of the page.
  final bool apart;

  // What it is a picture of.
  final Rect area;
  ui.Image? image;
  ui.Picture? picture;
  int used = 0;

  bool fits(RawBackdropBlurLayer p, List<_Op> of, Rect box) =>
      sigma == p.sigma &&
      apart == p._apart &&
      behind.length == of.length &&
      box.left >= area.left &&
      box.top >= area.top &&
      box.right <= area.right &&
      box.bottom <= area.bottom &&
      listEquals(colors, p.colors) &&
      _sameOps(of, behind);

  void dispose() {
    picture?.dispose();
    image?.dispose();
  }
}

// A blur of what was painted before it, in this frame alone.
class _Fresh extends _Look {
  _Fresh(
    this.scope,
    this.behind,
    this.sigma,
    this.colors, {
    required this.apart,
  });

  final _ScopeLayer scope;
  final List<_Op> behind;
  final double sigma;
  final List<double>? colors;
  final bool apart;

  // On the page's own canvas, within [box].
  void draw(Canvas c, Rect box, double fine) {
    c
      ..save()
      ..clipRect(box, doAntiAlias: false);
    scope._blurred(c, behind, sigma, colors, fine, apart: apart);
    c.restore();
  }
}

class _ScopeLayer extends ContainerLayer {
  Rect area = Rect.zero;
  double pixels = 1;
  bool covers = true;

  // Whether it is drawn ahead, unseen: each pane is blurred in the first frame and
  // gets its picture in the second. The engine draws that in a second place, with
  // programs of its own, for which the page would wait later.
  bool ahead = false;

  static int _blurs = 0, _alone = 0, _drawn = 0, _made = 0;

  int _turn = 0;
  final List<_Kept> _keeps = [];

  // The frame as it is read.
  int _count = 0;
  bool _making = false;
  final List<_Op> _all = [], _page = [];
  final List<_Part> _parts = [];
  final Map<LeaderLayer, _Space> _leaders = {};
  final List<_Drawn> _fresh = [];

  @override
  bool get alwaysNeedsAddToScene => true;

  bool get _outermost {
    for (var l = parent; l != null; l = l.parent) {
      if (l is _ScopeLayer) return false;
    }
    return true;
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (_outermost) _read();
    addChildrenToScene(builder);
  }

  @override
  void dispose() {
    _rest?.cancel();
    for (final k in _keeps) {
      k.dispose();
    }
    _keeps.clear();
    super.dispose();
  }

  void _read() {
    _turn++;
    _blurs = _alone = _drawn = _count = 0;
    _making = false;
    _moving.clear();
    if (covers) _visit(this, this, _Space.none, const [], null, true);
    _share();
    _all.clear();
    _page.clear();
    _parts.clear();
    _leaders.clear();
    _await();
    // One that was gone for a moment comes back without a blur.
    _keeps.removeWhere((k) {
      if (_turn - k.used < 60) return false;
      k.dispose();
      return true;
    });
  }

  void _add(_Op op, _Part? part) {
    _all.add(op..part = part?.layer);
    (part?.ops ?? _page).add(op);
  }

  void _visit(
    ContainerLayer from,
    Layer home,
    _Space at,
    List<_Wrap> wraps,
    _Part? part,
    bool known,
  ) {
    for (var l = from.firstChild; l != null; l = l.nextSibling) {
      if (l is PictureLayer) {
        final picture = l.picture;
        if (picture == null) continue;
        _add(
          _Op(
            _count++,
            at,
            wraps,
            at.rect(l.canvasBounds),
            picture: known ? picture : null,
            home: home,
          ),
          part,
        );
      } else if (l is RawBackdropBlurLayer) {
        _pane(l, at, wraps, part, known);
        if (l.firstChild == null || l._look is _Out) continue;
        _visit(l, home, at, [...wraps, ..._over(l, at)], part, known);
      } else if (l is _SurfaceLayer) {
        final to = at.moved(l.offset.dx, l.offset.dy);
        var own = part;
        if (own == null) {
          own = _Part(l, to.rect(Offset.zero & l.size));
          _parts.add(own);
        }
        _visit(l, l, to, wraps, own, known);
      } else if (l is ContainerLayer) {
        _into(l, home, at, wraps, part, known);
      } else {
        final box = switch (l) {
          TextureLayer(:final rect) => rect,
          PlatformViewLayer(:final rect) => rect,
          _ => null,
        };
        _add(_Op(_count++, at, wraps, box == null ? area : at.rect(box)), part);
      }
    }
  }

  // What is round that which lies on [p].
  static List<_Wrap> _over(RawBackdropBlurLayer p, _Space at) {
    final alpha = (p.opacity.clamp(0.0, 1.0) * 255).round();
    return [
      if (alpha < 255) _opacity(at, alpha),
      if (p.mask case final mask?)
        _Wrap(at, [mask, p._bounds], (c) => c.saveLayer(null, Paint()), (c) {
          p._melt(c, mask);
          c.restore();
        }),
      _Wrap(at, [p.outline], p._clip),
    ];
  }

  static _Wrap _opacity(_Space at, int alpha) => _Wrap(
    at,
    [alpha],
    (c) => c.saveLayer(null, Paint()..color = Color.fromARGB(alpha, 0, 0, 0)),
    (c) => c.restore(),
  );

  // The layers whose drawing is known. Any other, a backdrop filter among them,
  // may do anything with what is in it.
  static const Set<Type> _flutters = {
    ContainerLayer,
    OffsetLayer,
    TransformLayer,
    OpacityLayer,
    ImageFilterLayer,
    ColorFilterLayer,
    ShaderMaskLayer,
    ClipRectLayer,
    ClipRRectLayer,
    ClipRSuperellipseLayer,
    ClipPathLayer,
    LeaderLayer,
    FollowerLayer,
    _ScopeLayer,
  };

  void _into(
    ContainerLayer l,
    Layer home,
    _Space at,
    List<_Wrap> wraps,
    _Part? part,
    bool known,
  ) {
    var to = at;
    _Wrap? round;
    if (!_flutters.contains(l.runtimeType) && l is! AnnotatedRegionLayer) {
      // Where it draws isn't known either: over all that comes after it.
      _add(_Op(_count++, at, wraps, area), part);
      return _visit(l, home, at, wraps, part, false);
    }
    switch (l) {
      case TransformLayer(:final offset, :final transform?):
        to = at.moved(offset.dx, offset.dy).turned(transform);
      case OpacityLayer(:final offset, :final alpha):
        to = at.moved(offset.dx, offset.dy);
        if (alpha != null && alpha < 255) round = _opacity(to, alpha);
      case ImageFilterLayer(:final offset, :final imageFilter):
        to = at.moved(offset.dx, offset.dy);
        if (imageFilter != null) {
          round = _Wrap(
            to,
            [imageFilter],
            (c) => c.saveLayer(null, Paint()..imageFilter = imageFilter),
            (c) => c.restore(),
          );
        }
      case OffsetLayer(:final offset):
        to = at.moved(offset.dx, offset.dy);
      case ClipRectLayer(:final clipRect?, :final clipBehavior):
        if (clipBehavior != Clip.none) {
          // Hard, as all of these are drawn small: a soft edge would ask the
          // graphics card for programs that the page itself does without.
          round = _Wrap(at, [
            clipRect,
          ], (c) => c.clipRect(clipRect, doAntiAlias: false));
        }
      case ClipRRectLayer(:final clipRRect?, :final clipBehavior):
        if (clipBehavior != Clip.none) {
          round = _Wrap(at, [clipRRect], (c) => c.clipRRect(clipRRect));
        }
      case ClipRSuperellipseLayer(
        :final clipRSuperellipse?,
        :final clipBehavior,
      ):
        if (clipBehavior != Clip.none) {
          round = _Wrap(at, [
            clipRSuperellipse,
          ], (c) => c.clipRSuperellipse(clipRSuperellipse));
        }
      case ClipPathLayer(:final clipPath?, :final clipBehavior):
        if (clipBehavior != Clip.none) {
          round = _Wrap(at, [clipPath], (c) => c.clipPath(clipPath));
        }
      case ColorFilterLayer(:final colorFilter?):
        round = _Wrap(
          at,
          [colorFilter],
          (c) => c.saveLayer(null, Paint()..colorFilter = colorFilter),
          (c) => c.restore(),
        );
      case ShaderMaskLayer(:final shader?, :final maskRect?, :final blendMode?):
        round = _Wrap(
          at,
          [shader, maskRect, blendMode],
          (c) => c.saveLayer(maskRect, Paint()),
          (c) => c
            ..translate(maskRect.left, maskRect.top)
            ..drawRect(
              Offset.zero & maskRect.size,
              Paint()
                ..shader = shader
                ..blendMode = blendMode,
            )
            ..restore(),
        );
      case LeaderLayer(:final offset):
        to = at.moved(offset.dx, offset.dy);
        _leaders[l] = to;
      case FollowerLayer():
        final leader = l.link.leader, by = l.linkedOffset ?? Offset.zero;
        final found = leader == null ? null : _leaders[leader];
        if (found != null) {
          to = found.moved(by.dx, by.dy);
        } else if (leader != null) {
          known = false;
        } else if (l.showWhenUnlinked ?? true) {
          final alone = l.unlinkedOffset ?? Offset.zero;
          to = at.moved(alone.dx, alone.dy);
        } else {
          return;
        }
    }
    // Nothing is seen of what has no size.
    if (to.flat) return;
    // What has an end of its own, not a clip.
    if (round?.close != null) round!.apart = true;
    _visit(
      l,
      l is OffsetLayer ? l : home,
      to,
      round == null ? wraps : [...wraps, round],
      part,
      known,
    );
  }

  void _pane(
    RawBackdropBlurLayer p,
    _Space at,
    List<_Wrap> wraps,
    _Part? part,
    bool known,
  ) {
    p
      .._turn = _turn
      .._scope = this
      .._space = at
      .._look = null
      .._strip = null;
    // A pixel more than its outline, whose edge is soft.
    final box = at.rect(p._bounds);
    p._box = box.inflate(1);
    if (box.isEmpty || !box.overlaps(area) || p.opacity <= 0 || at.flat) {
      p._look = _Out.only;
      return;
    }
    if (known) _find(p, box, wraps, part);
    if (p._look == null) _alone++;
    final group = part?.layer.group;
    if (p._look is _Fresh &&
        p.grouped &&
        !p._apart &&
        p.mask == null &&
        group != null) {
      _fresh.add((
        pane: p,
        at: _count,
        wraps: wraps,
        part: part?.layer,
        group: group,
      ));
    }
    _add(_Op.glass(_count++, at, wraps, box, p), part);
  }

  // The panes of a group with the same blur have it once: small, then cut to all
  // their outlines. That needs one more drawing as large as they are together, so
  // only for what lies close to each other.
  void _share() {
    while (_fresh.length > 1) {
      final first = _fresh.removeAt(0), a = first.pane;
      final near = [first];
      for (final o in _fresh) {
        final b = o.pane;
        if (o.group == first.group &&
            b.sigma == a.sigma &&
            listEquals(b.colors, a.colors) &&
            _sameWraps(o.wraps, first.wraps) &&
            // Nothing that it shows was painted since but its own shadow.
            b._behind.every((op) => op.at < first.at || op.part == o.part)) {
          near.add(o);
        }
      }
      if (near.length == 1) continue;
      final panes = [for (final o in near) o.pane];
      final box = RawBackdropBlurLayer._boxOf(panes).intersect(area);
      double size(Rect r) => r.width * r.height;
      if (size(box) > panes.fold(0.0, (sum, p) => sum + size(p._box)) * 1.5 ||
          size(box) > size(area) / 4) {
        continue;
      }
      for (final o in near) {
        o.pane._strip = const [];
        _fresh.remove(o);
      }
      a._strip = panes;
      _blurs -= panes.length - 1;
    }
    _fresh.clear();
  }

  // Draws the glass of [panes] on the page's canvas, within [box].
  void _together(Canvas c, List<RawBackdropBlurLayer> panes, Rect box) {
    final seen = {for (final p in panes) ...p._behind}.toList()
      ..sort((a, b) => a.at - b.at);
    c
      ..clipRect(box, doAntiAlias: false)
      ..saveLayer(box, Paint());
    for (final p in panes) {
      c.save();
      p._space.apply(c);
      p._fill(
        c,
        Paint()..color = Color.fromRGBO(0, 0, 0, p.opacity.clamp(0.0, 1.0)),
      );
      c.restore();
    }
    final first = panes.first;
    _blurred(
      c,
      seen,
      first.sigma,
      first.colors,
      pixels,
      apart: false,
      blend: BlendMode.srcIn,
    );
    c.restore();
  }

  // What lies behind [p], and what it shows of it.
  void _find(RawBackdropBlurLayer p, Rect box, List<_Wrap> wraps, _Part? part) {
    final sight = box.inflate(3 * p.sigma), seen = box.intersect(area);
    final behind = <_Op>[];
    // Only glass that takes part in its group: any other sees all under it.
    bool beside(_Op o) => p.grouped && (part?.layer.beside(o.part) ?? false);
    final own = wraps.lastIndexWhere((w) => w.apart);
    p._apart = own >= 0;
    if (p._apart) {
      for (final o in _all) {
        if (o.bounds.overlaps(sight) &&
            !beside(o) &&
            own < o.wraps.length &&
            identical(o.wraps[own], wraps[own])) {
          behind.add(_Op.within(o, own + 1));
        }
      }
      if (behind.isEmpty) {
        p._look = _Bare.only;
        return;
      }
    } else if (!p.grouped) {
      for (final o in _all) {
        if (o.bounds.overlaps(sight) && !beside(o)) behind.add(o);
      }
    } else {
      // What it lies on. What is only near it counts where the two may move
      // apart: a pane over a list that scrolls sees what comes towards it.
      for (final o in _page) {
        if (!o.bounds.overlaps(sight)) continue;
        if (o.bounds.overlaps(box)
            ? part == null || !part.freeOf(o.home)
            : !_round(o.wraps, wraps)) {
          behind.add(o);
        }
      }
      var mixed = false;
      for (final other in _parts) {
        if (other != part &&
            (other.layer.beside(part?.layer) || !other.rect.overlaps(box))) {
          continue;
        }
        for (final o in other.ops) {
          if (o.bounds.overlaps(sight)) {
            behind.add(o);
            mixed = true;
          }
        }
      }
      if (mixed) behind.sort((a, b) => a.at - b.at);
    }
    for (final o in behind) {
      if (!o.known) return;
    }
    final stands = p._seen == _turn - 1 && _sameOps(behind, p._behind);
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    if (!stands) {
      p._since = now;
      // Not so for a card that itself moves over what stands still.
      p._slid =
          p._slid || p._behind.any((was) => !_all.any((o) => o.rests(was)));
    }
    p
      .._seen = _turn
      .._stood = stands ? p._stood + 1 : 0
      .._behind = behind;
    for (final k in _keeps) {
      if (k.fits(p, behind, seen)) {
        k.used = _turn;
        p._look = k;
        _drawn++;
        return;
      }
    }
    // Nothing moved for a few frames: cards get their picture now, as they may
    // be about to scroll over what stands still; one in a frame at most. Where the
    // page moves under the pane it may only have stopped for a moment, and the
    // picture would be made for nothing, in the middle of a scroll.
    final rests = p._slid ? now - p._since >= _long : p.grouped;
    if (ahead ? _turn > 1 : rests && !_making && p._stood >= _still) {
      _making = true;
      p._look = _keep(p, behind, box);
      _drawn++;
      return;
    }
    p._look = _Fresh(this, behind, p.sigma, p.colors, apart: p._apart);
    _blurs++;
    if (!p._slid) _moving.add((p, box));
  }

  static const int _still = 3;
  static const Duration _long = Duration(seconds: 5);

  // The panes that were blurred for the last frame alone. Once the page rests
  // they get a picture too, one at a time and between the frames: the engine
  // draws it in a second place, where it may have to wait for the graphics card
  // and build its programs again. With it a caret that blinks costs no blur.
  final List<(RawBackdropBlurLayer, Rect)> _moving = [];
  Timer? _rest;

  void _await() {
    if (_moving.isEmpty || _rest != null) return;
    final turn = _turn;
    _rest = Timer(const Duration(milliseconds: 300), () {
      _rest = null;
      if (turn == _turn) {
        final (p, box) = _moving.removeAt(0);
        // Glass over glass that has none yet waits for that.
        final stands = !p._behind.any((o) => o.look is _Fresh);
        if (p.attached && p._seen == _turn && stands) {
          _keep(p, p._behind, box);
        }
      }
      _await();
    });
  }

  // How small something is drawn to be blurred. The engine halves a picture before
  // it blurs it by more than four pixels, a pass each time; drawn this small from
  // the start it needs none. It has one program for a blur of 2.4 to 3.6 pixels and
  // others for a smaller and a larger one, so all come to lie in there. In whole
  // 64ths or finer halves of them, which leave the ends of a pill round. Glass under
  // other glass is blurred in a drawing that is small already, and may have to be
  // drawn larger for it. [fine] is how many pixels a point has where it is drawn.
  static double _small(double sigma, double fine) {
    final most = 3.6 / (sigma * fine);
    if (sigma <= 0 || most >= 1 && fine >= 1) return 1;
    var parts = 64.0;
    while (most * parts < 4 && parts < 65536) {
      parts *= 2;
    }
    return (most * parts).floor() / parts;
  }

  // [size] to its last whole pixel, [fine] to a point. One that the window covers
  // a part of would show some of the ground under all that ends with the window,
  // and the blur goes on with it beyond.
  static Size _full(Size size, double fine) {
    double full(double v) => math.max(1, (v * fine + .01).floor()) / fine;
    return Size(full(size.width), full(size.height));
  }

  // Draws [ops] blurred on the page's canvas.
  void _blurred(
    Canvas c,
    List<_Op> ops,
    double sigma,
    List<double>? colors,
    double fine, {
    required bool apart,
    BlendMode blend = BlendMode.srcOver,
  }) {
    final small = _small(sigma, fine);
    final all = Offset.zero & _full(area.size, small * fine) * small;
    final filter = RawBackdropBlur._within(sigma * small, colors, apart: apart);
    c
      ..save()
      ..translate(area.left, area.top)
      ..saveLayer(
        all,
        Paint()
          ..isAntiAlias = false
          ..blendMode = blend
          ..imageFilter = small == 1
              ? filter
              : ui.ImageFilter.compose(
                  outer: ui.ImageFilter.matrix(
                    Matrix4.diagonal3Values(1 / small, 1 / small, 1).storage,
                    filterQuality: FilterQuality.low,
                  ),
                  inner: filter,
                ),
      )
      ..clipRect(all, doAntiAlias: false)
      ..scale(small)
      ..translate(-area.left, -area.top);
    _draw(c, ops, fine * small);
    c
      ..restore()
      ..restore();
  }

  _Kept _keep(RawBackdropBlurLayer p, List<_Op> behind, Rect box) {
    final fine = pixels * _small(p.sigma, pixels);
    // Cards share one of the whole window; a bar's is as large as the bar.
    // Both begin on a pixel of what [_blurred] draws, so that nothing moves when
    // the one takes the place of the other.
    var of = area;
    if (!p.grouped || p._apart || fine > 1) {
      final near = box.inflate(2).intersect(area);
      double down(double v, double from) =>
          from + ((v - from) * fine).floor() / fine;
      of = Rect.fromLTRB(
        down(near.left, area.left),
        down(near.top, area.top),
        near.right,
        near.bottom,
      );
    }
    final w = math.max(1, (of.width * fine).ceil()),
        h = math.max(1, (of.height * fine).ceil());
    final kept = _Kept(behind, p.sigma, p.colors, of, apart: p._apart)
      ..used = _turn;
    final all = area.topLeft & _full(area.size, fine);
    final small = ui.PictureRecorder();
    // Every canvas here is told its bounds. Without them the web engine reckons
    // from a corner a thousand million pixels away, where a number of 32 bits
    // knows only every 64th pixel, and leaves out words near the edge of a clip.
    final c = Canvas(small, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()))
      // The same both ways, as circles are cheaper than ovals.
      ..scale(fine)
      ..translate(-of.left, -of.top)
      // Beyond its bounds the blur goes on with the last pixels.
      ..saveLayer(
        all,
        Paint()
          ..imageFilter = RawBackdropBlur._within(
            p.sigma,
            p.colors,
            apart: p._apart,
          ),
      )
      ..clipRect(all, doAntiAlias: false);
    _draw(c, behind, fine);
    c.restore();
    final drawing = small.endRecording();
    final image = kept.image = drawing.toImageSync(w, h);
    drawing.dispose();
    final whole = ui.PictureRecorder();
    Canvas(whole, of).drawImageRect(
      image,
      Offset.zero & Size(w.toDouble(), h.toDouble()),
      of.topLeft & Size(w / fine, h / fine),
      // The pane's own outline cuts it: a soft edge of its own would be drawn for
      // nothing, and is a program more for the graphics card.
      Paint()
        ..filterQuality = FilterQuality.low
        ..isAntiAlias = false,
    );
    kept.picture = whole.endRecording();
    _made++;
    _keeps.add(kept);
    return kept;
  }

  // Draws [ops] where they lie on the page, each clip and effect once round all
  // that follow each other in it.
  static void _draw(Canvas c, List<_Op> ops, double fine) {
    final open = <_Wrap>[];
    void shut(int to) {
      while (open.length > to) {
        final w = open.removeLast();
        if (w.close case final close?) {
          w.space.apply(c);
          close(c);
        }
        c.restore();
      }
    }

    for (final o in ops) {
      final wraps = o.wraps;
      var same = 0;
      while (same < open.length &&
          same < wraps.length &&
          identical(open[same], wraps[same])) {
        same++;
      }
      shut(same);
      for (var i = same; i < wraps.length; i++) {
        final w = wraps[i];
        c.save();
        w.space.apply(c);
        w.open(c);
        w.space.back(c);
        open.add(w);
      }
      c.save();
      o.space.apply(c);
      if (o.picture case final picture?) {
        c.drawPicture(picture);
      } else if (o.look case final look?) {
        final pane = o.pane!;
        final fades = pane.opacity < 1 || pane.mask != null;
        if (fades) {
          c.saveLayer(
            null,
            Paint()
              ..color = Color.fromRGBO(0, 0, 0, pane.opacity.clamp(0.0, 1.0)),
          );
        }
        pane._clip(c);
        o.space.back(c);
        switch (look) {
          case _Kept(:final picture?):
            c.drawPicture(picture);
          case final _Fresh fresh:
            fresh.draw(c, pane._box, fine);
          case _:
            break;
        }
        if (pane.mask case final mask?) {
          o.space.apply(c);
          pane._melt(c, mask);
        }
        if (fades) c.restore();
      }
      c.restore();
    }
    shut(0);
  }
}
