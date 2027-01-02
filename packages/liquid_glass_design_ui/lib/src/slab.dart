import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'laws.dart';
import 'motion.dart';
import 'page.dart';
import 'programs.dart';
import 'strips.dart';
import 'squircle.dart';

/// One drawing of glass: a single pane, or several that flow together.
class GlassSlab implements Pane {
  /// Glass that [owner] draws, placed among the children of its parent.
  GlassSlab(this.owner);

  /// The layer that draws it.
  final ContainerLayer owner;

  GlassLaws? _laws;
  ui.Rect _rect = ui.Rect.zero;
  GlassPose _pose = GlassPose.rest;
  double _dpr = 1, _spacing = 0, _melt = 0;

  // How tinted the page's glass is (see PageLayer.amount), as it was last drawn.
  double _amount = 0;
  List<List<double>>? _pieces;

  final _shaders = <GlassProgram, ui.FragmentShader>{};
  ui.Picture? _picture;

  // What it was drawn with; null for a plain fill.
  GlassProgram? _used;
  PageShot? _shot;
  List<double>? _toPage;

  List<Object?> _key = const [];

  /// The mark on it that it draws along with itself, given anew for each frame, and only while it [takesMark].
  PaneMark? mark;
  List<double> _markAs = const [];
  ui.Image? _markWords;

  GlassSlab? _before;
  ui.Picture? _mixed;
  double _share = 1;

  /// What to draw, in [rect]. With [pieces], which are as `GlassLaws.piece` gives them, it is those that flow together over [spacing], or over
  /// [melt] if that is more than 0.
  ///
  /// Given again what it was given before, it keeps its picture: a page often paints all its glass again when one piece moves.
  void set(
    GlassLaws laws,
    ui.Rect rect,
    double dpr, {
    GlassPose pose = GlassPose.rest,
    List<List<double>>? pieces,
    double spacing = 0,
    double melt = 0,
  }) {
    if (_share != 1) {
      _mixed?.dispose();
      _mixed = null;
    }
    _share = 1;
    final key = <Object?>[
      ...laws.key,
      rect,
      dpr,
      ...pose.key,
      spacing,
      melt,
      for (final p in pieces ?? const <List<double>>[]) ...p,
      pieces?.length,
    ];
    if (_picture != null && listEquals(key, _key)) return;
    _key = key;
    _laws = laws;
    _rect = rect;
    _dpr = dpr;
    _pose = pose;
    _pieces = pieces;
    _spacing = spacing;
    _melt = melt;
    _drop();
  }

  /// Mixes it with another look in the same place, of which it has only [share] itself.
  void mix(double share, void Function(GlassSlab before) set) {
    if (share != _share) {
      _mixed?.dispose();
      _mixed = null;
    }
    _share = share;
    set(_before ??= GlassSlab(owner));
  }

  GlassSlab? get _other => _share < 1 ? _before : null;

  // Not glass, and not on its way from or to glass: a plain fill that sees nothing of the page.
  bool get _blind => !_laws!.glass && !(_other?._laws!.glass ?? false);

  // still.frag and tinted.frag, for a single pane without a tail, have nothing of what a style adds.
  bool get _plainly =>
      _pieces == null &&
      _laws!.tail == null &&
      identical(_pose, GlassPose.rest) &&
      _laws!.optics == null;

  bool get _tinted => (_laws!.tint?.a ?? 0) != 0;

  /// Whether it can draw a [mark] now: at rest and undyed, and where its shader doesn't need all its looks at the page for itself.
  bool get takesMark =>
      _laws!.glass &&
      _plainly &&
      !_tinted &&
      _other == null &&
      _laws!.kind == GlassKind.regular &&
      !_laws!.scatters;

  GlassProgram get _program => _pieces != null
      ? .group
      : _laws!.tail != null
      ? .tail
      : mark != null
      ? .bar
      : !_plainly
      ? .glass
      : _tinted
      ? .tinted
      : .still;

  @override
  Iterable<GlassProgram> get programs => [_program, ?_other?._program];

  // Whether it goes without its light until that has faded: it began to light up before the shader that draws light was there.
  bool _unlit = false;

