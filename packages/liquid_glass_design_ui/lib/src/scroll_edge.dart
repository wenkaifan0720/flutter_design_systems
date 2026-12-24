import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'page.dart';
import 'programs.dart';
import 'slab.dart' show wayUp;
import 'strips.dart' show PageLook;

// Measured on an iPhone 16e (iOS 27.2): columns of black, white, grey and a 12-point grating that scroll under a navigation bar, against the
// same with the effect hidden; the page white, F2F2F7, red, black and 1C1C1E. Apple's bottom toolbar and tab bar over rows: none.
/// What scrolls under a bar, blurred and veiled so that the bar's words and buttons stand clear of it, as on iOS. Every bar that has one
/// uses this one.
///
/// A veil lies evenly over the band: .69 of it on a light page, .72 on a dark one, so that about a third of what scrolls under shows
/// through. Its colour is the page's, a fifth of the way to what scrolls under it taken as a whole: whiter over a light list, darker over
/// dark photos. What lies under it is blurred by 4.4 points near the top (4.1 dark), easing to 2.45
/// (2.0) over the last 39 points; the band ends 54 points under the safe area, 10 under the bar's glass, and stops there. Apple's bottom
/// toolbar and tab bar have none over rows; with less transparency they lie on [GlassScrollEdge.backing].
class GlassScrollEdge extends StatelessWidget {
  /// The edge under a top bar, [shown] as far as it has come in.
  const GlassScrollEdge({
    super.key,
    required this.dark,
    this.shown = 1,
    this.color,
    this.flat = false,
    this.lift = false,
  }) : _backing = false;

  // Measured on Apple's.
  /// What lies under a bar blurred all but flat and nothing more: a bottom bar's backing with less transparency.
  const GlassScrollEdge.backing({super.key})
    : dark = 0,
      shown = 0,
      color = null,
      flat = true,
      lift = false,
      _backing = true;

  /// How dark the bar's words are, from 0 to 1, as they change over.
  final double dark;

  /// How far the edge has come in, from 0 to 1: it comes as something goes under the bar.
  final double shown;

  /// The colour what scrolls under the bar fades to. White on a light page and near black (0E0E0E) on a dark one when null, as iOS's is
  /// over a grouped list's grey too.
  final Color? color;

  /// With less transparency or more contrast: what is under the bar blurred all but flat (its detail at .04 to .15 of the page's).
  final bool flat;

  // Measured on Apple's.
  /// With more contrast alone: lifted by about 8 levels (37 where the photo is 29; with less transparency 29).
  final bool lift;

  final bool _backing;

  /// Where the band ends under a top bar's safe area.
  static const foot = 54.0;

  @override
  Widget build(BuildContext context) => _Edge((
    dark: dark,
    shown: shown,
    page:
        color ??
        Color.lerp(const Color(0xFFFFFFFF), const Color(0xFF0E0E0E), dark)!,
    flat: flat,
    lift: lift,
    backing: _backing,
  ));
}

// How an edge looks: see [GlassScrollEdge]. The page is the colour of its veil.
typedef _Look = ({
  double dark,
  double shown,
  Color page,
  bool flat,
  bool lift,
  bool backing,
});

class _Edge extends LeafRenderObjectWidget {
  const _Edge(this.look);

  final _Look look;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEdge(look);

  @override
  void updateRenderObject(BuildContext context, _RenderEdge renderObject) =>
      renderObject.look = look;
}

class _RenderEdge extends RenderBox {
  _RenderEdge(this._look);

  _Look _look;
  set look(_Look value) {
    if (value == _look) return;
    _look = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    final edge = (layer as _EdgeLayer?) ?? _EdgeLayer();
    layer = edge
      .._rect = offset & size
      .._look = _look;
    context.addLayer(edge);
  }
}

// The page under it, blurred, with the veil over that. Glass on it is drawn with the same pictures of the page.
class _EdgeLayer extends PaneLayer implements SoftEdge {
  late Rect _rect;
  late _Look _look;

  ui.Picture? _picture;
  Object? _drawn;

  // What it began in the last frame where it had no picture.
  List<ui.EngineLayer> _begun = const [];

  // The blur that leaves what is under it all but flat.
  static const _flat = 10.0;

  // The blur that takes what scrolls under the band as a whole, for the veil's colour.
  static const _wide = 48.0;

  // It is blurred more above the last 31 points: the middle of the ease, 23 points under the safe area.
  static const _foot = 31.0;

  bool get _flatly => _look.flat || _look.backing;
  double get _low => _flatly ? _flat : ui.lerpDouble(2.45, 2.0, _look.dark)!;
  double get _high => _flatly ? _flat : ui.lerpDouble(4.4, 4.1, _look.dark)!;

