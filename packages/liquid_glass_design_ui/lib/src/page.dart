import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'programs.dart';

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
  });

  /// Draws it into [b]; gives back the layer it begins, if it begins one.
  final Object? Function(ui.SceneBuilder b) draw;
  final List<Object?> key;

  /// Whether it belongs to a glass: only glass lying on that one sees it.
  final bool glass;

  /// Whether it draws, or begins or ends a layer around what is drawn.
  final int kind;
  static const drawn = 0, begins = 1, ends = 2;

  /// How far on the page what it draws can reach, in device pixels; null where that isn't known.
  final ui.Rect? reach;

  /// What [reach] comes from: where it draws in the points of its layer, and that layer's way to the page.
  final ui.Rect? box;
  final Matrix4? space;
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
    this.layer,
    this.from = 0,
  });

  /// From its points to the page's.
  final Matrix4 matrix;

  /// From its points to those of the layer around it.
  final Matrix4? move;

  /// Whether a filter may spread what is drawn in it beyond where it is drawn.
  final bool spread;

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

/// A blurred picture. It keeps its shaders: on the web the picture may be drawn later than it is made.
class Blurred {
  Blurred._(this.image, this._shaders);

  /// The picture.
  final ui.Image image;
  final List<ui.FragmentShader> _shaders;

  /// Frees it.
  void dispose() {
    image.dispose();
    for (final s in _shaders) {
      s.dispose();
    }
  }
}

/// Glass on a [PageLayer] that is drawn in one piece.
abstract interface class Pane {
  /// Where its outline lies on the page, in device pixels.
  ui.Rect box(PageLayer page);

  /// How much of the page its look depends on, in device pixels.
  ui.Rect sight(PageLayer page);

  /// The part of that where it shows fine detail.
  ui.Rect focus(PageLayer page);
}

/// A layer that draws glass.
abstract class PaneLayer extends ContainerLayer {
  /// Every glass it draws now, in the order they are painted.
  Iterable<Pane> panes(PageLayer page);
}

/// What to capture of a page: all that glass sees of it, and the part seen in fine detail.
class _Part {
  _Part(this.area, this.focus);
  ui.Rect area, focus;

  static bool _in(ui.Rect a, ui.Rect b) =>
      a.left <= b.left &&
      a.top <= b.top &&
      a.right >= b.right &&
      a.bottom >= b.bottom;
  bool covers(_Part o) => _in(area, o.area) && _in(focus, o.focus);

  // Whether any of the page is in it: glass off the page, or on a strip of no thickness at its edge, sees none.
  bool get seen => !area.isEmpty && !focus.isEmpty;

  double get _size => area.width * area.height;
}

/// A part of the page as a glass sees it: sharp, and blurred as far as its glass asks for.
class PageShot {
  PageShot._(
    this._page,
    this._keys,
    this._part,
    this.sharpArea,
    this.sharp,
    this._half, {
    required this.withGlass,
    required this._at,
  });

  final PageLayer _page;
  final List<List<Object?>> _keys;

  /// Whether the glass painted so far is part of it.
  final bool withGlass;

  final _Part _part;

  /// The part of the page it shows, in device pixels.
  ui.Rect get area => _part.area;

  /// The part of the page that [mist] and [detail] show.
  ui.Rect get focus => _part.focus;

  /// The page itself, on [sharpArea].
  final ui.Image sharp;

  /// The part of the page that [sharp] shows, in device pixels: [area], or only [focus].
  final ui.Rect sharpArea;

  int _at; // how much had been painted
  final ui.Image?
  _half; // all of [area] at half the resolution, where [sharp] is less
  Blurred? _misted, _shrunk, _soft, _tinier;
  final _detail = <int, Blurred>{}, _wide = <int, Blurred>{};

  // Apple's scatter, fitted: clear glass shows the page through a blur of 1.47 points, regular glass over it blurred by 16.
  static const _mistBlur = 1.473, _softBlur = 16.0;

  // The page with a pixel for each four, or two where a point has less than two. Blurs are only made for glass that scatters.
  Blurred get _small => _shrunk ??= () {
    final fine = _page.dpr * PageLayer.resolution, half = _half;
    return half == null
        ? _page._shrink(sharp, fine < 2 ? 2 : 4)
        : _page._shrink(half, fine < 2 ? 1 : 2);
  }();

