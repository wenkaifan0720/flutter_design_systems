import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'programs.dart';
import 'soft.dart';
import 'strips.dart';

/// One thing the page drew: how to draw it again, and what makes it the same thing next frame.
class _Op {
  _Op(
    this.draw,
    this.key, {
    required this.glass,
    this.kind = drawn,
    this.reach,
    this.box,
    this.space,
    this.filters = false,
    this.plain,
  });

  /// Draws it into [b]; gives back the layer it begins, if it begins one.
  final Object? Function(ui.SceneBuilder b) draw;
  final List<Object?> key;

  /// Whether it belongs to a glass: only glass lying on that one sees it.
  final bool glass;

  /// Whether it draws, or begins or ends a layer around what is drawn.
  final int kind;
  static const drawn = 0, begins = 1, ends = 2;

  /// How far on the page what it draws can reach, or what is in the layer it begins where that is a clip, in device pixels; null where that
  /// isn't known.
  final ui.Rect? reach;

  /// Whether the layer it begins shows what lies under it, filtered.
  final bool filters;

  /// What [reach] comes from: where it draws in the points of its layer, and that layer's way to the page.
  final ui.Rect? box;
  final Matrix4? space;

  /// For a layer that changes how what is in it looks, as an opacity: begins one that only moves it as that does.
  final Object? Function(ui.SceneBuilder b)? plain;
}

/// What a layer drew when it was last drawn, for a frame that keeps it as it is: some of the [ops] of the frame it was drawn in.
class _Kept {
  _Kept(this.ops, this.from, this.to, this.matrix, this.drawn);

  final List<_Op> ops;
  final int from, to;

  /// The way from the points of the layer around it to the page's, then.
  final Matrix4 matrix;

  /// Where it drew, in the points of the layer around it; null where that isn't known.
  final ui.Rect? drawn;
}

/// A layer being drawn: how it moves what is in it on the page, and where that lies so far in the layer around it.
class _Space {
  _Space(
    this.matrix, {
    this.move,
    this.spread = false,
    this.mixed = false,
    this.layer,
    this.from = 0,
  });

  /// From its points to the page's.
  final Matrix4 matrix;

  /// From its points to those of the layer around it.
  final Matrix4? move;

  /// Whether a filter may spread what is drawn in it beyond where it is drawn.
  final bool spread;

  /// Whether what is drawn in it goes through something first that changes how it looks, such as an opacity.
  final bool mixed;

  final ui.EngineLayer? layer;

  /// Which of the recorder's ops begins it.
  final int from;

  // Where what is drawn in it so far lies, in its own points; unknown once something of unknown size is drawn.
  ui.Rect? _drawn;
  bool _unknown = false;

  void add(ui.Rect? r) {
    if (r == null) {
      _unknown = true;
    } else {
      _drawn = _drawn?.expandToInclude(r) ?? r;
    }
  }

  /// Where it drew, in the points of the layer around it; null where that isn't known.
  ui.Rect? get drawn => _unknown || spread || _drawn == null
      ? null
      : (move == null ? _drawn : MatrixUtils.transformRect(move!, _drawn!));
}

/// Glass on a [PageLayer] that is drawn in one piece.
abstract interface class Pane {
  /// The shaders it is drawn with.
  Iterable<GlassProgram> get programs;

  /// Where its outline lies on the page, in device pixels.
  ui.Rect box(PageLayer page);

  /// How much of the page its look depends on, in device pixels.
  ui.Rect sight(PageLayer page);

  /// The part of that where it shows fine detail.
  ui.Rect focus(PageLayer page);

  /// How it looks at the page, of which it is given [area].
  List<PageLook> looks(PageLayer page, ui.Rect area);

  /// How many times smaller the page may be drawn where it looks at it as it is.
  double shrink(PageLayer page);
}

/// A [Pane] that sees the layers it lies in as they paint, before a fade or a colour filter around it changes them: what it draws from the page
/// goes through those once more, with the rest of the layer. It takes its pictures of the page alone.
abstract interface class SeesUnfaded implements Pane {}

/// The chosen place of a control and the words on it, while they lie flat on a [Pane] that draws them along with itself.
abstract interface class PaneMark {
  /// What bar.frag takes for it, and a picture of the words, for a pane whose device pixels lie on [page] as [to] says: two axes and an origin.
  (List<double>, ui.Image) onGlass(PageLayer page, List<double> to);

  /// Where it lies on the page, in device pixels.
  ui.Rect box(PageLayer page);

  /// How far what shows through the mark is blurred, in points.
  double get blur;
}

/// A part of the page under a bar that is shown blurred and under a veil. The glass on it sees it so, too.
abstract interface class SoftEdge implements Pane {
  /// How far it blurs the page where [box] is, in points.
  double blurAt(ui.Rect box, PageLayer page);

  /// The widest blur it takes, in points, how much of that lies over the others, and the only part of [page] that is seen in it, if not all.
  (double, double, ui.Rect?) wholeOn(PageLayer page);

  /// Draws its veil on [c], whose units are the device pixels of [page].
  void veil(ui.Canvas c, PageLayer page);

  /// What it does to the colours of what lies under it, if anything.
  ui.ColorFilter? get tone;
}

/// A layer that draws glass.
abstract class PaneLayer extends ContainerLayer with OneFrame {
  /// Every glass it draws now, in the order they are painted.
  Iterable<Pane> panes(PageLayer page);

  /// Whether nothing in it is seen as the page's by glass that comes after it.
  bool get apart => true;
}

/// What lies beside glass or on it, but isn't in it. Unless it has glass of its own, only glass that lies over it sees it, and the glass after it
/// can share the pictures of the glass before.
class BesideLayer extends ContainerLayer {
  /// Where it lies, in the points of the layer around it.
  ui.Rect rect = ui.Rect.zero;

  @override
  bool get alwaysNeedsAddToScene => true;