  // What shows is (1 - a) of what scrolls under, blurred, and a of a veil a fifth of the way from the page to the whole of it: 232 over
  // columns of black, white and grey on white, 27 on black; 251 over a grouped Form's F2F2F7, 254 over its cards, 10 over a dark one's
  // black. The whole is a wide blur laid over the near one, the page over both.
  double get _cover => ui.lerpDouble(.69, .72, _look.dark)! * _look.shown;

  @override
  (double, double) get whole =>
      (_wide, _flatly ? 0 : .2 * _cover / (1 - .8 * _cover));

  Rect? get _upper => _flatly || _rect.height <= _foot
      ? null
      : Rect.fromLTRB(_rect.left, _rect.top, _rect.right, _rect.bottom - _foot);

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) =>
      GlassPrograms.ready ? [this] : const [];

  @override
  Iterable<GlassProgram> get programs => const [.blur];

  Matrix4 _turn(PageLayer page) =>
      Matrix4.diagonal3Values(page.dpr, page.dpr, 1)
        ..multiply(wayUp(this, page));

  Rect _around(Rect r, double margin, PageLayer page) =>
      MatrixUtils.transformRect(_turn(page), r.inflate(margin));

  @override
  Rect box(PageLayer page) => _around(_rect, 0, page);

  @override
  Rect sight(PageLayer page) =>
      _around(_rect, 3 * (whole.$2 > 0 ? _wide : _high), page);

  @override
  Rect focus(PageLayer page) => _around(_rect, 3 * _high, page);

  @override
  double shrink(PageLayer page) => 1;

  // A point more on each side, and as much as one of its pixels: between two of them it is drawn right up to the edge.
  @override
  List<PageLook> looks(PageLayer page, Rect area) {
    PageLook look(Rect r, double sigma) =>
        (part: _around(r, 1 + sigma / 3, page), sigma: sigma, within: null);
    return [
      look(_rect, _low),
      if (_upper case final upper?) look(upper, _high),
      if (whole.$2 > 0) look(_rect, _wide),
    ];
  }

  @override
  double blurAt(Rect box, PageLayer page) {
    final upper = _upper;
    return upper != null && box.center.dy < _around(upper, 0, page).bottom
        ? _high
        : _low;
  }

  @override
  void veil(Canvas c, PageLayer page) => _veil(c, box(page));

  void _veil(Canvas c, Rect to) {
    final (:dark, :shown, page: color, :flat, :lift, :backing) = _look;
    if (backing) return;
    final paint = Paint();
    if (flat) {
      // With less transparency or more contrast, as measured: all but flat under a veil from .9 to .82.
      paint.shader = ui.Gradient.linear(
        to.topCenter,
        to.bottomCenter,
        [
          for (final (light, night) in const [
            (.9, .87),
            (.89, .83),
            (.82, .76),
          ])
            color.withValues(alpha: ui.lerpDouble(light, night, dark)! * shown),
        ],
        const [0, .6, 1],
      );
    } else {
      paint.color = color.withValues(alpha: .8 * _cover);
    }
    c.drawRect(to, paint);
    if (lift) c.drawRect(to, Paint()..color = const Color(0x09FFFFFF));
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    for (final l in _begun) {
      l.dispose();
    }
    _begun = const [];
    // Without its shaders it is one blur of what lies there and the veil, and over a map or another view of the system's too, which no picture
    // of the page shows.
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
        now = (shot, _look, _rect, turn);
    if (_picture == null || now != _drawn) {
      _drop();
      _drawn = now;
      _picture = _draw(shot, turn);
    }
    builder.edge(_rect, _picture!);
  }

  ui.Picture _draw(PageShot shot, Matrix4 turn) {
    final rec = ui.PictureRecorder(),
        c = Canvas(rec)..clipRect(_rect, doAntiAlias: false),
        back = Matrix4.tryInvert(turn);
    if (back != null) {
      final upper = _upper;
      c
        ..save()
        ..transform(back.storage);
      shot.look(0).draw(c, Paint());
      if (upper != null) {
        c
          ..save()
          ..clipRect(
            MatrixUtils.transformRect(turn, upper),
            doAntiAlias: false,
          );
        shot.look(1).draw(c, Paint());
        c.restore();
      }
      if (whole.$2 > 0) {
        shot
            .look(upper == null ? 1 : 2)
            .draw(c, Paint()..color = Color.fromRGBO(0, 0, 0, whole.$2));
      }
      c.restore();
    }
    _veil(c, _rect);
    return rec.endRecording();
  }

  void _behind(ui.SceneBuilder builder) {
    final rec = ui.PictureRecorder();
    _veil(Canvas(rec), _rect);
    final sigma = math.max(_low, _high);
    _begun = [
      builder.pushClipRect(_rect, clipBehavior: Clip.hardEdge),
      builder.pushBackdropFilter(
        ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.mirror,
        ),
      ),
    ];
    final veil = _picture = rec.endRecording();
    builder
      ..addPicture(Offset.zero, veil)
      ..pop()
      ..pop();
  }

  void _drop() {
    _picture?.dispose();
    _picture = null;
    _drawn = null;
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
