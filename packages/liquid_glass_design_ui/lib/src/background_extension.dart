import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'page.dart';
import 'programs.dart';
import 'slab.dart' show wayUp;
import 'stops.dart';
import 'strips.dart' show PageLook;

/// A picture that runs on under the glass beside it, as iOS's background extension effect: [child] keeps out of the padding at its sides,
/// and a mirrored, blurred copy of it fills that padding, as if it went on under the sidebar or the inspector there.
///
/// It goes by [MediaQueryData.padding], as [SafeArea] does: beside a [GlassSidebar] a [GlassSplitView]'s page has the sidebar's width at its
/// start, so a picture there reaches the window's edge under the sidebar's glass while all of it stays in view beside it. [left], [top],
/// [right] and [bottom] say which sides it fills; [child] sees the padding there as taken. Where those sides have no padding it is [child]
/// and nothing more: no copy, no blur.
///
/// The copy is [child] mirrored about its own edge: sharp where it meets it, and more blurred the further it lies from it, as Apple's is.
/// Past [child]'s own width its far edge goes on. It is made of what [child] has painted in the same frame, so a picture that loads, moves or
/// plays shows there at once, and [child] itself is built and painted only once. Taps and a screen reader find [child] alone.
///
/// Words go over the picture in a [Stack], not inside [child], or the copy shows them mirrored. Where [child] lets what lies behind it show
/// through, that comes along in the copy. Use one on a screen, round a picture.
///
/// ```dart
/// GlassSplitView(
///   sidebar: sidebar,
///   detail: ListView(
///     padding: EdgeInsets.zero,
///     children: [
///       Stack(
///         children: [
///           GlassBackgroundExtension(child: Image.asset('assets/coast.jpg', height: 300, fit: BoxFit.cover)),
///           const Positioned(left: 20, bottom: 16, child: Text('Coast path')),
///         ],
///       ),
///       ...stops,
///     ],
///   ),
/// )
/// ```
///
/// A [Stack]'s [Positioned] is laid out in the whole box, padding and all: put the words in a [SafeArea] there to keep them beside the
/// glass.
class GlassBackgroundExtension extends StatelessWidget {
  /// Fills the padding at the sides that are true with a copy of [child].
  const GlassBackgroundExtension({
    super.key,
    this.left = true,
    this.top = true,
    this.right = true,
    this.bottom = true,
    required this.child,
  });

  /// Whether it fills the padding on the left.
  final bool left;

  /// Whether it fills the padding at the top.
  final bool top;

  /// Whether it fills the padding on the right.
  final bool right;

  /// Whether it fills the padding at the foot.
  final bool bottom;

  /// The picture.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = MediaQuery.paddingOf(context);
    return _Extension(
      pad: EdgeInsets.fromLTRB(
        left ? p.left : 0,
        top ? p.top : 0,
        right ? p.right : 0,
        bottom ? p.bottom : 0,
      ),
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: left,
        removeTop: top,
        removeRight: right,
        removeBottom: bottom,
        child: child,
      ),
    );
  }
}

class _Extension extends SingleChildRenderObjectWidget {
  const _Extension({required this.pad, super.child});

  final EdgeInsets pad;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderExtension(pad);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderExtension renderObject,
  ) => renderObject.padding = pad;
}

// The child in the box less the padding it fills, as a Padding lays it out, and the copy beside it.
class _RenderExtension extends RenderPadding {
  _RenderExtension(EdgeInsets pad) : super(padding: pad);

  bool get _fills {
    final p = padding as EdgeInsets;
    return p.left > 0 || p.top > 0 || p.right > 0 || p.bottom > 0;
  }

  @override
  set padding(EdgeInsetsGeometry value) {
    final had = _fills;
    super.padding = value;
    if (_fills != had) markNeedsCompositingBitsUpdate();
  }

  @override
  bool get alwaysNeedsCompositing => _fills;

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final child = this.child;
    if (!_fills || child == null || child.size.isEmpty) {
      layer = null;
      return;
    }
    final at = (child.parentData! as BoxParentData).offset;
    final copy = (layer as _CopyLayer?) ?? _CopyLayer();
    layer = copy
      ..outer = offset & size
      ..picture = offset + at & child.size;
    context.addLayer(copy);
  }
}

// One part of the box beside the picture, and the way to the picture from there: across its edge, and how far from it the part reaches.
typedef _Strip = ({
  Rect rect,
  Matrix4 mirror,
  Offset edge,
  Offset out,
  double far,
});

// The copy, drawn into the page from what the page has painted of the picture, so that glass over it sees it too.
class _CopyLayer extends PaneLayer implements SeesUnfaded {
  // The whole box, and the picture in it, in the points of the layer around it.
  Rect outer = Rect.zero, picture = Rect.zero;

  ui.Picture? _drawn;
  Object? _key;

  // What it began in the last frame where it was drawn without the page's pictures.
  List<ui.EngineLayer> _begun = const [];