  // Its program or one that draws the same. While its own is on its way, that is for a frame or two the one closest to it: that of glass at
  // rest where its style adds nothing to it, or none, which makes a plain fill.
  //
  // A touch asks for nothing: to compile what draws its light would hold up the touch itself. And light that comes up in the middle of it
  // would be seen to.
  GlassProgram? _choose() {
    if (!_laws!.glass) return null;
    final own = _program,
        lit = _pose.light > 0 || _pose.lift > 0,
        resting = own == .still || own == .tinted,
        near =
            (resting || own == .bar || own == .glass) && _laws!.optics == null,
        plain = near ? GlassPrograms.atRest(tinted: _tinted) : null;
    _unlit = near && lit && (_unlit || !GlassPrograms.has(.glass));
    final touched =
        own == .glass &&
        _pose.through == 0 &&
        (_unlit || !lit && !GlassPrograms.has(.glass));
    if (plain != null && (resting || touched)) return plain;
    return GlassPrograms.of(own) != null ? own : plain;
  }

  void _drop() {
    _mixed?.dispose();
    _mixed = null;
    _picture?.dispose();
    _picture = null;
  }

  /// Makes the picture from what has been painted so far.
  void prepare(PageRecorder builder) {
    // A part that isn't glass sees nothing of the page: no picture of it is taken for it.
    if (_blind) {
      _picture ??= _plain();
      if (_other case final other?) {
        other._picture ??= other._plain();
        _mixed ??= _mix(other);
      }
      return;
    }
    final to = placed(builder.page);
    if (!_box(
          _laws!.reach.under,
          to,
        ).overlaps(ui.Offset.zero & builder.page.size * builder.page.dpr) ||
        !builder.sees(this)) {
      _drop(); // out of view
      return;
    }
    if (!GlassPrograms.ready) {
      _picture ??= _plain();
      return;
    }
    final shot = builder.shot(this),
        use = _choose(),
        amount = _laws!.amount ?? builder.page.amount;
    final (marked, words) =
        mark?.onGlass(builder.page, to) ?? (const <double>[], null);
    if (_picture == null ||
        use != _used ||
        !identical(shot, _shot) ||
        !identical(words, _markWords) ||
        !listEquals(marked, _markAs) ||
        !listEquals(to, _toPage) ||
        amount != _amount) {
      _shot = shot;
      _toPage = to;
      _markAs = marked;
      _markWords = words;
      _amount = amount;
      _drop();
      _used = use;
      _picture = use == null ? _plain() : _draw(use, shot, 0, to);
    }
    final other = _other;
    if (other == null) return;
    final otherwise = other._choose();
    if (other._picture == null ||
        otherwise != other._used ||
        !identical(other._shot, shot) ||
        !listEquals(other._toPage, to) ||
        other._amount != amount) {
      other._drop();
      other._shot = shot;
      other._toPage = to;
      other._used = otherwise;
      other._amount = amount;
      other._picture = otherwise == null
          ? other._plain()
          : other._draw(otherwise, shot, _looks, to);
      _mixed?.dispose();
      _mixed = null;
    }
    _mixed ??= _mix(other);
  }

  // One look fades into the other without a dip between them.
  ui.Picture _mix(GlassSlab other) {
    final area = (ui.Offset.zero & _rect.size).inflate(
          math.max(_laws!.reach.under, other._laws!.reach.under) + 1,
        ),
        rec = ui.PictureRecorder(),
        c = ui.Canvas(rec)..saveLayer(area, ui.Paint());
    for (final (slab, share) in [(other, 1 - _share), (this, _share)]) {
      c
        ..saveLayer(
          area,
          ui.Paint()
            ..color = ui.Color.from(alpha: share, red: 0, green: 0, blue: 0)
            ..blendMode = ui.BlendMode.plus,
        )
        ..drawPicture(slab._picture!)
        ..restore();
    }
    c.restore();
    return rec.endRecording();
  }

  /// Adds the picture to the scene, where [owner]'s parent has its origin.
  ///
  /// Out of a page, as in a picture an app takes of a part of it, that is the last one; glass that never was on a page is plain.
  void draw(ui.SceneBuilder builder) {
    if (builder is! PageRecorder) _picture ??= _plain();
    final picture = _mixed ?? _picture;
    if (picture != null) builder.addPicture(_rect.topLeft, picture);
  }

  // A pane's box with [corners], for its plain fill: an RSuperellipse; in a web build without WebAssembly, whose engine fills one on the
  // processor in every frame, an RRect of the same radii.
  static Object _boxed(ui.Rect r, List<double> corners, double scale) {
    final [a, b, c, d] = [
      for (final r in corners) ui.Radius.circular(r * scale),
    ];
    return GlassPrograms.withoutWasm
        ? ui.RRect.fromRectAndCorners(
            r,
            topLeft: a,
            topRight: b,
            bottomLeft: c,
            bottomRight: d,
          ).scaleRadii()
        : ui.RSuperellipse.fromRectAndCorners(
            r,
            topLeft: a,
            topRight: b,
            bottomLeft: c,
            bottomRight: d,
          );
  }