  /// Whether there is glass in [layer].
  static bool carriesGlass(ContainerLayer layer) {
    for (var c = layer.firstChild; c != null; c = c.nextSibling) {
      if (c is PaneLayer && c.apart || c is ContainerLayer && carriesGlass(c)) {
        return true;
      }
    }
    return false;
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (builder is! PageRecorder || carriesGlass(this)) {
      return addChildrenToScene(builder);
    }
    builder.glass(
      builder._box(rect, builder._spaces.last.matrix),
      () => addChildrenToScene(builder),
    );
  }
}

/// A page that a navigator moves about as a whole, over what lies beneath it. Its soft edges are then drawn once and go along with it.
class MovingPageLayer extends OffsetLayer {
  /// The page's size in points.
  ui.Size size = ui.Size.zero;

  /// How far it is from its place now, or null while it rests there.
  ui.Offset? Function() away = _atRest;
  static ui.Offset? _atRest() => null;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (builder is! PageRecorder) return super.addToScene(builder);
    engineLayer = builder.pushOffset(
      offset.dx,
      offset.dy,
      oldLayer: engineLayer as ui.OffsetEngineLayer?,
    );
    builder._moving(this, () => addChildrenToScene(builder));
    builder.pop();
  }
}

/// What glass sees of a page: all that its look depends on, and the part seen in fine detail.
class _Part {
  _Part(this.area, this.focus);
  final ui.Rect area, focus;

  // Whether [a] lies in [b].
  static bool _in(ui.Rect a, ui.Rect b) =>
      a.left >= b.left &&
      a.top >= b.top &&
      a.right <= b.right &&
      a.bottom <= b.bottom;
  bool covers(_Part o) => _in(o.area, area) && _in(o.focus, focus);

  // Whether any of the page is in it: glass off the page, or on a strip of no thickness at its edge, sees none.
  bool get seen => !area.isEmpty && !focus.isEmpty;

  // Where it is seen in fine detail is captured by itself if that is much less.
  bool get split => area.width * area.height > 2 * focus.width * focus.height;
}

/// The page as a glass sees it.
class PageShot {
  PageShot._(
    this._pane,
    this._plan,
    this._strips,
    this._looks,
    this._spots,
    this.of,
  ) {
    _strips.hold();
    _looks?.hold();
  }

  final Pane _pane;
  final _Plan _plan;
  final Strips _strips;
  final Looks? _looks;

  /// The moving page that it shows, in whose device pixels all of it is told then, or null where it is what lies on the screen.
  final MovingPageLayer? of;
  final List<Spot> _spots;

  // What was painted there when it was last used, and how much in all.
  List<List<Object?>> _keys = const [];
  int _painted = -1;

  // How much of the page, and how many glasses, had been painted when it was taken.
  (int, int) _from = (0, 0);

  /// Whether the glass painted so far is part of it.
  bool get withGlass => _plan.withGlass;

  /// The part of the page it depends on, in device pixels.
  ui.Rect get area => _plan.need.area;

  /// The glass's [i]th look at the page: a picture and where in it that is.
  Spot look(int i) => _spots[i];

  /// The same for a shader: the way there from the page's device pixels, and what can be read; see [Spot.map].
  List<double> map(int i) => _spots[i].map(_plan.looks[i].within);

  /// Lets go of the pictures.
  void dispose() {
    _strips.release();
    _looks?.release();
  }
}

// A soft edge over the looks of the glass on it: the whole of what lies under it, taken from its own strip, and its veil.
class _Cover implements PageCover {
  _Cover(this.edge, this.page, this.strip);

  final SoftEdge edge;
  final PageLayer page;
  final Spot strip;

  @override
  (double, Spot, ui.Rect?)? get whole {
    final (sigma, share, within) = edge.wholeOn(page);
    return share > 0 ? (sigma, strip, within) : null;
  }

  @override
  void draw(ui.Canvas c, ui.Rect to, void Function(double alpha) blurred) {
    final (_, share, _) = edge.wholeOn(page);
    c.clipRect(edge.box(page), doAntiAlias: false);
    if (share > 0) blurred(share);
  }

  @override
  void veil(ui.Canvas c, ui.Rect to) {
    c.clipRect(edge.box(page), doAntiAlias: false);
    edge.veil(c, page);
  }

  // Glass whose look lies mostly under the edge sees its colours as the edge shows them.
  @override
  ui.ColorFilter? toneFor(ui.Rect to) =>
      edge.box(page).contains(to.center) ? edge.tone : null;
}

/// Whether the engine makes a picture on its way to an image.
@visibleForTesting
var webCaptures = kIsWeb;

/// [scene] drawn into a picture of [w] by [h] pixels.
///
/// On the web the engine first draws the scene into a [ui.Picture] of its own and never frees it, and that picture keeps every picture
/// and image it drew, so each capture would hold a whole page until the tab runs out of memory. Here that picture is caught as it is
/// made, through the hook every picture reports to, and freed once the image is drawn. Whoever listened to the hook before still hears.
ui.Image sceneImage(ui.Scene scene, int w, int h) {
  if (!webCaptures) return scene.toImageSync(w, h);
  final made = <ui.Picture>[], told = ui.Picture.onCreate;
  ui.Picture.onCreate = (p) {
    made.add(p);
    told?.call(p);
  };
  try {
    return scene.toImageSync(w, h);
  } finally {
    ui.Picture.onCreate = told;
    for (final p in made) {
      p.dispose();
    }
  }
}

