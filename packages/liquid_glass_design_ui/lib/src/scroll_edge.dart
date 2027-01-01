import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';

import 'page.dart';
import 'page_beneath.dart';
import 'programs.dart';
import 'slab.dart' show wayUp;
import 'strips.dart' show PageLook;
import 'stuck_heads.dart' show BarHeads, BarHeadsScope;
import 'ramp.dart';

/// How what scrolls under a bar at the top is veiled, as iOS's `scrollEdgeEffectStyle`.
enum GlassScrollEdgeStyle {
  /// An even veil over the band down to the bar's foot, where it stops, with the colours under it a little stronger: what an iPhone shows by
  /// itself under a navigation bar, over a list, a grouped list or a photograph, light or dark.
  hard,

  /// A veil of the page's own colour that thins out on past the bar's foot, with no line where it ends: nothing over a black page in the dark,
  /// and what lies under the bar runs on up to the top unbroken. Take it over a page of one colour, or one picture, that should read as one
  /// piece up to the status bar; give the page's colour as the bar's `scrollEdgeColor` where the bar
  /// can't tell it. An iPhone shows it by itself under a bar with a search that stays.
  soft,
}

// Measured on an iPhone 16e (iOS 27.2): columns of black, white, grey and a 12-point grating that scroll under a navigation bar, against the
// same with the effect hidden; the page white, F2F2F7, red, black and 1C1C1E. Apple's bottom toolbar and tab bar over rows: none.
/// What scrolls under a bar, blurred and veiled so that the bar's words and buttons stand clear of it, as on iOS. Every bar that has one
/// uses this one.
///
/// An even veil of the page's colour lets half of what scrolls under show through on a light page and .4 of it on a dark one. That is blurred by
/// 4.4 points near the top (4.1 dark) and by 2 over the last 31, and .64 of it (.52) by 31 points: colours spread to the sides of the band, and
/// words melt away. The band ends 54 points under the safe area, 10 under the bar's glass, and stops there with a line. Apple's bottom toolbar
/// and tab bar have none over rows; with less transparency they lie on [GlassScrollEdge.backing].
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
  }) : _backing = false,
       ground = null,
       alone = false,
       _field = false;

  /// The edge under a bar with a search field at its foot. A soft one is whole down to the field and thins out behind it: the band ends [past]
  /// points under the field. It takes its colour from [ground] where it is given no [color]. Where nobody has asked for its [style] ([alone]) it is
  /// a hard one as long as a list's header stands still under the bar. Not exported.
  @internal
  const GlassScrollEdge.field({
    super.key,
    required this.dark,
    required this.shown,
    required this.color,
    required this.ground,
    required this.flat,
    required this.lift,
    required this.style,
    required this.alone,
    bool field = true,
  }) : _backing = false,
       _field = field;

  // Measured on Apple's.
  /// What lies under a bar blurred all but flat and nothing more: a bottom bar's backing with less transparency.
  const GlassScrollEdge.backing({super.key})
    : dark = 0,
      shown = 0,
      color = null,
      flat = true,
      lift = false,
      style = GlassScrollEdgeStyle.hard,
      ground = null,
      alone = false,
      _field = false,
      _backing = true;

  /// How dark the bar's words are, from 0 to 1, as they change over.
  final double dark;

  /// How far the edge has come in, from 0 to 1: it comes as something goes under the bar.
  final double shown;

  /// The colour what scrolls under the bar fades to. When null, a hard edge's is white on a light page and near black (0E0E0E) on a dark one,
  /// as on iOS, where a grouped list's grey turns all but white under it too. A soft edge's is white and black then; the one a
  /// [GlassNavigationBar] draws in a [GlassBarRoom] takes the colour the page is filled with.
  final Color? color;

  /// What a soft edge without a [color] finds under it, asked for in each frame: the page's own colour, or null where nobody knows it. Not
  /// exported.
  @internal
  final Color? Function()? ground;

  /// With less transparency or more contrast: what is under the bar blurred all but flat (its detail at .04 to .15 of the page's).
  final bool flat;

  // Measured on Apple's.
  /// With more contrast alone: lifted by about 8 levels (37 where the photo is 29; with less transparency 29).
  final bool lift;

  /// Hard or soft. A soft edge thins out over [beyond] more points past the bar's foot: the band it is given reaches that far.
  final GlassScrollEdgeStyle style;

  /// Whether a bar took its [style] by itself. Not exported.
  @internal
  final bool alone;

  final bool _backing, _field;

  /// How far past a search field at the bar's foot a soft edge ends. Not exported.
  // Measured on Apple's.
  @internal
  static const past = 8.0;

  /// Where the band ends under a top bar's safe area.
  static const foot = 54.0;

  // Measured on Apple's.
  /// How much further a [GlassScrollEdgeStyle.soft] edge reaches past the bar's foot, where it has thinned out to nothing.
  static const beyond = 34.0;

  /// Over how many points that go under the bar it comes in. Not exported.
  @internal
  static const comesIn = 6.0;

  @override
  Widget build(BuildContext context) {
    _Look look({required bool soft}) => (
      dark: dark,
      shown: shown,
      page:
          color ??
          Color.lerp(
            const Color(0xFFFFFFFF),
            soft ? const Color(0xFF000000) : const Color(0xFF0E0E0E),
            dark,
          )!,
      flat: flat,
      lift: lift,
      backing: _backing,
      soft: soft,
      field: _field && soft,
    );
    final edge = _Edge(
      look(soft: _softly),
      round: alone && _softly ? look(soft: false) : null,
      ground: _softly && color == null ? ground : null,
      heads: _backing ? null : BarHeadsScope.of(context),
    );
    // On a page drawn back beneath another it stays as wide as the screen, and the page goes smaller under it.
    return _backing ? edge : KeepsPlace(child: edge);
  }

  // Soft only where the page shows through: with less transparency or more contrast every edge is all but flat.
  bool get _softly => style == GlassScrollEdgeStyle.soft && !flat && !_backing;
}