  Blurred get _mist => _misted ??= () {
    final x = sharp.width / sharpArea.width,
        y = sharp.height / sharpArea.height,
        dpr = _page.dpr,
        fine = dpr * PageLayer.resolution,
        f = focus.shift(-sharpArea.topLeft);
    return _page._level(
      sharp,
      ui.Rect.fromLTRB(f.left * x, f.top * y, f.right * x, f.bottom * y),
      1 / fine,
      math.max(1 / fine, math.min(2 / dpr, 1)),
      _mistBlur,
    );
  }();

  // A blur is made of pixels a sixth as wide as itself: nothing is lost, and few readings are needed.
  Blurred _level(ui.Image from, ui.Rect shows, double sigma, double before) {
    final unit = shows.width / _page.dpr / from.width;
    return _page._level(
      from,
      _all(from),
      unit,
      math.max(sigma / 6, unit),
      math.sqrt(sigma * sigma - before * before),
    );
  }

  // Half as large again as [_small].
  ui.Image get _tiny => (_tinier ??= _page._shrink(_small.image, 2)).image;

  // What a picture of [area] with larger pixels has been blurred by already: the mean over k pixels spreads as much as a blur of k / sqrt(12).
  double _mean(ui.Image i) => area.width / i.width / _page.dpr / math.sqrt(12);

  // These pictures have only been averaged, so they are read pixel by pixel: longer steps would turn fine stripes into broad ones.
  Blurred _ofArea(double sigma) {
    final from = sigma * _page.dpr * _small.image.width <= 6 * area.width
            ? _small.image
            : _tiny,
        unit = area.width / _page.dpr / from.width,
        before = _mean(from);
    return _page._level(
      from,
      _all(from),
      unit,
      unit,
      math.sqrt(sigma * sigma - before * before),
    );
  }

  /// [focus] blurred by 1.47 points.
  ui.Image get mist => _mist.image;

  /// The page blurred by 16 points.
  ui.Image get soft => (_soft ??= _ofArea(_softBlur)).image;

  /// [focus] blurred by [sigma] points, at least 1.47.
  ui.Image detail(double sigma) => sigma <= _mistBlur
      ? mist
      : (_detail[(sigma * 8).round()] ??= _level(
          mist,
          focus,
          sigma,
          _mistBlur,
        )).image;

  /// The page blurred by [sigma] points, at least 4.
  ui.Image wide(double sigma) =>
      (_wide[(sigma * 8).round()] ??= sigma > 1.1 * _softBlur
              ? _level(soft, area, sigma, _softBlur)
              : _ofArea(sigma))
          .image;

  /// The page blurred by [sigma] points as small glass sees it: only [around], in pixels of [area], with its edge carried on.
  /// The caller disposes it.
  Blurred near(ui.Rect around, [double sigma = _softBlur]) {
    final x = mist.width / focus.width,
        y = mist.height / focus.height,
        r = around.shift(area.topLeft - focus.topLeft),
        unit = 1 / x / _page.dpr;
    return _page._level(
      mist,
      ui.Rect.fromLTRB(r.left * x, r.top * y, r.right * x, r.bottom * y),
      unit,
      math.max(sigma / 6, unit),
      math.sqrt(sigma * sigma - _mistBlur * _mistBlur),
    );
  }

  static ui.Rect _all(ui.Image i) =>
      ui.Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble());

  /// Frees the pictures. What already draws them keeps them until it is done.
  void dispose() {
    sharp.dispose();
    _half?.dispose();
    for (final b in [
      ?_misted,
      ?_shrunk,
      ?_tinier,
      ?_soft,
      ..._detail.values,
      ..._wide.values,
    ]) {
      b.dispose();
    }
  }
}