/// A layer that makes something anew each time it is drawn, and doesn't keep it as Flutter's layers keep their engine layers.
///
/// On the web an engine layer keeps the pictures in it until it is freed. Where nobody frees it the browser does, whenever it comes to it, and with
/// Flutter 3.50 never: each frame of a page that scrolls would stay in memory.
mixin OneFrame on Layer {
  // What it made for the last capture, and where that was drawn.
  final _captured = <VoidCallback>[];
  WeakReference<Object>? _capture;

  /// Begins [layer] in [builder], and frees it once the next frame is drawn: until then this one can still be on its way to the screen.
  void forOneFrame(ui.SceneBuilder builder, ui.EngineLayer layer) {
    final frames = SchedulerBinding.instance;
    onceDrawn(
      builder,
      layer.dispose,
      inFrame: () => frames.addPostFrameCallback((_) => layer.dispose()),
    );
  }

  /// Calls [free] once the frame that [builder] draws is done, or [inFrame] instead.
  ///
  /// What is captured between frames, as an app does to share a picture of its page, has no frame. It is freed as this layer is next drawn, or
  /// goes: just as Flutter's layers do with theirs.
  void onceDrawn(
    ui.SceneBuilder builder,
    VoidCallback free, {
    VoidCallback? inFrame,
  }) {
    final frames = SchedulerBinding.instance;
    // It may be drawn more than once for the same: again for glass that sees it.
    final to = builder is PageRecorder ? builder.page._drawing : builder;
    if (!identical(_capture?.target, to)) {
      _letGo();
      _capture = WeakReference(to);
    }
    frames.schedulerPhase == SchedulerPhase.persistentCallbacks
        ? frames.addPostFrameCallback((_) => (inFrame ?? free)())
        : _captured.add(free);
  }

  void _letGo() {
    for (final free in _captured) {
      free();
    }
    _captured.clear();
  }

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }
}

/// A picture of something on a glass that the glass itself bends. It is only made anew when that has changed.
class Photo {
  ui.Image? _image;
  List<List<Object?>> _keys = const [];
  ui.Rect _area = ui.Rect.zero;
  double _scale = 0;

  /// [area] of what [draw] draws, with [scale] pixels per point.
  ui.Image take(
    PageLayer page,
    ui.Rect area,
    double scale,
    void Function(ui.SceneBuilder b) draw,
  ) {
    final b = ui.SceneBuilder(),
        top = b.pushTransform(
          (Matrix4.diagonal3Values(scale, scale, 1)
                ..setTranslationRaw(-area.left * scale, -area.top * scale, 0))
              .storage,
        );
    final r = PageRecorder._(b, page, const [], const []);
    draw(r);
    b.pop();
    final scene = b.build(), keys = [for (final o in r._ops) o.key];
    var same =
        _image != null &&
        area == _area &&
        scale == _scale &&
        keys.length == _keys.length;
    for (var i = 0; same && i < keys.length; i++) {
      same = listEquals(keys[i], _keys[i]);
    }
    if (!same) {
      _image?.dispose();
      _image = sceneImage(
        scene,
        (area.width * scale).ceil(),
        (area.height * scale).ceil(),
      );
      _keys = keys;
      _area = area;
      _scale = scale;
    }
    scene.dispose();
    // As in a capture: the layer begun here frees the pictures in it.
    top.dispose();
    return _image!;
  }

  /// Frees it.
  void dispose() {
    _image?.dispose();
    _image = null;
  }
}

/// Paints its child and lets every glass inside see what the page painted before it, in the same frame.
class PageLayer extends ContainerLayer {
  /// The page's size in points.
  ui.Size size = ui.Size.zero;

  /// Device pixels per point.
  double dpr = 1;

  /// How tinted its glass is (see GlassScope.tintAmount), or null where its scope leaves that to the page around it.
  double? ownAmount;

  /// How tinted its glass is: [ownAmount], else as the page around it has it, else 0.
  double get amount {
    if (ownAmount case final own?) return own;
    for (var l = parent; l != null; l = l.parent) {
      if (l is PageLayer) return l.amount;
    }
    return 0;
  }

  List<PageShot> _shots = [];

  // The moving page that glass is told its place on now, instead of on this one.
  MovingPageLayer? _on;

  T _as<T>(MovingPageLayer? page, T Function() f) {
    final was = _on;
    _on = page;
    final it = f();
    _on = was;
    return it;
  }

  /// The layer on which glass tells where it lies.
  ContainerLayer get ground => _on ?? this;

  // In whole pixels; a hair less than one more doesn't count.
  ui.Rect get _bounds {
    final size = _on?.size ?? this.size;
    return ui.Rect.fromLTWH(
      0,
      0,
      (size.width * dpr - .001).ceilToDouble(),
      (size.height * dpr - .001).ceilToDouble(),
    );
  }

  // Where each picture of this frame was painted, in the points of its layer.
  Expando<ui.Rect> _canvas = Expando();

  // What each layer drew the last time it was drawn, so that it can be kept as it is.
  final _kept = Expando<_Kept>();

  /// How far, in points, a picture may draw outside the bounds it was painted in, as a shadow does, and still be seen to.
  static const _overflow = 48.0;

  /// How many times a page was captured; for tests and frame counts.
  @visibleForTesting
  static int captures = 0;

  /// The parts of the page that are captured now, in device pixels.
  @visibleForTesting
  Iterable<ui.Rect> get captured => _shots.map((s) => s.area);

  // What it is drawn for now: a frame or a capture.
  Object _drawing = Object();

  @override
  void addToScene(ui.SceneBuilder builder) {
    _drawing = builder is PageRecorder ? builder.page._drawing : Object();
    final recorder = PageRecorder._(builder, this, _shots, _arranged());
    addChildrenToScene(recorder);
    final used = recorder._used;
    for (final s in [..._shots, ...recorder._ready.values]) {
      if (!used.contains(s)) s.dispose();
    }
    _shots = used;
  }

  /// The shaders all glass on it is drawn with.
  Set<GlassProgram> get programs => {
    for (final (pane, _) in _arranged()) ...pane.programs,
  };

  // Where glass has to lie for [pane] to see it: under it, and under a soft edge as far around as that blurs.
  ui.Rect _over(Pane pane) =>
      pane is SoftEdge ? pane.focus(this) : pane.box(this);

  /// All glass, in the order it is painted, and how much the page has painted outside its glass before each.
  List<(Pane, int)> _arranged() {
    final panes = <(Pane, int)>[];
    var painted = 0, glass = 0;
    _canvas = Expando();
    void visit(ContainerLayer l) {
      // What an app took a picture of was drawn for that by itself. It is drawn again now, so that glass knows all that is in it.
      if (l.engineLayer case final drawn?
          when _kept[drawn] == null && !l.alwaysNeedsAddToScene) {
        l.markNeedsAddToScene();
      }
      final apart =
          l is PaneLayer && l.apart ||
          l is BesideLayer && !BesideLayer.carriesGlass(l);
      if (apart) glass++;
      if (l is PaneLayer) {
        for (final pane in l.panes(this)) {
          if (pane.box(this).overlaps(_bounds) && _need(pane).seen) {
            panes.add((pane, painted));
          }
        }
      }
      for (var c = l.firstChild; c != null; c = c.nextSibling) {
        if (c is ContainerLayer) {
          visit(c);
        } else if (c is PictureLayer && c.picture != null) {
          _canvas[c.picture!] = c.canvasBounds;
          if (glass == 0) painted++;
        }
      }
      if (apart) glass--;
    }

    visit(this);
    return panes;
  }