  // Measured on Apple's: an edge in the copy is blurred by about a ninth of its distance from the picture, up to 10 points at 90 and on.
  // The copy is the picture as it is, then at these blurs, each laid over the one before as the distance grows to where it is that blur.
  static const _sigmas = [0.0, 2.5, 5.0, 10.0];
  static const _perPoint = .11;

  // Without the page's pictures: one blur, of the middle of the ramp.
  static const _plain = 6.0;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) =>
      GlassPrograms.ready ? [this] : const [];

  @override
  Iterable<GlassProgram> get programs => const [.blur];

  // [turn] puts each seam on the picture's first whole device pixel: there the copy covers the picture's edge pixel, which a seam between
  // two pixels leaves part of the page's, with the picture's own first one, and no line shows between them.
  List<_Strip> _strips([Matrix4? turn]) {
    final m = turn?.storage;
    double inX(double x, {required bool up}) => m == null
        ? x
        : ((up
                      ? (m[0] * x + m[12]).ceilToDouble()
                      : (m[0] * x + m[12]).floorToDouble()) -
                  m[12]) /
              m[0];
    double inY(double y, {required bool up}) => m == null
        ? y
        : ((up
                      ? (m[5] * y + m[13]).ceilToDouble()
                      : (m[5] * y + m[13]).floorToDouble()) -
                  m[13]) /
              m[5];
    final b = outer,
        p = Rect.fromLTRB(
          inX(picture.left, up: true),
          inY(picture.top, up: true),
          inX(picture.right, up: false),
          inY(picture.bottom, up: false),
        ),
        l = picture.left - b.left,
        t = picture.top - b.top,
        r = b.right - picture.right,
        f = b.bottom - picture.bottom;
    Matrix4 across({double? x, double? y}) => Matrix4.identity()
      ..translateByDouble(x == null ? 0 : 2 * x, y == null ? 0 : 2 * y, 0, 1)
      ..scaleByDouble(x == null ? 1 : -1, y == null ? 1 : -1, 1, 1);
    _Strip strip(Rect rect, {double? x, double? y, required Offset out}) => (
      rect: rect,
      mirror: across(x: x, y: y),
      edge: Offset(x ?? rect.center.dx, y ?? rect.center.dy),
      out: out,
      far: math.max(rect.width * out.dx.abs(), rect.height * out.dy.abs()),
    );
    return [
      if (l > 0)
        strip(
          Rect.fromLTRB(b.left, p.top, p.left, p.bottom),
          x: p.left,
          out: const Offset(-1, 0),
        ),
      if (r > 0)
        strip(
          Rect.fromLTRB(p.right, p.top, b.right, p.bottom),
          x: p.right,
          out: const Offset(1, 0),
        ),
      if (t > 0)
        strip(
          Rect.fromLTRB(p.left, b.top, p.right, p.top),
          y: p.top,
          out: const Offset(0, -1),
        ),
      if (f > 0)
        strip(
          Rect.fromLTRB(p.left, p.bottom, p.right, b.bottom),
          y: p.bottom,
          out: const Offset(0, 1),
        ),
      // A corner is the picture's corner mirrored both ways, blurred by its distance from that corner.
      if (l > 0 && t > 0)
        strip(
          Rect.fromLTRB(b.left, b.top, p.left, p.top),
          x: p.left,
          y: p.top,
          out: const Offset(-1, -1),
        ),
      if (r > 0 && t > 0)
        strip(
          Rect.fromLTRB(p.right, b.top, b.right, p.top),
          x: p.right,
          y: p.top,
          out: const Offset(1, -1),
        ),
      if (l > 0 && f > 0)
        strip(
          Rect.fromLTRB(b.left, p.bottom, p.left, b.bottom),
          x: p.left,
          y: p.bottom,
          out: const Offset(-1, 1),
        ),
      if (r > 0 && f > 0)
        strip(
          Rect.fromLTRB(p.right, p.bottom, b.right, b.bottom),
          x: p.right,
          y: p.bottom,
          out: const Offset(1, 1),
        ),
    ];
  }

  // The part of the picture the copy is made of: as far into it from each edge as the strip beside that edge reaches, and past its far
  // edge where the picture is narrower than that.
  Rect get _read {
    final p = picture, b = outer;
    final l = p.left - b.left,
        t = p.top - b.top,
        r = b.right - p.right,
        f = b.bottom - p.bottom;
    Rect? all;
    for (final part in [
      if (l > 0) Rect.fromLTRB(p.left, p.top, p.left + l, p.bottom),
      if (r > 0) Rect.fromLTRB(p.right - r, p.top, p.right, p.bottom),
      if (t > 0) Rect.fromLTRB(p.left, p.top, p.right, p.top + t),
      if (f > 0) Rect.fromLTRB(p.left, p.bottom - f, p.right, p.bottom),
    ]) {
      all = all?.expandToInclude(part) ?? part;
    }
    return all ?? Rect.zero;
  }

  Matrix4 _turn(PageLayer page) =>
      Matrix4.diagonal3Values(page.dpr, page.dpr, 1)
        ..multiply(wayUp(this, page));

  Rect _onPage(Rect r, PageLayer page) =>
      MatrixUtils.transformRect(_turn(page), r);

  @override
  Rect box(PageLayer page) => _onPage(outer, page);

  @override
  Rect sight(PageLayer page) => _onPage(_read.inflate(3 * _sigmas.last), page);

  @override
  Rect focus(PageLayer page) => _onPage(_read, page);

  @override
  double shrink(PageLayer page) => 1;

  @override
  List<PageLook> looks(PageLayer page, Rect area) {
    // Only the pixels the picture covers wholly: the rest of its edge is carried on from them.
    final p = _onPage(picture, page),
        within = Rect.fromLTRB(
          p.left.ceilToDouble(),
          p.top.ceilToDouble(),
          math.max(p.left.ceilToDouble() + 1, p.right.floorToDouble()),
          math.max(p.top.ceilToDouble() + 1, p.bottom.floorToDouble()),
        );
    return [
      for (final sigma in _sigmas)
        (
          part: _onPage(_read.inflate(1 + sigma / 3), page),
          sigma: sigma,
          within: within,
          mirrored: false,
        ),
    ];
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    for (final l in _begun) {
      l.dispose();
    }
    _begun = const [];
    if (builder is! PageRecorder ||
        !GlassPrograms.ready ||
        builder.overView(box(builder.page))) {
      _drop();
      return _behind(builder);
    }
    if (!builder.sees(this)) return _drop();
    final page = builder.page,
        turn = _turn(page),
        shot = builder.shot(this),
        now = (shot, outer, picture, turn);
    if (_drawn == null || now != _key) {
      _drop();
      _key = now;
      _drawn = _draw(shot, turn);
    }
    // Drawn as the page is, so that glass painted after it sees it.
    builder
      ..pushClipRect(outer, clipBehavior: Clip.hardEdge)
      ..addPicture(Offset.zero, _drawn!)
      ..pop();
  }

  ui.Picture _draw(PageShot shot, Matrix4 turn) {
    final rec = ui.PictureRecorder(),
        c = Canvas(rec),
        back = Matrix4.tryInvert(turn);
    if (back == null) return rec.endRecording();
    for (final s in _strips(turn)) {
      final r = s.rect;
      void look(int i, Paint paint) {
        c
          ..save()
          ..transform(s.mirror.storage)
          ..transform(back.storage);
        shot.look(i).draw(c, paint);
        c.restore();
      }

      c
        ..save()
        ..clipRect(r, doAntiAlias: false);
      look(0, Paint());
      for (var i = 1; i < _sigmas.length; i++) {
        final from = _sigmas[i - 1] / _perPoint, to = _sigmas[i] / _perPoint;
        if (from >= s.far) break;
        c.saveLayer(r, Paint());
        look(i, Paint());
        c
          ..save()
          ..translate(s.edge.dx, s.edge.dy)
          ..drawRect(
            r.shift(-s.edge),
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = _ramp(s.out, from, to),
          )
          ..restore()
          ..restore();
      }
      c.restore();
    }
    return rec.endRecording();
  }

  // From none at [from] points out from a strip's edge to all at [to], and all beyond, with the edge at the origin: made once for each way
  // out, as a page that scrolls draws its strips again at every frame.
  static final _ramps = <(Offset, double, double), Shader>{};

  static Shader _ramp(Offset out, double from, double to) =>
      _ramps.putIfAbsent((out, from, to), () {
        // A corner: by the distance from the nearer of its two edges, which is the larger way out.
        final corner = out.dx != 0 && out.dy != 0;
        final (:colors, :stops) = spreadStops(const [
          Color(0x00000000),
          Color(0xFF000000),
        ], corner ? [from / to, 1] : null);
        return corner
            ? ui.Gradient.radial(Offset.zero, to, colors, stops)
            : ui.Gradient.linear(out * from, out * to, colors, stops);
      });

  // Without the page's pictures, or over a view of the system's: the page there mirrored into each strip, blurred once.
  void _behind(ui.SceneBuilder builder) {
    final blur = ui.ImageFilter.blur(sigmaX: _plain, sigmaY: _plain);
    final begun = <ui.EngineLayer>[];
    for (final s in _strips()) {
      begun
        ..add(builder.pushClipRect(s.rect, clipBehavior: Clip.hardEdge))
        ..add(
          builder.pushBackdropFilter(
            ui.ImageFilter.compose(
              outer: blur,
              inner: ui.ImageFilter.matrix(s.mirror.storage),
            ),
          ),
        );
      builder
        ..pop()
        ..pop();
    }
    _begun = begun;
  }

  void _drop() {
    _drawn?.dispose();
    _drawn = null;
    _key = null;
  }

  @override
  void dispose() {
    _drop();
    for (final l in _begun) {
      l.dispose();
    }
    super.dispose();
  }
}