/// [scene] drawn into a picture of [w] by [h] pixels.
///
/// On the web the engine first draws the scene into a [ui.Picture] of its own and never frees it, and that picture keeps every picture
/// and image it drew, so each capture would hold a whole page until the tab runs out of memory. Here that picture is caught as it is
/// made, through the hook every picture reports to, and freed once the image is drawn. Whoever listened to the hook before still hears.
ui.Image _sceneImage(ui.Scene scene, int w, int h) {
  if (!kIsWeb) return scene.toImageSync(w, h);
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
      _image = _sceneImage(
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

  List<PageShot> _shots = [];

  // In whole pixels; a hair less than one more doesn't count.
  ui.Rect get _bounds => ui.Rect.fromLTWH(
    0,
    0,
    (size.width * dpr - .001).ceilToDouble(),
    (size.height * dpr - .001).ceilToDouble(),
  );

  // Where each picture of this frame was painted, in the points of its layer.
  Expando<ui.Rect> _canvas = Expando();

  // What each layer drew the last time it was drawn, so that it can be kept as it is.
  final _kept = Expando<_Kept>();

  /// How far, in points, a picture may draw outside the bounds it was painted in, as a shadow does, and still be seen to.
  static const _overflow = 48.0;

  /// How many times a page was captured, and pictures blurred in one direction; for tests and frame counts.
  @visibleForTesting
  static int captures = 0, blurs = 0;

  /// The parts of the page that are captured now, in device pixels.
  @visibleForTesting
  Iterable<ui.Rect> get captured => _shots.map((s) => s.area);

  /// Pixels of a capture per device pixel, each way. Less than 1 is cheaper and softer.
  @visibleForTesting
  static double resolution = 1;

  @override
  void addToScene(ui.SceneBuilder builder) {
    final recorder = PageRecorder._(builder, this, _shots, _parts());
    addChildrenToScene(recorder);
    final kept = recorder._used;
    for (final s in _shots) {
      if (!kept.contains(s)) s.dispose();
    }
    _shots = kept;
  }

  /// The parts of the page to capture: what each glass sees, joined where that saves work.
  List<_Part> _parts() {
    final boxes = <ui.Rect>[], parts = <_Part>[];
    // How much the page has painted outside its glass before each part.
    final before = <int>[];
    var painted = 0, glass = 0;
    _canvas = Expando();
    void visit(ContainerLayer l) {
      if (l is PaneLayer) {
        glass++;
        for (final pane in l.panes(this)) {
          final box = pane.box(this);
          // Glass on other glass gets a capture of its own.
          if (box.overlaps(_bounds) &&
              !boxes.any(box.overlaps) &&
              _need(pane).seen) {
            parts.add(_need(pane));
            before.add(painted);
          }
          boxes.add(box);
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
      if (l is PaneLayer) glass--;
    }

    visit(this);
    double measure(ui.Rect r) => r.width * r.height;
    for (var i = 0; i < parts.length; i++) {
      for (var j = i + 1; j < parts.length; j++) {
        // Glass can't share a capture with glass before it once something was painted in between: joined, each would take the whole.
        if (before[i] != before[j]) continue;
        final a = parts[i], b = parts[j], both = a.area.expandToInclude(b.area);
        if (measure(both) > 1.15 * (measure(a.area) + measure(b.area))) {
          continue;
        }
        parts[i] = _Part(both, a.focus.expandToInclude(b.focus));
        parts.removeAt(j);
        before.removeAt(j);
        j = i; // the larger part may now reach others
      }
    }
    return parts;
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

  ui.Image _blur(
    ui.FragmentShader s,
    ui.Image from,
    ui.Rect part,
    int w,
    int h,
    double sigma, {
    required bool across,
    required bool even,
  }) {
    blurs++;
    final fw = from.width, fh = from.height;
    final x = part.left / fw,
        y = part.top / fh,
        dx = part.width / fw,
        dy = part.height / fh;
    final values = [
      w.toDouble(),
      h.toDouble(),
      x,
      y,
      dx,
      dy,
      across ? dx / w : 0.0,
      across && sigma > 0 ? 0.0 : dy / h,
      sigma,
      even ? 1.0 : 0.0, //
      x + .5 / fw, y + .5 / fh, x + dx - .5 / fw, y + dy - .5 / fh,
    ];
    for (var i = 0; i < values.length; i++) {
      s.setFloat(i, values[i]);
    }
    s.setImageSampler(0, from, filterQuality: ui.FilterQuality.low);
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawRect(
      ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      GlassPrograms.paint(s),
    );
    final pic = rec.endRecording(), img = pic.toImageSync(w, h);
    pic.dispose();
    return img;
  }

  /// Blurs [part] of a picture, whose pixels are [unit] points wide, both ways into one whose pixels are [scale] points wide.
  Blurred _level(
    ui.Image from,
    ui.Rect part,
    double unit,
    double scale,
    double sigma,
  ) {
    final w = math.max(1, (part.width * unit / scale).round()),
        h = math.max(1, (part.height * unit / scale).round());
    final s = [
      for (var i = 0; i < 2; i++) GlassPrograms.blur!.fragmentShader(),
    ];
    final a = _blur(
      s[0],
      from,
      part,
      w,
      h,
      sigma / scale,
      across: true,
      even: w == part.width,
    );
    final b = _blur(
      s[1],
      a,
      ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      w,
      h,
      sigma / scale,
      across: false,
      even: true,
    );
    a.dispose();
    return Blurred._(b, s);
  }

  /// A picture with one pixel for each square of [by] pixels.
  Blurred _shrink(ui.Image from, int by) {
    final s = GlassPrograms.blur!.fragmentShader(),
        w = (from.width / by).ceil(),
        h = (from.height / by).ceil();
    return Blurred._(
      _blur(s, from, PageShot._all(from), w, h, 0, across: true, even: false),
      [s],
    );
  }

  /// Draws [ops] again: the part [area] of the page into a picture of [w] by [h] pixels.
  ui.Image _replay(List<_Op> ops, int depth, ui.Rect area, int w, int h) {
    final b = ui.SceneBuilder(), x = w / area.width, y = h / area.height;
    // On the web a scene frees only what lies straight in it, and each layer what lies straight in that; so every layer begun here is freed
    // below, or the pictures in it would keep the page drawn in them until the browser next collects its garbage.
    final layers = <ui.EngineLayer>[
      b.pushTransform(
        (Matrix4.diagonal3Values(
          x * dpr,
          y * dpr,
          1,
        )..setTranslationRaw(-area.left * x, -area.top * y, 0)).storage,
      ),
    ];
    for (final o in ops) {
      if (o.draw(b) case final ui.EngineLayer layer) layers.add(layer);
    }
    for (var i = 0; i <= depth; i++) {
      b.pop();
    }
    final scene = b.build(), image = _sceneImage(scene, w, h);
    scene.dispose();
    for (final l in layers) {
      l.dispose();
    }
    return image;
  }

  PageShot _capture(
    PageRecorder r,
    _Part part,
    int at, {
    required bool withGlass,
  }) {
    captures++;
    final ops = r._drawn(withGlass: withGlass),
        depth = r._depth + (withGlass ? r._glassDepth : 0);
    final area = part.area, focus = part.focus, seen = r._seen(ops, area);
    // Large glass sees far around itself, but only blurred: there half the resolution is enough.
    final split = area.width * area.height > 2 * focus.width * focus.height,
        near = split ? focus : area;
    final sharp = _replay(
      ops,
      depth,
      near,
      (near.width * resolution).ceil(),
      (near.height * resolution).ceil(),
    );
    final half = split
        ? _replay(
            ops,
            depth,
            area,
            (area.width * resolution / 2).ceil(),
            (area.height * resolution / 2).ceil(),
          )
        : null;
    return PageShot._(
      this,
      [
        for (var i = 0; i < ops.length; i++)
          if (seen[i]) ops[i].key,
      ],
      part,
      near,
      sharp,
      half,
      withGlass: withGlass,
      at: at,
    );
  }
}

/// Builds the real scene and remembers what went into it, so the page can be drawn again for a glass.
class PageRecorder implements ui.SceneBuilder {
  PageRecorder._(this._real, this.page, this._old, this._parts);

  final ui.SceneBuilder _real;

  /// The page this records.
  final PageLayer page;
  final List<PageShot> _old;
  final List<_Part> _parts;
  final List<PageShot> _used = [];
  final List<_Op> _ops = [];
  final List<ui.Rect> _panes = [];
  int _depth = 0, _glassDepth = 0, _glass = 0, _painted = 0, _glassPainted = 0;
  final List<_Space> _spaces = [_Space(Matrix4.identity())];

  // Whether a backdrop filter was drawn: what it shows depends on all that lies near it, so every capture depends on everything.
  bool _anywhere = false;

  /// The scene itself, for what must not become part of the page.
  ui.SceneBuilder get real => _real;

  /// What [pane] sees of what has been painted so far.
  ///
  /// Glass that lies on other glass sees that too. All other glass shares its captures up to the next thing the page paints.
  PageShot shot(Pane pane) {
    final withGlass = _panes.any(pane.box(page).overlaps),
        at = _painted + (withGlass ? _glassPainted : 0),
        need = page._need(pane);
    for (final s in _used) {
      if (s.withGlass == withGlass && s._at == at && s._part.covers(need)) {
        return s;
      }
    }
    PageShot? s;
    for (final o in _old) {
      if (o.withGlass == withGlass &&
          o._part.covers(need) &&
          !_used.contains(o) &&
          _same(o)) {
        s = o.._at = at;
      }
    }
    var part = need;
    if (!withGlass) {
      final parts = _parts.where((p) => p.covers(need));
      if (parts.isNotEmpty) {
        part = parts.reduce((a, b) => b._size < a._size ? b : a);
      }
    }
    s ??= page._capture(this, part, at, withGlass: withGlass);
    _used.add(s);
    return s;
  }

  List<_Op> _drawn({required bool withGlass}) => [
    for (final o in _ops)
      if (withGlass || !o.glass) o,
  ];

  /// Whether [pane] sees any of the page. Glass wholly off it, or on a strip of no thickness at its edge, has nothing to capture and shows nothing.
  bool sees(Pane pane) => page._need(pane).seen;

  // The same as when [shot] was taken, in all that can draw in its part of the page.
  bool _same(PageShot shot) {
    final keys = shot._keys,
        ops = _drawn(withGlass: shot.withGlass),
        seen = _seen(ops, shot._part.area);
    var i = 0;
    for (var n = 0; n < ops.length; n++) {
      if (!seen[n]) continue;
      if (i == keys.length || !listEquals(keys[i++], ops[n].key)) return false;
    }
    return i == keys.length;
  }

  // Which of [ops] a capture of [area] depends on: what can draw there, and the layers around it.
  List<bool> _seen(List<_Op> ops, ui.Rect area) {
    final seen = List.filled(ops.length, _anywhere);
    if (_anywhere) return seen;
    final open = <int>[];
    for (var i = 0; i < ops.length; i++) {
      final o = ops[i];
      switch (o.kind) {
        case _Op.begins:
          open.add(i);
        case _Op.ends when open.isNotEmpty:
          seen[i] = seen[open.removeLast()];
          if (seen[i] && open.isNotEmpty) seen[open.last] = true;
        default:
          seen[i] = o.reach?.overlaps(area) ?? true;
          if (seen[i] && open.isNotEmpty) seen[open.last] = true;
      }
    }
    // A layer still open, as that of the glass itself, matters only for what it has drawn so far.
    var inside = false;
    for (final i in open.reversed) {
      seen[i] = inside = inside || seen[i];
    }
    return seen;
  }

  // Where [r], in the points of a layer that goes to the page by [space], lies on the page in device pixels, as far as what is drawn there may
  // reach.
  ui.Rect _reach(ui.Rect r, Matrix4 space) {
    final p = MatrixUtils.transformRect(space, r.inflate(PageLayer._overflow)),
        k = page.dpr;
    return ui.Rect.fromLTRB(p.left * k, p.top * k, p.right * k, p.bottom * k);
  }

  /// Draws a glass and what sits on it. Only glass that overlaps [box] sees them.
  void glass(ui.Rect box, void Function() draw) {
    _panes.add(box);
    _glass++;
    draw();
    _glass--;
  }

  T _push<T extends ui.EngineLayer>(
    List<Object?> key,
    T Function(ui.SceneBuilder b, {bool real}) f, {
    Matrix4? move,
    bool spreads = false,
  }) {
    _ops.add(
      _Op((b) => f(b, real: false), key, glass: _glass > 0, kind: _Op.begins),
    );
    _glass > 0 ? _glassDepth++ : _depth++;
    final from = _ops.length - 1,
        layer = f(_real, real: true),
        around = _spaces.last;
    _spaces.add(
      _Space(
        move == null ? around.matrix : around.matrix.multiplied(move),
        move: move,
        spread: around.spread || spreads,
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
    _ops.add(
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
    _ops.add(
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
        _ops.add(o);
        continue;
      }
      final box = o.box,
          space = moved == null || o.space == null
              ? o.space
              : moved.multiplied(o.space!);
      _ops.add(
        _Op(
          o.draw,
          o.key,
          glass: glass,
          kind: o.kind,
          reach: box == null ? null : _reach(box, space!),
          box: box,
          space: space,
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
  }) => _real.addPlatformView(
    viewId,
    offset: offset,
    width: width,
    height: height,
  );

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
      (b, {real = false}) =>
          b.pushTransform(m, oldLayer: real ? oldLayer : null),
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
    (b, {real = false}) =>
        b.pushOffset(dx, dy, oldLayer: real ? oldLayer : null),
    move: Matrix4.translationValues(dx, dy, 0),
  );

  @override
  ui.ClipRectEngineLayer pushClipRect(
    ui.Rect rect, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipRectEngineLayer? oldLayer,
  }) => _push(
    ['rect', rect, clipBehavior],
    (b, {real = false}) => b.pushClipRect(
      rect,
      clipBehavior: clipBehavior,
      oldLayer: real ? oldLayer : null,
    ),
  );

  @override
  ui.ClipRRectEngineLayer pushClipRRect(
    ui.RRect rrect, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipRRectEngineLayer? oldLayer,
  }) => _push(
    ['rrect', rrect, clipBehavior],
    (b, {real = false}) => b.pushClipRRect(
      rrect,
      clipBehavior: clipBehavior,
      oldLayer: real ? oldLayer : null,
    ),
  );

  @override
  ui.ClipRSuperellipseEngineLayer pushClipRSuperellipse(
    ui.RSuperellipse rsuperellipse, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipRSuperellipseEngineLayer? oldLayer,
  }) => _push(
    ['superellipse', rsuperellipse, clipBehavior],
    (b, {real = false}) => b.pushClipRSuperellipse(
      rsuperellipse,
      clipBehavior: clipBehavior,
      oldLayer: real ? oldLayer : null,
    ),
  );

  @override
  ui.ClipPathEngineLayer pushClipPath(
    ui.Path path, {
    ui.Clip clipBehavior = ui.Clip.antiAlias,
    ui.ClipPathEngineLayer? oldLayer,
  }) => _push(
    ['path', path, clipBehavior],
    (b, {real = false}) => b.pushClipPath(
      path,
      clipBehavior: clipBehavior,
      oldLayer: real ? oldLayer : null,
    ),
  );

  @override
  ui.OpacityEngineLayer pushOpacity(
    int alpha, {
    ui.Offset? offset = ui.Offset.zero,
    ui.OpacityEngineLayer? oldLayer,
  }) => _push(
    ['opacity', alpha, offset],
    (b, {real = false}) => b.pushOpacity(
      alpha,
      offset: offset ?? ui.Offset.zero,
      oldLayer: real ? oldLayer : null,
    ),
    move: Matrix4.translationValues(offset?.dx ?? 0, offset?.dy ?? 0, 0),
  );

  @override
  ui.ColorFilterEngineLayer pushColorFilter(
    ui.ColorFilter filter, {
    ui.ColorFilterEngineLayer? oldLayer,
  }) => _push(
    ['color', filter],
    (b, {real = false}) =>
        b.pushColorFilter(filter, oldLayer: real ? oldLayer : null),
  );

  @override
  ui.ImageFilterEngineLayer pushImageFilter(
    ui.ImageFilter filter, {
    ui.Offset offset = ui.Offset.zero,
    ui.ImageFilterEngineLayer? oldLayer,
  }) => _push(
    ['image', filter, offset],
    (b, {real = false}) => b.pushImageFilter(
      filter,
      offset: offset,
      oldLayer: real ? oldLayer : null,
    ),
    move: Matrix4.translationValues(offset.dx, offset.dy, 0),
    spreads: true,
  );

  @override
  ui.BackdropFilterEngineLayer pushBackdropFilter(
    ui.ImageFilter filter, {
    ui.BlendMode blendMode = ui.BlendMode.srcOver,
    ui.BackdropFilterEngineLayer? oldLayer,
    int? backdropId,
  }) {
    _anywhere = true;
    return _push(
      ['backdrop', filter, blendMode],
      (b, {real = false}) => b.pushBackdropFilter(
        filter,
        blendMode: blendMode,
        oldLayer: real ? oldLayer : null,
        backdropId: real ? backdropId : null,
      ),
    );
  }

  @override
  ui.ShaderMaskEngineLayer pushShaderMask(
    ui.Shader shader,
    ui.Rect maskRect,
    ui.BlendMode blendMode, {
    ui.ShaderMaskEngineLayer? oldLayer,
    ui.FilterQuality filterQuality = ui.FilterQuality.low,
  }) => _push(
    ['mask', shader, maskRect, blendMode],
    (b, {real = false}) => b.pushShaderMask(
      shader,
      maskRect,
      blendMode,
      oldLayer: real ? oldLayer : null,
      filterQuality: filterQuality,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