  _Part _need(Pane l) => _Part(_grid(l.sight(this)), _grid(l.focus(this)));

  /// [r] on the page, out to whole steps of 16 pixels, so that glass can move a little without a new capture.
  ui.Rect _grid(ui.Rect r) {
    final p = r.intersect(_bounds);
    return ui.Rect.fromLTRB(
      (p.left / 16).floor() * 16,
      (p.top / 16).floor() * 16,
      (p.right / 16).ceil() * 16,
      (p.bottom / 16).ceil() * 16,
    ).intersect(_bounds);
  }

  @override
  void dispose() {
    for (final s in _shots) {
      s.dispose();
    }
    super.dispose();
  }

  // How many pixels a point has in the strip that is being drawn.
  double _scale = 1;

  /// Draws [passes], each some of what was drawn, how many layers it leaves open and where it goes, again into a picture of [w] by [h] pixels:
  /// strips of the page, each of a part of it so many times smaller, and at a place.
  ui.Image _replay(
    List<(Iterable<_Op>, int, ui.Offset)> passes,
    List<(ui.Rect, double, ui.Rect)> strips,
    int w,
    int h, {
    Set<_Op> unmixed = const {},
  }) {
    final b = ui.SceneBuilder();
    // On the web a scene frees only what lies straight in it, and each layer what lies straight in that; so every layer begun here is freed
    // below, or the pictures in it would keep the page drawn in them until the browser next collects its garbage.
    final layers = <ui.EngineLayer>[];
    for (final (part, by, at) in strips) {
      _scale = dpr / by;
      layers.add(b.pushClipRect(at, clipBehavior: ui.Clip.hardEdge));
      for (final (ops, depth, to) in passes) {
        layers.add(
          b.pushTransform(
            (Matrix4.diagonal3Values(dpr / by, dpr / by, 1)..setTranslationRaw(
                  at.left - part.left / by + to.dx * dpr / by,
                  at.top - part.top / by + to.dy * dpr / by,
                  0,
                ))
                .storage,
          ),
        );
        for (final o in ops) {
          final draw = unmixed.contains(o) ? o.plain! : o.draw;
          if (draw(b) case final ui.EngineLayer layer) layers.add(layer);
        }
        for (var i = 0; i < depth + 1; i++) {
          b.pop();
        }
      }
      b.pop();
    }
    final scene = b.build(), image = sceneImage(scene, w, h);
    scene.dispose();
    for (final l in layers) {
      l.dispose();
    }
    return image;
  }

  /// Captures what has been painted so far for [panes], all in the same pictures: strips of the page, those smaller, and all looks at them.
  /// The glass painted so far is in them if one of [panes] sees it.
  Map<Pane, PageShot> _capture(PageRecorder r, Map<Pane, _View> panes) {
    captures++;
    final cuts = <(ui.Rect, double)>{}, plans = <Pane, _Plan>{};
    for (final MapEntry(key: pane, value: view) in panes.entries) {
      final need = _need(pane), looks = _looksOf(pane, need, view.on);
      plans[pane] = _Plan(need, looks, _cut(pane, need, looks), view);
      cuts.addAll(plans[pane]!.cuts);
    }
    // One that lies in another, no larger drawn, needs none of its own.
    final apart = [
      for (final (part, by) in cuts)
        if (!cuts.any(
          (o) => o != (part, by) && o.$2 <= by && _Part._in(part, o.$1),
        ))
          (part, by),
    ];
    final rows = Rows(_bounds.width),
        places = [
          for (final (part, by) in apart) (part, by, rows.add(part.size / by)),
        ];
    final (w, h) = rows.size;
    final withGlass = panes.values.any((v) => v.withGlass);
    final image = _replay(
          r._passes(withGlass: withGlass),
          places,
          w,
          h,
          unmixed: panes.keys.first is SeesUnfaded ? r._mixing : const {},
        ),
        spots = [
          for (final (part, by, at) in places) Spot(image, at, part, by),
        ];
    for (final plan in plans.values) {
      plan.strips = [
        for (final (part, by) in plan.cuts)
          spots.firstWhere((s) => s.by <= by && _Part._in(part, s.part)),
      ];
    }
    // What lies near a soft edge sees its veil as well.
    if (panes.keys.first case final SoftEdge edge) {
      final own = plans[edge]!,
          cover = _Cover(edge, this, own.strips.last),
          box = edge.box(this);
      for (final MapEntry(key: pane, value: plan) in plans.entries) {
        if (pane != edge && plan.need.area.overlaps(box)) plan.cover = cover;
      }
    }
    return _look(Strips(image, spots, dpr), plans);
  }

  /// The [plans] for some panes made into pictures, from [strips] that hold theirs.
  Map<Pane, PageShot> _look(Strips strips, Map<Pane, _Plan> plans) {
    final asked = <(PageLook, Spot, PageCover?), int>{};
    (PageLook, Spot, PageCover?) of(_Plan plan, PageLook look) => (
      look,
      plan.strips[_isNear(plan.need, look) ? 0 : plan.strips.length - 1],
      plan.cover,
    );
    for (final plan in plans.values) {
      for (final look in plan.looks) {
        if (look.sigma > 0) {
          asked.putIfAbsent(of(plan, look), () => asked.length);
        }
      }
    }
    final looks = asked.isEmpty ? null : strips.look([...asked.keys]);
    return {
      for (final MapEntry(key: pane, value: plan) in plans.entries)
        pane: PageShot._(pane, plan, strips, looks, [
          for (final look in plan.looks)
            look.sigma > 0
                ? looks!.at[asked[of(plan, look)]!]
                : plan.strips.first,
        ], _on),
    };
  }