/// Tells the bars in [child] to blur nothing under them, with less transparency either: over a picture on a plain page they would smear it over
/// the page. Not exported.
class NoScrollEdge extends InheritedWidget {
  /// Creates it.
  const NoScrollEdge({super.key, required super.child});

  /// Whether bars at [context] have none.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NoScrollEdge>() != null;

  @override
  bool updateShouldNotify(NoScrollEdge old) => false;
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
  bool field,
});

class _Edge extends LeafRenderObjectWidget {
  const _Edge(this.look, {this.round, this.ground, this.heads});

  final _Look look;

  // How it looks round a list's header that stands still under the bar, where that is another way.
  final _Look? round;
  final Color? Function()? ground;
  final BarHeads? heads;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdge(look, round, ground, heads);

  @override
  void updateRenderObject(BuildContext context, _RenderEdge renderObject) =>
      renderObject
        ..look = look
        ..round = round
        ..ground = ground
        ..heads = heads;
}

class _RenderEdge extends RenderBox {
  _RenderEdge(this._look, this._round, this._ground, this._heads);

  _Look? _round;
  set round(_Look? value) {
    if (value == _round) return;
    _round = value;
    markNeedsPaint();
  }

  Color? Function()? _ground;
  set ground(Color? Function()? value) {
    if (value == _ground) return;
    _ground = value;
    markNeedsPaint();
  }

  BarHeads? _heads;
  set heads(BarHeads? value) {
    if (value == _heads) return;
    _heads = value;
    markNeedsPaint();
  }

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
      .._band = offset & size
      .._ground = _ground
      .._heads = _heads
      .._round = _round
      .._given = _look;
    context.addLayer(edge);
  }
}

// The page under it, blurred, with the veil over that. Glass on it is drawn with the same pictures of the page.
class _EdgeLayer extends PaneLayer implements SoftEdge {
  // Where its box is, and where it is drawn: as far down as a list's head reaches that stands still under the bar.
  Rect _band = Rect.zero, _rect = Rect.zero;
  BarHeads? _heads;
  late _Look _given, _look;
  _Look? _round;
  Color? Function()? _ground;

  // The page's colour may change while nothing of the edge does.
  void _find() {
    final page = _ground?.call();
    _look = page == null
        ? _given
        : (
            dark: _given.dark,
            shown: _given.shown,
            page: page,
            flat: _given.flat,
            lift: _given.lift,
            backing: _given.backing,
            soft: _given.soft,
            field: _given.field,
          );
  }

  // How far it has come in: under a bar that has gone, for a list's head alone.
  double _shown = 0;

  // Nothing is there to see; an edge that is all but flat blurs what lies there at rest too.
  bool get _clear => _shown == 0 && !_flatly;