  /// The glass's own outline without its tail, where [draw] puts it.
  ui.Path get outline => switch (_boxed(_rect, _laws!.corners, _pose.scale)) {
    final ui.RRect box => ui.Path()..addRRect(box),
    final box => Squircle.path(box as ui.RSuperellipse),
  };

  // The glass without its shaders: a fill that words can be read on, close to what glass of less transparency looks like.
  ui.Picture _plain() {
    final laws = _laws!, rec = ui.PictureRecorder(), c = ui.Canvas(rec);
    final [amount, blur, drop] = laws.shadow;
    ui.Path outline(ui.Rect r, List<double> corners, double scale) =>
        switch (_boxed(r, corners, scale)) {
          final ui.RRect box => ui.Path()..addRRect(box),
          final box => Squircle.path(box as ui.RSuperellipse),
        };

    ui.Path? whole;
    final dyed = <(ui.Path, ui.Color)>[], boxes = <ui.RRect>[];
    void add(ui.Path path, List<double> dye) {
      whole = switch (whole) {
        null => path,
        final others => ui.Path.combine(ui.PathOperation.union, others, path),
      };
      if (dye[7] > 0) dyed.add((path, laws.flat(dye)));
    }

    // What the shadow is cast by: a rounded box for each piece, whose corners no one tells from the glass's in a blur. The renderer has a
    // shader of its own for the blur of one; any other outline it blurs in passes of their own, anew in every frame and in every picture that
    // other glass takes of the page.
    void cast(ui.Rect r, List<double> corners, double scale) {
      final [a, b, c, d] = [
        for (final r in corners) ui.Radius.circular(r * scale),
      ];
      boxes.add(
        ui.RRect.fromRectAndCorners(
          r,
          topLeft: a,
          topRight: b,
          bottomLeft: c,
          bottomRight: d,
        ).scaleRadii(),
      );
    }

    if (_pieces case final pieces?) {
      for (final p in pieces) {
        final (middle, size, radius, dye) = GlassLaws.pieceOf(p, _dpr);
        final at = ui.Rect.fromCenter(
          center: middle,
          width: size.width,
          height: size.height,
        );
        cast(at, List.filled(4, radius), 1);
        add(outline(at, List.filled(4, radius), 1), dye);
      }
    } else {
      final k = _pose.scale,
          at = ui.Offset.zero & _rect.size,
          // The tail's plain wedge needs no room beside it.
          corners = laws.tail == null
              ? laws.corners
              : List.filled(4, laws.radius);
      cast(at, corners, k);
      var path = outline(at, corners, k);
      if (laws.tail case (final tip, final way)?) {
        final at = _rect.size.center(ui.Offset.zero) + tip * k,
            foot = at - way * GlassLaws.tailed * k,
            side = ui.Offset(way.dy, way.dx) * GlassLaws.tailed * k;
        path = ui.Path.combine(
          ui.PathOperation.union,
          path,
          ui.Path()..addPolygon([at, foot + side, foot - side], true),
        );
      }
      add(path, laws.dye);
    }
    // A face of its own off glass has no shadow and no rim, as Apple's bordered buttons have none.
    final own = !laws.glass && laws.face != null;
    if (amount > 0 && !own) {
      final shade = ui.Paint()
        ..color = ui.Color.fromRGBO(0, 0, 0, amount)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur);
      for (final box in boxes) {
        c.drawRRect(box.shift(ui.Offset(0, drop)), shade);
      }
    }
    // One piece alone is drawn as the box it is, which the renderer fills without making a path of it first.
    final one = _pieces == null && laws.tail == null
        ? _boxed(ui.Offset.zero & _rect.size, laws.corners, _pose.scale)
        : null;
    void draw(ui.Paint paint) => switch (one) {
      final ui.RRect box => c.drawRRect(box, paint),
      final ui.RSuperellipse box => Squircle.draw(c, box, paint),
      _ => c.drawPath(whole ?? ui.Path(), paint),
    };
    draw(
      ui.Paint()..color = laws.glass ? laws.plain : laws.face ?? laws.opaque,
    );
    // Off glass a column's tone is all of its look (see GlassLaws.opaque): its own dye is in it.
    if (laws.glass || !laws.column && !own) {
      for (final (path, colour) in dyed) {
        c.drawPath(path, ui.Paint()..color = colour);
      }
    }
    if (!own) {
      draw(
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = .5
          ..color = laws.dark || laws.kind == GlassKind.clear
              ? const ui.Color(0x33FFFFFF)
              : const ui.Color(0x1F000000),
      );
    }
    return rec.endRecording();
  }

  // A tail's tip touches what it points at. The box goes a little past it, so that glass there is seen all the time, also while it springs
  // back from the press that brought this one up.
  @override
  ui.Rect box(PageLayer page) =>
      _box(_laws!.tail == null ? 0 : GlassLaws.tailed + 2, placed(page));

  // Strongly frosted glass sees the whole page, small: it can move over a page that stays as it is without a new picture of it.
  @override
  ui.Rect sight(PageLayer page) => _blind
      ? ui.Rect.zero
      : shrink(page) >= 4
      ? ui.Rect.largest
      : _box(
          math.max(_fine, math.max(_laws!.seen, _other?._laws!.seen ?? 0)),
          placed(page),
        );

  @override
  ui.Rect focus(PageLayer page) => _blind
      ? ui.Rect.zero
      : shrink(page) >= 4
      ? ui.Rect.largest
      : _box(math.max(_fine, _other?._fine ?? 0), placed(page));

  double get _fine => math.max(
    _rimmed + 3 * math.max(_laws!.detailBlur, _laws!.scatters ? _clearBlur : 0),
    _laws!.sight ?? 0,
  );

  // How far past its box it shows the page: its rim, or the tip of a tail.
  double get _rimmed => _laws!.tail == null ? 5 : GlassLaws.tailed + 2;

  // Apple's scatter, fitted: clear glass shows the page through a blur of 1.47 points, regular glass over it blurred by 16.
  static const _clearBlur = 1.47;

  @override
  double shrink(PageLayer page) {
    final other = _other, own = _shrunk(page);
    return other == null ? own : math.min(own, other._shrunk(page));
  }

  // Nothing finer than its own blur is seen through regular glass. On the way from one shape to another the page shows as it is.
  double _shrunk(PageLayer page) {
    final laws = _laws!, whole = laws.kind == GlassKind.clear || laws.dense;
    return !whole && _pose.through == 0 && laws.detailBlur * page.dpr > 12
        ? 4
        : 1;
  }

  // How much of the blur under a mark the page is given.
  static const _marked = .4;

  // How many looks a glass takes at the page.
  static const _looks = 5;

  @override
  List<PageLook> looks(PageLayer page, ui.Rect area) => [
    ..._own(page, area),
    ...?_other?._own(page, area),
  ];

  // As the shaders name them: the page, its detail, soft, wide, and around the glass. What it doesn't need is one of the others.
  List<PageLook> _own(PageLayer page, ui.Rect area) {
    final laws = _laws!, to = placed(page), sight = laws.sight, far = laws.far;
    ui.Rect within(double margin) {
      final r = _box(margin, to).intersect(area);
      return ui.Rect.fromLTRB(
        r.left.floorToDouble(),
        r.top.floorToDouble(),
        r.right.ceilToDouble(),
        r.bottom.ceilToDouble(),
      );
    }

    PageLook look(double margin, double sigma, {ui.Rect? only}) =>
        (part: within(margin), sigma: sigma, within: only, mirrored: false);
    final soft = look(
      _rimmed,
      laws.softBlurAt(laws.amount ?? page.amount),
      only: sight == null ? null : _box(sight, to).intersect(area),
    );
    return [
      look(_rimmed, 0),
      if (mark case final mark?)
        look(_rimmed, _marked * mark.blur)
      else if (laws.scatters)
        look(
          _rimmed,
          laws.kind == GlassKind.clear
              ? _clearBlur
              : math.max(_clearBlur, laws.detailBlur),
        )
      else
        soft,
      soft,
      far == null ? soft : look(0, far),
      laws.out == 0 ? soft : look(laws.out, laws.aroundBlur),
    ];
  }

  /// This glass's device pixels on the page: two axes and an origin.
  List<double> placed(PageLayer page) =>
      placedOn(owner, _rect.topLeft, _dpr, page);

  /// Where this glass and [margin] points around it lie on the page, in device pixels.
  ui.Rect _box(double margin, List<double> to) {
    return boxOn(
      (ui.Offset.zero & _rect.size * _dpr).inflate(margin * _dpr),
      to,
    );
  }

  // What the bar's shader is given where there is no mark: one far away, with nothing on it.
  static const _unmarked = <double>[
    -9999, -9999, 1, 1, //
    1, 0, 0, 0, //
    0, 0, 0, 0, //
    0, 0, 1, 1, //
    1, 0, 0, //
  ];

  // From its looks in [shot], of which the [first] is its first.
  ui.Picture _draw(
    GlassProgram program,
    PageShot shot,
    int first,
    List<double> to,
  ) {
    final laws = _laws!,
        pieces = _pieces,
        mark = program == .bar ? this.mark : null,
        s = _shaders[program] ??= GlassPrograms.of(program)!.fragmentShader();
    // The other shaders take all their values each time, also where they are 0: one that isn't set can be anything.
    laws.write(
      s,
      dpr: _dpr,
      toPage: to,
      looks: [for (var i = 0; i < _looks; i++) ...shot.map(first + i)],
      pose: _unlit ? _pose.unlit : _pose,
      material: program == .glass || program == .tail,
      amount: _amount,
    );
    if (pieces != null) {
      laws.writeGroup(
        s,
        dpr: _dpr,
        spacing: _spacing,
        melt: _melt,
        amount: _amount,
        pieces: pieces,
      );
    }
    if (program == .bar && mark == null) {
      for (final (i, v) in _unmarked.indexed) {
        s.setFloat(GlassLaws.values + i, v);
      }
    }
    if (mark != null) {
      // The page under it is blurred before the glass gives it its tone, and what the glass makes of it once more: together as much as asked.
      final step = mark.blur * math.sqrt((1 - _marked * _marked) / 1.5);
      for (final (i, v) in [..._markAs, step * _dpr].indexed) {
        s.setFloat(GlassLaws.values + i, v);
      }
    }
    for (final (i, image) in [
      shot.look(first).image,
      shot.look(first + 1).image,
      if (program == .bar) _markWords ?? shot.look(first).image,
    ].indexed) {
      s.setImageSampler(i, image, filterQuality: ui.FilterQuality.low);
    }
    final rec = ui.PictureRecorder(), c = ui.Canvas(rec)..scale(1 / _dpr);
    c.drawRect(laws.painted(_rect.size, _dpr), GlassPrograms.paint(s));
    return rec.endRecording();
  }

  /// Frees what it drew.
  void dispose() {
    _drop();
    _before?.dispose();
    for (final s in _shaders.values) {
      s.dispose();
    }
  }
}