  // Where [pane] lies [on] a soft edge it sees nothing finer than that shows.
  List<PageLook> _looksOf(Pane pane, _Part need, SoftEdge? on) {
    final looks = pane.looks(this, need.area);
    if (on == null) return looks;
    final blur = on.blurAt(pane.box(this), this);
    return [
      for (final (:part, :sigma, :within, :mirrored) in looks)
        (
          part: part,
          sigma: math.sqrt(sigma * sigma + blur * blur),
          within: within,
          mirrored: mirrored,
        ),
    ];
  }

  // Whether [look] sees nothing beyond the part that is seen in fine detail.
  bool _isNear(_Part need, PageLook look) =>
      look.sigma == 0 ||
      _Part._in(
        (look.within ?? look.part.inflate(3 * look.sigma * dpr)).intersect(
          _bounds,
        ),
        need.focus,
      );

  // The strips that [looks] are taken from: one, or one of what is seen in fine detail and a smaller one of all that is seen.
  List<(ui.Rect, double)> _cut(Pane pane, _Part need, List<PageLook> looks) {
    double by(Iterable<PageLook> of) => of.any((l) => l.sigma == 0)
        ? pane.shrink(this)
        : Strips.shrink(of.map((l) => l.sigma).reduce(math.min) * dpr);
    final near = looks.where((l) => _isNear(need, l)),
        far = looks.where((l) => !_isNear(need, l));
    if (!need.split || near.isEmpty || far.isEmpty) {
      return [(need.area, by(looks))];
    }
    return [(need.focus, by(near)), (need.area, by(far))];
  }
}

// What lies between a glass and the page: the soft edge it is on, and whether there is other glass.
typedef _View = ({SoftEdge? on, bool withGlass});

// What a glass is to be shown of the page: how it looks at it, the strips it needs for that, and the soft edge it lies on or near.
class _Plan {
  _Plan(this.need, this.looks, this.cuts, this.view);

  final _Part need;
  final List<PageLook> looks;
  final List<(ui.Rect, double)> cuts;
  final _View view;
  PageCover? cover;

  bool get withGlass => view.withGlass;
  List<Spot> strips = const [];
}

// A page being drawn away from its place: how much had been drawn before what is on it, with and without glass, how many glasses and open
// layers there were, and where it lies, now and at rest.
typedef _Moving = ({
  MovingPageLayer page,
  int ops,
  int bare,
  int panes,
  int depth,
  ui.Offset at,
  ui.Offset rest,
});

/// Builds the real scene and remembers what went into it, so the page can be drawn again for a glass.
class PageRecorder implements ui.SceneBuilder {
  PageRecorder._(this._real, this.page, this._old, this._glassHere);

  final ui.SceneBuilder _real;

  /// The page this records.
  final PageLayer page;
  final List<PageShot> _old;
  final List<(Pane, int)> _glassHere;
  final List<PageShot> _used = [];

  // Taken along with another's, for glass that is still to be painted.
  final _ready = <Pane, PageShot>{};
  // All that was drawn, and what of it belongs to no glass.
  final List<_Op> _ops = [], _bare = [];

  // Where the system's own views lie.
  final _views = <ui.Rect>[];
  final List<ui.Rect> _panes = [];
  int _depth = 0, _glassDepth = 0, _glass = 0, _painted = 0, _glassPainted = 0;
  final List<_Space> _spaces = [_Space(Matrix4.identity())];

  /// The scene itself, for what must not become part of the page.
  ui.SceneBuilder get real => _real;

  _Moving? _away;

  // Draws what is on [layer], a page that may be away from its place.
  void _moving(MovingPageLayer layer, void Function() draw) {
    final around = _away, space = _spaces.last;
    // One that also grows, fades or lies in glass looks different in every frame.
    if ((layer.away(), MatrixUtils.getAsTranslation(space.matrix))
        case (final away?, final at?)
        when !space.mixed && !space.spread && _glass == 0) {
      _away = (
        page: layer,
        ops: _ops.length,
        bare: _bare.length,
        panes: _panes.length,
        depth: _depth,
        at: at,
        rest: at - away,
      );
    }
    draw();
    _away = around;
  }

  /// What [pane] sees of what has been painted so far.
  ///
  /// Glass that lies on other glass sees that too. Glass shares its pictures up to the next thing the page paints.
  PageShot shot(Pane pane) {
    // The edge of a page that moves sees that page alone, all of it, as if it were in its place: so it stays the same as the page goes along.
    final away = pane is SoftEdge ? _away : null,
        over = page._over(pane),
        withGlass = _panes.skip(away?.panes ?? 0).any(over.overlaps),
        at = _painted + (withGlass ? _glassPainted : 0);
    return page._as(
      away?.page,
      () => _shot(pane, over, withGlass: withGlass, at: at),
    );
  }

  PageShot _shot(
    Pane pane,
    ui.Rect over, {
    required bool withGlass,
    required int at,
  }) {
    for (final s in _used) {
      if (s._pane == pane && s.withGlass == withGlass && s._painted == at) {
        return s;
      }
    }
    var s = _ready.remove(pane);
    if (s != null && !_stands(s, over)) {
      s.dispose();
      s = null;
    }
    s ??= _kept(pane, withGlass: withGlass);
    if (s == null) {
      final all = page._capture(this, _together(pane, withGlass: withGlass));
      for (final s in all.values) {
        s._from = (_painted, _panes.length);
      }
      s = all.remove(pane)!;
      for (final MapEntry(key: other, value: its) in all.entries) {
        _ready.remove(other)?.dispose();
        _ready[other] = its;
      }
    }
    final (ops, seen) = _seenBy(s);
    s
      .._painted = at
      .._keys = [
        for (final (i, op) in ops.indexed)
          if (seen[i]) op.key,
      ];
    _used.add(s);
    return s;
  }