  // Asked for in each frame once everything is painted.
  void _fit() {
    final heads = _heads?.footIn(this), foot = heads?.$1;
    // Measured on Apple's (iOS 27.2): round a header it ends with a line, under a search that stays too.
    if (_round case final round? when foot != null) {
      _look = round;
    } else {
      _find();
    }
    final beyond = _look.soft ? GlassScrollEdge.beyond : 0.0;
    _rect = foot == null || foot + beyond <= _band.bottom
        ? _band
        : Rect.fromLTRB(_band.left, _band.top, _band.right, foot + beyond);
    _shown = math.max(_look.shown, heads?.$2 ?? 0);
  }

  ui.Picture? _picture;
  Object? _drawn;

  // What it began in the last frame where it had no picture.
  List<ui.EngineLayer> _begun = const [];

  // The blur that leaves what is under it all but flat.
  static const _flat = 10.0;

  // The wide blur, which spreads colours over the band.
  static const _wide = 31.0;

  // It is blurred more above the last 31 points: the middle of the ease, 23 points under the safe area.
  static const _foot = 31.0;

  bool get _flatly => _look.flat || _look.backing;
  bool get _soft => _look.soft;
  double get _low =>
      _flatly ? _flat : ui.lerpDouble(_soft ? 2.2 : 2.0, 2.0, _look.dark)!;
  double get _high => _flatly
      ? _flat
      : ui.lerpDouble(_soft ? 3.95 : 4.4, _soft ? 3.65 : 4.1, _look.dark)!;

  // The bar's foot: a soft edge reaches on past it.
  double get _footAt => _rect.bottom - (_soft ? GlassScrollEdge.beyond : 0);

  // How much of the veil's colour, which is the page's, lies over what scrolls under: all over a hard edge's band, at the top of a soft one's.
  double get _cover =>
      (_soft
          ? ui.lerpDouble(.497, .597, _look.dark)!
          : ui.lerpDouble(.5, .602, _look.dark)!) *
      _shown;

  // A hard edge on a light page is lighter than that by this much of the page's colour: 136 over black, where the veil alone makes 128.
  double get _light => ui.lerpDouble(.034, 0, _look.dark)! * _shown;

  // How much of the page a soft edge shows as a whole where its veil is full. It thins out as the veil does.
  double get _melt => ui.lerpDouble(.62, .49, _look.dark)! * _shown;

  // Glass on a soft edge sees as much of that as there is behind the buttons, 32 points over the bar's foot. A hard edge's sees nothing that
  // lies outside the band.
  @override
  (double, double, Rect?) wholeOn(PageLayer page) => _flatly
      ? (_wide, 0, null)
      : _soft
      ? (_wide, .77 * _melt, null)
      : (_wide, ui.lerpDouble(.64, .52, _look.dark)! * _shown, box(page));

  Rect? get _upper => _flatly || _footAt - _rect.top <= _foot
      ? null
      : Rect.fromLTRB(_rect.left, _rect.top, _rect.right, _footAt - _foot);

  // The part that is blurred less, or all of it alike.
  Rect get _lower => Rect.fromLTRB(
    _rect.left,
    _upper?.bottom ?? _rect.top,
    _rect.right,
    _rect.bottom,
  );