/// Where the device pixels of what [layer] draws at [at], [dpr] to a point, lie on [page]: two axes and an origin.
List<double> placedOn(Layer layer, ui.Offset at, double dpr, PageLayer page) {
  final m = wayUp(layer, page),
      o = MatrixUtils.transformPoint(m, at),
      k = page.dpr / dpr;
  final x = MatrixUtils.transformPoint(m, at + const ui.Offset(1, 0)) - o,
      y = MatrixUtils.transformPoint(m, at + const ui.Offset(0, 1)) - o;
  return [
    x.dx * k,
    x.dy * k,
    y.dx * k,
    y.dy * k,
    o.dx * page.dpr,
    o.dy * page.dpr,
  ];
}

/// Where [box] lies on a page, [to] being as [placedOn] gives it.
ui.Rect boxOn(ui.Rect box, List<double> to) {
  final turn = Matrix4.identity()
    ..setEntry(0, 0, to[0])
    ..setEntry(1, 0, to[1])
    ..setEntry(0, 1, to[2])
    ..setEntry(1, 1, to[3])
    ..setTranslationRaw(to[4], to[5], 0);
  return MatrixUtils.transformRect(turn, box);
}

/// From where [layer] is drawn to where the children of [top], a layer above it, are.
Matrix4 wayUp(Layer layer, ContainerLayer top) {
  final chain = <ContainerLayer>[];
  for (Layer? l = layer.parent; l != null && !identical(l, top); l = l.parent) {
    chain.add(l as ContainerLayer);
  }
  final m = Matrix4.identity();
  for (var i = chain.length - 1; i >= 0; i--) {
    // Until it has been added to the scene, a [TransformLayer] answers with how it was in the last frame. Glass is arranged before that.
    if (chain[i] case TransformLayer(:final offset, :final transform?)) {
      m
        ..translateByDouble(offset.dx, offset.dy, 0, 1)
        ..multiply(transform);
    } else {
      chain[i].applyTransform(i == 0 ? layer : chain[i - 1], m);
    }
  }
  return m;
}