  // The last frame's, if nothing has changed there; with new looks at its strips where the glass has moved over them.
  PageShot? _kept(Pane pane, {required bool withGlass}) {
    final need = page._need(pane),
        old = _last(pane, need, withGlass: withGlass);
    if (old == null) return null;
    final plan = old._plan, on = plan.view.on;
    if (on != null && !on.box(page).overlaps(pane.box(page))) return null;
    final looks = page._looksOf(pane, plan.need, on);
    if (listEquals(looks, plan.looks)) return old;
    if (!listEquals(page._cut(pane, plan.need, looks), plan.cuts)) return null;
    return page._look(old._strips, {
      pane: _Plan(plan.need, looks, plan.cuts, plan.view)
        ..cover = plan.cover
        ..strips = plan.strips,
    })[pane];
  }

  // Whether nothing has been painted since [shot] was taken that its glass, which sees what lies [over] it, would see.
  bool _stands(PageShot shot, ui.Rect over) =>
      shot._from.$1 == _painted &&
      !_panes.skip(shot._from.$2).any(over.overlaps);

  PageShot? _last(Pane pane, _Part need, {required bool withGlass}) {
    for (final o in _old) {
      if (o._pane == pane &&
          o.of == page._on &&
          o.withGlass == withGlass &&
          o._plan.need.covers(need) &&
          !_used.contains(o)) {
        return _same(o) ? o : null;
      }
    }
    return null;
  }

  // [pane] and all glass after it that can share its pictures: what has been painted so far is all it will see, but for the soft edge that
  // [pane] is, if it is one.
  Map<Pane, _View> _together(Pane pane, {required bool withGlass}) {
    final all = <Pane, _View>{pane: (on: null, withGlass: withGlass)},
        from = _glassHere.indexWhere((g) => g.$1 == pane);
    if (pane is SeesUnfaded || page._on != null) return all;
    // Of a glass that is still being painted only [pane], which is on it, sees no more than there is.
    if (from < 0 || withGlass && _glass > 0) return all;
    bool near(_Part need) =>
        _panes.any(need.area.inflate(PageLayer._overflow * page.dpr).overlaps);
    // Pictures with the glass in them do for one that sees none of it, if none is near.
    final glass = withGlass || _glass == 0 && !near(page._need(pane)),
        edge = pane is SoftEdge ? pane : null,
        edges = <ui.Rect>[],
        between = [if (edge == null) pane.box(page)];
    for (final (other, before) in _glassHere.skip(from + 1)) {
      if (before != _glassHere[from].$2) break;
      if (other is SeesUnfaded) continue;
      final box = other.box(page), need = page._need(other);
      if (other is SoftEdge) {
        edges.add(box);
        continue;
      }
      final free = !between.any(box.overlaps);
      between.add(box);
      if (!free || edges.any(need.area.overlaps)) continue;
      final its = _panes.any(box.overlaps);
      if (its ? !glass : glass && near(need)) continue;
      final by = edge != null && need.area.overlaps(edge.box(page));
      // What has a picture that will do, from the last frame or taken along earlier in this one, needs no other.
      if (!by) {
        if (_last(other, need, withGlass: its) != null) continue;
        if (_ready[other] case final ready?
            when ready.withGlass == its && _stands(ready, page._over(other))) {
          continue;
        }
      }
      all[other] = (
        on: by && edge.box(page).overlaps(box) ? edge : null,
        withGlass: its,
      );
    }
    return all;
  }

  /// Draws [picture], in the points of [box], as the soft edge [pane] was given its shot for. The glass that shares its pictures knows of it.
  void edge(ui.Rect box, ui.Picture picture) {
    final at = _painted;
    _add(
      ['edge', picture],
      (b) => b.addPicture(ui.Offset.zero, picture),
      box: box,
    );
    if (!_spaces.last.mixed && _glass == 0) _painted = at;
  }

  List<_Op> _drawn({required bool withGlass}) => withGlass ? _ops : _bare;

  // What a picture of the page is made of. That of a moving one shows it in its place, over what lies there now.
  List<(Iterable<_Op>, int, ui.Offset)> _passes({required bool withGlass}) {
    final ops = _drawn(withGlass: withGlass),
        depth = _depth + (withGlass ? _glassDepth : 0);
    if (page._on == null) return [(ops, depth, ui.Offset.zero)];
    final away = _away!, from = withGlass ? away.ops : away.bare;
    return [
      (ops.take(from), away.depth, -away.rest),
      (ops.skip(from), depth - away.depth, ui.Offset.zero),
    ];
  }

  // The layers open now that change how what is in them looks.
  Set<_Op> get _mixing => {
    for (final s in _spaces.skip(1))
      if (_ops[s.from].plain != null) _ops[s.from],
  };

  void _record(_Op op) {
    _ops.add(op);
    if (!op.glass) _bare.add(op);
  }

  /// Whether [pane] sees any of the page. Glass wholly off it, or on a strip of no thickness at its edge, has nothing to capture and shows nothing.
  bool sees(Pane pane) => page._need(pane).seen;

  // The same as when [shot] was taken, in all that can draw in its part of the page.
  bool _same(PageShot shot) {
    final keys = shot._keys;
    final (ops, seen) = _seenBy(shot);
    var i = 0;
    for (var n = 0; n < ops.length; n++) {
      if (!seen[n]) continue;
      if (i == keys.length || !listEquals(keys[i++], ops[n].key)) return false;
    }
    return i == keys.length;
  }

  // What was drawn that [shot] may show, and which of it can be seen there. Of a moving page that is only what is on it.
  (List<_Op>, List<bool>) _seenBy(PageShot shot) {
    final all = _drawn(withGlass: shot.withGlass);
    if (shot.of == null) return (all, _seen(all, shot.area));
    final away = _away!,
        ops = all.sublist(shot.withGlass ? away.ops : away.bare);
    return (ops, _seen(ops, shot.area.shift(away.at * page.dpr)));
  }

