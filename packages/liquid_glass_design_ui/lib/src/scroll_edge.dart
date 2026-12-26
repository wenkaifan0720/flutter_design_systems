import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'page.dart';
import 'page_beneath.dart';
import 'programs.dart';
import 'slab.dart' show wayUp;
import 'strips.dart' show PageLook;

/// How what scrolls under a bar at the top is veiled, as iOS's `scrollEdgeEffectStyle`.
enum GlassScrollEdgeStyle {
  /// An even veil over the band down to the bar's foot, where it stops, with the colours under it a little stronger: what an iPhone shows by
  /// itself under a navigation bar, over a list, a grouped list or a photograph, light or dark.
  hard,

  /// A veil of the page's own colour that thins out on past the bar's foot, with no line where it ends: nothing over a black page by night,
  /// and what lies under the bar runs on up to the top unbroken. Take it over a page of one colour, or one picture, that should read as one
  /// piece up to the status bar; give the page's colour as the bar's `scrollEdgeColor` where it isn't white or black.
  soft,
}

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
    this.style = GlassScrollEdgeStyle.hard,
  }) : _backing = false;

  // Measured on Apple's.
  /// What lies under a bar blurred all but flat and nothing more: a bottom bar's backing with less transparency.
  const GlassScrollEdge.backing({super.key})
    : dark = 0,
      shown = 0,
      color = null,
      flat = true,
      lift = false,
      style = GlassScrollEdgeStyle.hard,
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

  /// Hard or soft. A soft edge thins out over [beyond] more points past the bar's foot: the band it is given reaches that far.
  final GlassScrollEdgeStyle style;

  final bool _backing;

  /// Where the band ends under a top bar's safe area.
  static const foot = 54.0;

  // Measured on Apple's.
  /// How much further a [GlassScrollEdgeStyle.soft] edge reaches past the bar's foot, where it has thinned out to nothing.
  static const beyond = 34.0;

  @override
  Widget build(BuildContext context) {
    final edge = _Edge((
      dark: dark,
      shown: shown,
      page:
          color ??
          Color.lerp(
            const Color(0xFFFFFFFF),
            _softly ? const Color(0xFF000000) : const Color(0xFF0E0E0E),
            dark,
          )!,
      flat: flat,
      lift: lift,
      backing: _backing,
      soft: _softly,
    ));
    // On a page drawn back beneath another it stays as wide as the screen, and the page goes smaller under it.
    return _backing ? edge : KeepsPlace(child: edge);
  }

  // Soft only where the page shows through: with less transparency or more contrast every edge is all but flat.
  bool get _softly => style == GlassScrollEdgeStyle.soft && !flat && !_backing;
}