  // Under a hard edge the colours are 1.25 times as far from their grey as on the page, as on iOS, where red under it in the dark reads 130, 2,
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
    final v = _cover + _light, k = 1 - _cover, page = _look.page;
    return ui.ColorFilter.matrix([
      k * 1.19685, k * -.1788, k * -.01805, 0, v * page.r * 255, //
      k * -.05315, k * 1.0712, k * -.01805, 0, v * page.g * 255, //
      k * -.05315, k * -.1788, k * 1.23195, 0, v * page.b * 255, //
      0, 0, 0, 1, 0,
    ]);
  }

  // Apple's soft edge as it thins out, at points from the bar's foot, as a share of its veil at the top: the same in light and dark mode.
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

  // The same under a search field at the bar's foot: whole down to the field, and gone 8 points under it.
  static const _thinBehindField = [
    (-28.0, 1.0),
    (-18.0, .985),
    (-10.0, .942),
    (-2.0, .806),
    (6.0, .583),
    (14.0, .342),
    (22.0, .133),
    (30.0, .02),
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
    final thin = _look.field ? _thinBehindField : _thin;
    for (final (i, (d, share)) in thin.indexed) {
      if (d < top) continue;
      if (stops.isEmpty) {
        final (d0, s0) = thin[math.max(i - 1, 0)];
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
  Iterable<Pane> panes(PageLayer page) {
    _fit();
    return GlassPrograms.ready && !_clear ? [this] : const [];
  }

  @override
  Iterable<GlassProgram> get programs => const [.blur];

  Matrix4 _turn(PageLayer page, [MovingPageLayer? ground]) =>
      Matrix4.diagonal3Values(page.dpr, page.dpr, 1)
        ..multiply(wayUp(this, ground ?? page.ground));

  Rect _around(Rect r, double margin, PageLayer page) =>
      MatrixUtils.transformRect(_turn(page), r.inflate(margin));

  @override
  Rect box(PageLayer page) => _around(_rect, 0, page);

  @override
  Rect sight(PageLayer page) {
    final (wide, share, within) = wholeOn(page);
    return _around(
      _rect,
      3 * (share > 0 && within == null ? wide : _high),
      page,
    );
  }

  @override
  Rect focus(PageLayer page) => _around(_rect, 3 * _high, page);

  @override
  double shrink(PageLayer page) => 1;

  // A point more on each side, and as much as one of its pixels: between two of them it is drawn right up to the edge.
  @override
  List<PageLook> looks(PageLayer page, Rect area) {
    PageLook look(
      Rect r,
      double sigma, {
      bool mirrored = false,
      Rect? within,
    }) => (
      part: _around(r, 1 + sigma / 3, page),
      sigma: sigma,
      within: within,
      mirrored: mirrored,
    );
    final (wide, share, within) = wholeOn(page);
    return [
      look(_lower, _low),
      if (_upper case final upper?) look(upper, _high),
      if (share > 0) look(_rect, wide, mirrored: true, within: within),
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
    final (
      :dark,
      :shown,
      page: color,
      :flat,
      :lift,
      :backing,
      soft: _,
      field: _,
    ) = _look;
    if (backing) return;
    final paint = Paint();
    if (flat) {
      // With less transparency or more contrast, as measured: all but flat under a veil from .9 to .82.
      paint.shader = Ramp.linear(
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
      paint.shader = Ramp.linear(to.topCenter, to.bottomCenter, colors, stops);
    } else {
      paint.color = color.withValues(alpha: _cover);
    }
    c.drawRect(to, paint);
    if (!flat && !_soft && _light > 0) {
      c.drawRect(
        to,
        Paint()
          ..color = color.withValues(alpha: _light)
          ..blendMode = BlendMode.plus,
      );
    }
    if (lift) c.drawRect(to, Paint()..color = const Color(0x09FFFFFF));
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    for (final l in _begun) {
      l.dispose();
    }
    _begun = const [];
    _fit();
    if (_clear) return _drop();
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
        shot = builder.shot(this),
        turn = _turn(page, shot.of),
        now = (shot, _look, _rect, _shown, turn);
    if (_picture == null || now != _drawn) {
      _drop();
      _drawn = now;
      _picture = _draw(shot, page, turn);
    }
    builder.edge(_rect, _picture!);
  }

  // The line that a hard edge ends with: the last row of the screen's pixels in it, a tenth black, on a dark page a tenth white.
  void _line(Canvas c, double dpr) {
    if (_flatly || _soft) return;
    c.drawRect(
      Rect.fromLTRB(
        _rect.left,
        _rect.bottom - 1 / dpr,
        _rect.right,
        _rect.bottom,
      ),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF000000),
          const Color(0xFFFFFFFF),
          _look.dark,
        )!.withValues(alpha: .1 * _shown),
    );
  }

  ui.Picture _draw(PageShot shot, PageLayer page, Matrix4 turn) {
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
      for (final (i, part) in [_lower, ?upper].indexed) {
        c
          ..save()
          ..clipRect(MatrixUtils.transformRect(turn, part), doAntiAlias: false);
        shot.look(i).draw(c, paint());
        c.restore();
      }
      final (_, share, _) = wholeOn(page);
      final wide = share > 0 ? shot.look(upper == null ? 1 : 2) : null;
      if (wide != null && !_soft) {
        wide.draw(c, paint()..color = Color.fromRGBO(0, 0, 0, share));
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
                ..shader = Ramp.linear(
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
              ..shader = Ramp.linear(
                Offset(0, _footAt - _over),
                Offset(0, _rect.bottom),
                const [Color(0xFF000000), Color(0x00000000)],
              ),
          )
          ..restore();
      }
    }
    if (folded == null) _veil(c, _rect);
    _line(c, page.dpr);
    return rec.endRecording();
  }

  void _behind(ui.SceneBuilder builder) {
    final rec = ui.PictureRecorder(), over = Canvas(rec);
    _veil(over, _rect);
    if (builder is PageRecorder) _line(over, builder.page.dpr);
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