  // Which of [ops] a capture of [area] depends on: what can draw there, and the layers around it. A backdrop filter draws as far as the clips
  // around it let it, and in a capture finds nothing under it but that area.
  List<bool> _seen(List<_Op> ops, ui.Rect area) {
    final seen = List.filled(ops.length, false);
    final open = <int>[], clips = [ui.Rect.largest];
    for (var i = 0; i < ops.length; i++) {
      final o = ops[i];
      switch (o.kind) {
        case _Op.begins:
          open.add(i);
          clips.add(o.reach?.intersect(clips.last) ?? clips.last);
          seen[i] = o.filters && clips.last.overlaps(area);
          continue;
        case _Op.ends when open.isNotEmpty:
          seen[i] = seen[open.removeLast()];
          clips.removeLast();
        default:
          seen[i] = (o.reach ?? clips.last).overlaps(area);
      }
      if (seen[i] && open.isNotEmpty) seen[open.last] = true;
    }
    // A layer still open, as that of the glass itself, matters only for what it has drawn so far.
    var inside = false;
    for (final i in open.reversed) {
      seen[i] = inside = inside || seen[i];
    }
    return seen;
  }

  // Where [r], in the points of a layer that goes to the page by [space], lies on the page in device pixels.
  ui.Rect _box(ui.Rect r, Matrix4 space) {
    final p = MatrixUtils.transformRect(space, r), k = page.dpr;
    return ui.Rect.fromLTRB(p.left * k, p.top * k, p.right * k, p.bottom * k);
  }

  // The same as far as what is drawn there may reach.
  ui.Rect _reach(ui.Rect r, Matrix4 space) =>
      _box(r.inflate(PageLayer._overflow), space);

  /// Whether a map or another view of the system's lies under [box]. No picture of the page shows one.
  bool overView(ui.Rect box) => _views.any(box.overlaps);

  /// Draws a glass and what sits on it. Only glass that overlaps [box] sees them.
  void glass(ui.Rect box, void Function() draw) {
    _panes.add(box);
    _glass++;
    draw();
    _glass--;
  }

  // [oldLayer] is the layer's of the frame before. [f] is given it and must not hold it: it is kept with the new layer, to be drawn again, and
  // would keep that frame with it, and so every frame before.
  T _push<T extends ui.EngineLayer>(
    List<Object?> key,
    T? oldLayer,
    T Function(ui.SceneBuilder b, {bool real, T? old}) f, {
    ui.EngineLayer Function(ui.SceneBuilder b)? again,
    Matrix4? move,
    bool spreads = false,
    bool mixes = false,
    ui.Rect? clip,
    bool filters = false,
  }) {
    final around = _spaces.last, known = clip != null && !around.spread;
    _record(
      _Op(
        again ?? (b) => f(b, real: false),
        key,
        glass: _glass > 0,
        kind: _Op.begins,
        reach: known ? _reach(clip, around.matrix) : null,
        box: known ? clip : null,
        space: known ? around.matrix : null,
        filters: filters,
        plain: mixes
            ? (b) => b.pushTransform((move ?? Matrix4.identity()).storage)
            : null,
      ),
    );
    _glass > 0 ? _glassDepth++ : _depth++;
    final from = _ops.length - 1, layer = f(_real, real: true, old: oldLayer);
    _spaces.add(
      _Space(
        move == null ? around.matrix : around.matrix.multiplied(move),
        move: move,
        spread: around.spread || spreads,
        mixed: around.mixed || mixes || spreads || filters,
        layer: layer,
        from: from,
      ),
    );
    return layer;
  }

  void _add(
    List<Object?> key,
    void Function(ui.SceneBuilder b) f, {
    ui.Rect? box,
  }) {
    final space = _spaces.last..add(box), known = box != null && !space.spread;
    _record(
      _Op(
        f,
        key,
        glass: _glass > 0,
        reach: known ? _reach(box, space.matrix) : null,
        box: known ? box : null,
        space: known ? space.matrix : null,
      ),
    );
    _glass > 0 ? _glassPainted++ : _painted++;
    f(_real);
  }

  @override
  void pop() {
    _record(
      _Op((b) => b.pop(), const ['pop'], glass: _glass > 0, kind: _Op.ends),
    );
    if (_spaces.length > 1) {
      final done = _spaces.removeLast(), around = _spaces.last;
      if (done.layer case final layer?) {
        page._kept[layer] = _Kept(
          _ops,
          done.from,
          _ops.length,
          around.matrix,
          done.drawn,
        );
      }
      around.add(done.drawn);
    }
    _glass > 0 ? _glassDepth-- : _depth--;
    _real.pop();
  }

  // What a kept layer drew counts as drawn again, so that a capture of it stays good from the frame that draws it to those that keep it.
  @override
  void addRetained(ui.EngineLayer retainedLayer) {
    final kept = page._kept[retainedLayer];
    if (kept == null) {
      return _add(['kept', retainedLayer], (b) => b.addRetained(retainedLayer));
    }
    final around = _spaces.last..add(kept.drawn), glass = _glass > 0;
    final to = around.matrix, from = _ops.length;
    final moved = to == kept.matrix || kept.matrix.determinant() == 0
        ? null
        : to.multiplied(Matrix4.inverted(kept.matrix));
    for (final o in kept.ops.getRange(kept.from, kept.to)) {
      if (moved == null && o.glass == glass) {
        _record(o);
        continue;
      }
      final box = o.box,
          space = moved == null || o.space == null
              ? o.space
              : moved.multiplied(o.space!);
      _record(
        _Op(
          o.draw,
          o.key,
          glass: glass,
          kind: o.kind,
          reach: box == null ? null : _reach(box, space!),
          box: box,
          space: space,
          filters: o.filters,
        ),
      );
    }
    page._kept[retainedLayer] = _Kept(_ops, from, _ops.length, to, kept.drawn);
    glass ? _glassPainted++ : _painted++;
    _real.addRetained(retainedLayer);
  }

  @override
  void addPicture(
    ui.Offset offset,
    ui.Picture picture, {
    bool isComplexHint = false,
    bool willChangeHint = false,
  }) => _add(
    ['picture', offset, picture],
    (b) => b.addPicture(
      offset,
      picture,
      isComplexHint: isComplexHint,
      willChangeHint: willChangeHint,
    ),
    box: page._canvas[picture]?.shift(offset),
  );