// How an edge looks: see [GlassScrollEdge]. The page is the colour of its veil.
typedef _Look = ({
  double dark,
  double shown,
  Color page,
  bool flat,
  bool lift,
  bool backing,
  bool soft,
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

  // The blur that takes what scrolls under the band as a whole: for a hard edge's veil, and under a soft one's near blur.
  static const _wide = 48.0, _softWide = 31.0;

  // It is blurred more above the last 31 points: the middle of the ease, 23 points under the safe area.
  static const _foot = 31.0;

  bool get _flatly => _look.flat || _look.backing;
  bool get _soft => _look.soft;
  double get _low =>
      _flatly ? _flat : ui.lerpDouble(_soft ? 2.2 : 2.45, 2.0, _look.dark)!;
  double get _high => _flatly
      ? _flat
      : ui.lerpDouble(_soft ? 3.95 : 4.4, _soft ? 3.65 : 4.1, _look.dark)!;

  // The bar's foot: a soft edge reaches on past it.
  double get _footAt => _rect.bottom - (_soft ? GlassScrollEdge.beyond : 0);

  // What shows is (1 - a) of what scrolls under, blurred, and a of a veil a fifth of the way from the page to the whole of it: 232 over
  // columns of black, white and grey on white, 27 on black; 251 over a grouped Form's F2F2F7, 254 over its cards, 10 over a dark one's
  // black. The whole is a wide blur laid over the near one, the page over both.
  // A soft edge's veil is the page's own colour alone, .50 of it at the top on a light page and .60 on a dark one, as measured.
  double get _cover =>
      (_soft
          ? ui.lerpDouble(.497, .597, _look.dark)!
          : ui.lerpDouble(.69, .72, _look.dark)!) *
      _look.shown;

  // How much of the page a soft edge shows as a whole where its veil is full. It thins out as the veil does.
  double get _melt => ui.lerpDouble(.62, .49, _look.dark)! * _look.shown;

  // Glass on a soft edge sees as much of that as there is behind the buttons, 32 points over the bar's foot.
  @override
  (double, double) get whole => _flatly
      ? (_wide, 0)
      : _soft
      ? (_softWide, .77 * _melt)
      : (_wide, .2 * _cover / (1 - .8 * _cover));

  Rect? get _upper => _flatly || _footAt - _rect.top <= _foot
      ? null
      : Rect.fromLTRB(_rect.left, _rect.top, _rect.right, _footAt - _foot);

  // Under a hard edge the colours are 1.25 times as far from their grey as on the page, as on iOS, where red under it by night reads 130, 2,
  // 2 and not 116, 8, 8. The grey is Rec. 709's .2126, .7152 and .0722, each taken -.25 times, and the colour's own 1.25 times.
  static const _stronger = ui.ColorFilter.matrix([
    1.19685, -.1788, -.01805, 0, 0, //
    -.05315, 1.0712, -.01805, 0, 0, //
    -.05315, -.1788, 1.23195, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  ui.ColorFilter? get tone => _flatly || _soft ? null : _stronger;

  // The stronger colours with the veil over them, as one filter that each look at the page is drawn through: no layer, and the clamp only
  // after both.
  ui.ColorFilter? get _folded {
    if (tone == null) return null;
    final v = .8 * _cover, k = 1 - v, page = _look.page;
    return ui.ColorFilter.matrix([
      k * 1.19685, k * -.1788, k * -.01805, 0, v * page.r * 255, //
      k * -.05315, k * 1.0712, k * -.01805, 0, v * page.g * 255, //
      k * -.05315, k * -.1788, k * 1.23195, 0, v * page.b * 255, //
      0, 0, 0, 1, 0,
    ]);
  }

  // Apple's soft edge as it thins out, at points from the bar's foot, as a share of its veil at the top: the same by day and by night.
  static const _thin = [
    (-72.0, 1.0),
    (-56.0, .936),
    (-44.0, .875),
    (-36.0, .811),
    (-28.0, .728),
    (-20.0, .63),
    (-12.0, .519),
    (-4.0, .4), //
    (0.0, .34),
    (4.0, .282),
    (8.0, .227),
    (12.0, .177),
    (16.0, .129),
    (20.0, .091),
    (24.0, .056),
    (28.0, .032),
    (34.0, 0.0),
  ];

  // Past the foot a soft edge's blurs give way to the page itself, from this many points over it on.
  static const _over = 8.0;

  // What the soft veil's share at each point down the band makes of [color], as a gradient's colours and stops.
  (List<Color>, List<double>) _thinning(
    Color Function(double share, double d) color,
  ) {
    final h = _rect.height, top = _rect.top - _footAt;
    final colors = <Color>[], stops = <double>[];
    for (final (i, (d, share)) in _thin.indexed) {
      if (d < top) continue;
      if (stops.isEmpty) {
        final (d0, s0) = _thin[math.max(i - 1, 0)];
        final first = d0 == d
            ? share
            : ui.lerpDouble(s0, share, (top - d0) / (d - d0))!;
        colors.add(color(first, top));
        stops.add(0);
      }
      colors.add(color(share, d));
      stops.add(((d - top) / h).clamp(0.0, 1.0));
    }
    return (colors, stops);
  }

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
      _around(_rect, 3 * (whole.$2 > 0 ? whole.$1 : _high), page);

  @override
  Rect focus(PageLayer page) => _around(_rect, 3 * _high, page);

  @override
  double shrink(PageLayer page) => 1;

  // A point more on each side, and as much as one of its pixels: between two of them it is drawn right up to the edge.
  @override
  List<PageLook> looks(PageLayer page, Rect area) {
    PageLook look(Rect r, double sigma, {bool mirrored = false}) => (
      part: _around(r, 1 + sigma / 3, page),
      sigma: sigma,
      within: null,
      mirrored: mirrored,
    );
    return [
      look(_rect, _low),
      if (_upper case final upper?) look(upper, _high),
      if (whole.$2 > 0) look(_rect, whole.$1, mirrored: true),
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
    final (:dark, :shown, page: color, :flat, :lift, :backing, soft: _) = _look;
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
    } else if (_soft) {
      final (colors, stops) = _thinning(
        (share, _) => color.withValues(alpha: _cover * share),
      );
      paint.shader = ui.Gradient.linear(
        to.topCenter,
        to.bottomCenter,
        colors,
        stops,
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
        back = Matrix4.tryInvert(turn),
        folded = back == null ? null : _folded;
    Paint paint() => Paint()..colorFilter = folded;
    if (back != null) {
      if (_soft) c.saveLayer(_rect, Paint());
      final upper = _upper;
      c
        ..save()
        ..transform(back.storage);
      shot.look(0).draw(c, paint());
      if (upper != null) {
        c
          ..save()
          ..clipRect(
            MatrixUtils.transformRect(turn, upper),
            doAntiAlias: false,
          );
        shot.look(1).draw(c, paint());
        c.restore();
      }
      final wide = whole.$2 > 0 ? shot.look(upper == null ? 1 : 2) : null;
      if (wide != null && !_soft) {
        wide.draw(c, paint()..color = Color.fromRGBO(0, 0, 0, whole.$2));
      }
      c.restore();
      if (_soft) {
        if (wide != null) {
          // The near blur is as thin as the wide one under it is strong.
          const room = GlassScrollEdge.beyond + _over;
          final (colors, stops) = _thinning(
            (share, d) => Color.fromRGBO(
              0,
              0,
              0,
              1 -
                  _melt *
                      share /
                      ((GlassScrollEdge.beyond - d) / room).clamp(.1, 1.0),
            ),
          );
          c
            ..drawRect(
              _rect,
              Paint()
                ..blendMode = BlendMode.dstIn
                ..shader = ui.Gradient.linear(
                  _rect.topCenter,
                  _rect.bottomCenter,
                  colors,
                  stops,
                ),
            )
            ..save()
            ..transform(back.storage);
          wide.draw(c, paint()..blendMode = BlendMode.dstOver);
          c.restore();
        }
        c
          ..drawRect(
            _rect,
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = ui.Gradient.linear(
                Offset(0, _footAt - _over),
                Offset(0, _rect.bottom),
                const [Color(0xFF000000), Color(0x00000000)],
              ),
          )
          ..restore();
      }
    }
    if (folded == null) _veil(c, _rect);
    return rec.endRecording();
  }

  void _behind(ui.SceneBuilder builder) {
    final rec = ui.PictureRecorder();
    _veil(Canvas(rec), _rect);
    final sigma = math.max(_low, _high),
        blur = ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.mirror,
        ),
        tone = this.tone;
    _begun = [
      // A soft edge's blur ends at the bar's foot; its veil goes on.
      builder.pushClipRect(
        _soft
            ? Rect.fromLTRB(_rect.left, _rect.top, _rect.right, _footAt)
            : _rect,
        clipBehavior: Clip.hardEdge,
      ),
      builder.pushBackdropFilter(
        tone == null ? blur : ui.ImageFilter.compose(outer: tone, inner: blur),
      ),
    ];
    final veil = _picture = rec.endRecording();
    if (_soft) {
      builder
        ..pop()
        ..pop()
        ..addPicture(Offset.zero, veil);
    } else {
      builder
        ..addPicture(Offset.zero, veil)
        ..pop()
        ..pop();
    }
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