  @override
  void addTexture(
    int textureId, {
    ui.Offset offset = ui.Offset.zero,
    double width = 0,
    double height = 0,
    bool freeze = false,
    ui.FilterQuality filterQuality = ui.FilterQuality.low,
  }) => _add(
    ['texture', Object()], // its content changes by itself
    (b) => b.addTexture(
      textureId,
      offset: offset,
      width: width,
      height: height,
      freeze: freeze,
      filterQuality: filterQuality,
    ),
    box: offset & ui.Size(width, height),
  );

  @override
  void addPlatformView(
    int viewId, {
    ui.Offset offset = ui.Offset.zero,
    double width = 0,
    double height = 0,
  }) {
    _views.add(_box(offset & ui.Size(width, height), _spaces.last.matrix));
    _real.addPlatformView(viewId, offset: offset, width: width, height: height);
  }

  @override
  void addPerformanceOverlay(int enabledOptions, ui.Rect bounds) =>
      _real.addPerformanceOverlay(enabledOptions, bounds);

  @override
  ui.Scene build() => _real.build();

  @override
  ui.TransformEngineLayer pushTransform(
    Float64List matrix4, {
    ui.TransformEngineLayer? oldLayer,
  }) {
    final m = Float64List.fromList(matrix4);
    return _push(
      ['transform', ...m],
      oldLayer,
      (b, {real = false, old}) => b.pushTransform(m, oldLayer: old),
      move: Matrix4.fromFloat64List(m),
    );
  }

  @override
  ui.OffsetEngineLayer pushOffset(
    double dx,
    double dy, {
    ui.OffsetEngineLayer? oldLayer,
  }) => _push(
    ['offset', dx, dy],
    oldLayer,
    (b, {real = false, old}) => b.pushOffset(dx, dy, oldLayer: old),
    move: Matrix4.translationValues(dx, dy, 0),
  );

  @override
  ui.ClipRectEngineLayer pushClipRect(
    ui.Rect rect, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipRectEngineLayer? oldLayer,
  }) => _push(
    ['rect', rect, clipBehavior],
    oldLayer,
    (b, {real = false, old}) =>
        b.pushClipRect(rect, clipBehavior: clipBehavior, oldLayer: old),
    clip: rect,
  );

  @override
  ui.ClipRRectEngineLayer pushClipRRect(
    ui.RRect rrect, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipRRectEngineLayer? oldLayer,
  }) => _push(
    ['rrect', rrect, clipBehavior],
    oldLayer,
    (b, {real = false, old}) =>
        b.pushClipRRect(rrect, clipBehavior: clipBehavior, oldLayer: old),
    clip: rrect.outerRect,
  );

  @override
  ui.ClipRSuperellipseEngineLayer pushClipRSuperellipse(
    ui.RSuperellipse rsuperellipse, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipRSuperellipseEngineLayer? oldLayer,
  }) => _push(
    ['superellipse', rsuperellipse, clipBehavior],
    oldLayer,
    (b, {real = false, old}) => b.pushClipRSuperellipse(
      rsuperellipse,
      clipBehavior: clipBehavior,
      oldLayer: old,
    ),
    clip: rsuperellipse.outerRect,
  );

  @override
  ui.ClipPathEngineLayer pushClipPath(
    ui.Path path, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipPathEngineLayer? oldLayer,
  }) => _push(
    ['path', path, clipBehavior],
    oldLayer,
    (b, {real = false, old}) =>
        b.pushClipPath(path, clipBehavior: clipBehavior, oldLayer: old),
    clip: path.getBounds(),
  );

  @override
  ui.OpacityEngineLayer pushOpacity(
    int alpha, {
    ui.Offset? offset = ui.Offset.zero,
    ui.OpacityEngineLayer? oldLayer,
  }) => _push(
    ['opacity', alpha, offset],
    oldLayer,
    (b, {real = false, old}) =>
        b.pushOpacity(alpha, offset: offset ?? ui.Offset.zero, oldLayer: old),
    move: Matrix4.translationValues(offset?.dx ?? 0, offset?.dy ?? 0, 0),
    mixes: alpha < 255,
  );

  @override
  ui.ColorFilterEngineLayer pushColorFilter(
    ui.ColorFilter filter, {
    ui.ColorFilterEngineLayer? oldLayer,
  }) => _push(
    ['color', filter],
    oldLayer,
    (b, {real = false, old}) => b.pushColorFilter(filter, oldLayer: old),
    mixes: true,
  );

  @override
  ui.ImageFilterEngineLayer pushImageFilter(
    ui.ImageFilter filter, {
    ui.Offset offset = ui.Offset.zero,
    ui.ImageFilterEngineLayer? oldLayer,
  }) => _push(
    ['image', filter, offset],
    oldLayer,
    (b, {real = false, old}) =>
        b.pushImageFilter(filter, offset: offset, oldLayer: old),
    again: (b) => switch (Soft.on(page._scale, filter)) {
      final its? => b.pushImageFilter(its, offset: offset),
      null => b.pushOffset(offset.dx, offset.dy),
    },
    move: Matrix4.translationValues(offset.dx, offset.dy, 0),
    spreads: true,
  );

  @override
  ui.BackdropFilterEngineLayer pushBackdropFilter(
    ui.ImageFilter filter, {
    ui.BlendMode blendMode = ui.BlendMode.srcOver,
    ui.BackdropFilterEngineLayer? oldLayer,
    int? backdropId,
  }) => _push(
    ['backdrop', filter, blendMode],
    oldLayer,
    (b, {real = false, old}) => b.pushBackdropFilter(
      filter,
      blendMode: blendMode,
      oldLayer: old,
      backdropId: real ? backdropId : null,
    ),
    filters: true,
  );

  @override
  ui.ShaderMaskEngineLayer pushShaderMask(
    ui.Shader shader,
    ui.Rect maskRect,
    ui.BlendMode blendMode, {
    ui.ShaderMaskEngineLayer? oldLayer,
    ui.FilterQuality filterQuality = ui.FilterQuality.low,
  }) => _push(
    ['mask', shader, maskRect, blendMode],
    oldLayer,
    (b, {real = false, old}) => b.pushShaderMask(
      shader,
      maskRect,
      blendMode,
      oldLayer: old,
      filterQuality: filterQuality,
    ),
    mixes: true,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
