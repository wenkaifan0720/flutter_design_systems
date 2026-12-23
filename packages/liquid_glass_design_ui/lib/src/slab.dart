import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'laws.dart';
import 'motion.dart';
import 'page.dart';
import 'programs.dart';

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
  List<List<double>>? _pieces;

  ui.FragmentShader? _single, _still, _group, _tail;
  ui.Picture? _picture;
  Blurred? _near;
  PageShot? _shot;
  List<double>? _toPage;

  List<Object?> _key = const [];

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

  void _drop() {
    _mixed?.dispose();
    _mixed = null;
    _picture?.dispose();
    _picture = null;
    _near?.dispose();
    _near = null;
  }

  /// Makes the picture from what has been painted so far.
  void prepare(PageRecorder builder) {
    final to = _placed(builder.page);
    if (!_box(
          _laws!.reach(),
          to,
        ).overlaps(ui.Offset.zero & builder.page.size * builder.page.dpr) ||
        !builder.sees(this)) {
      _drop(); // out of view
      return;
    }
    if (!GlassPrograms.ready.value) {
      _picture ??= _plain();
      return;
    }
    final shot = builder.shot(this);
    if (_picture == null ||
        !identical(shot, _shot) ||
        !listEquals(to, _toPage)) {
      _shot = shot;
      _toPage = to;
      _drop();
      _picture = _draw(shot, to);
    }
    final other = _other;
    if (other == null) return;
    if (other._picture == null ||
        !identical(other._shot, shot) ||
        !listEquals(other._toPage, to)) {
      other._drop();
      other._shot = shot;
      other._toPage = to;
      other._picture = other._draw(shot, to);
      _mixed?.dispose();
      _mixed = null;
    }
    _mixed ??= _mix(other);
  }

  // One look fades into the other without a dip between them.
  ui.Picture _mix(GlassSlab other) {
    final area = (ui.Offset.zero & _rect.size).inflate(
          math.max(_laws!.reach(), other._laws!.reach()) + 1,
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

  // The glass without its shaders: a fill that words can be read on, close to what glass of less transparency looks like.
  ui.Picture _plain() {
    final laws = _laws!, rec = ui.PictureRecorder(), c = ui.Canvas(rec);
    final [amount, blur, drop] = laws.shadow;
    ui.Path outline(ui.Rect r, double radius, double foot) =>
        ui.Path()..addRSuperellipse(
          ui.RSuperellipse.fromRectAndCorners(
            r,
            topLeft: ui.Radius.circular(radius),
            topRight: ui.Radius.circular(radius),
            bottomLeft: ui.Radius.circular(foot),
            bottomRight: ui.Radius.circular(foot),
          ),
        );
    var whole = ui.Path();
    final dyed = <(ui.Path, ui.Color)>[];
    void add(ui.Path path, List<double> dye) {
      whole = ui.Path.combine(ui.PathOperation.union, whole, path);
      if (dye[7] > 0) dyed.add((path, laws.flat(dye)));
    }

    if (_pieces case final pieces?) {
      for (final p in pieces) {
        final (middle, size, radius, dye) = GlassLaws.pieceOf(p, _dpr);
        add(
          outline(
            ui.Rect.fromCenter(
              center: middle,
              width: size.width,
              height: size.height,
            ),
            radius,
            radius,
          ),
          dye,
        );
      }
    } else {
      final k = _pose.scale;
      var path = outline(
        ui.Offset.zero & _rect.size,
        laws.radius * k,
        (laws.tail == null ? laws.foot : laws.radius) * k,
      );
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
    if (amount > 0) {
      c.drawPath(
        whole.shift(ui.Offset(0, drop)),
        ui.Paint()
          ..color = ui.Color.fromRGBO(0, 0, 0, amount)
          ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur),
      );
    }
    c.drawPath(whole, ui.Paint()..color = laws.plain);
    for (final (path, colour) in dyed) {
      c.drawPath(path, ui.Paint()..color = colour);
    }
    c.drawPath(
      whole,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = .5
        ..color = laws.dark || laws.kind == GlassKind.clear
            ? const ui.Color(0x33FFFFFF)
            : const ui.Color(0x1F000000),
    );
    return rec.endRecording();
  }

  // A tail's tip touches what it points at. The box goes a little past it, so that glass there is seen all the time, also while it springs
  // back from the press that brought this one up.
  @override
  ui.Rect box(PageLayer page) =>
      _box(_laws!.tail == null ? 0 : GlassLaws.tailed + 2, _placed(page));

  @override
  ui.Rect sight(PageLayer page) =>
      _box(math.max(_laws!.seen, _other?._laws!.seen ?? 0), _placed(page));

  @override
  ui.Rect focus(PageLayer page) =>
      _box(math.max(_fine, _other?._fine ?? 0), _placed(page));

  double get _fine => math.max(
    (_laws!.tail == null ? 5 : GlassLaws.tailed + 2) + 3 * _laws!.detailBlur,
    _laws!.sight ?? 0,
  );

  /// This glass's device pixels on the page: two axes and an origin.
  List<double> _placed(PageLayer page) {
    final m = wayUp(owner, page),
        o = MatrixUtils.transformPoint(m, _rect.topLeft),
        k = page.dpr / _dpr;
    final x =
            MatrixUtils.transformPoint(
              m,
              _rect.topLeft + const ui.Offset(1, 0),
            ) -
            o,
        y =
            MatrixUtils.transformPoint(
              m,
              _rect.topLeft + const ui.Offset(0, 1),
            ) -
            o;
    return [
      x.dx * k,
      x.dy * k,
      y.dx * k,
      y.dy * k,
      o.dx * page.dpr,
      o.dy * page.dpr,
    ];
  }

  /// Where this glass and [margin] points around it lie on the page, in device pixels.
  ui.Rect _box(double margin, List<double> to) {
    final box = (ui.Offset.zero & _rect.size * _dpr).inflate(margin * _dpr);
    final turn = Matrix4.identity()
      ..setEntry(0, 0, to[0])
      ..setEntry(1, 0, to[1])
      ..setEntry(0, 1, to[2])
      ..setEntry(1, 1, to[3])
      ..setTranslationRaw(to[4], to[5], 0);
    return MatrixUtils.transformRect(turn, box);
  }

  /// The part of a capture of [area] within [margin] points of this glass, in whole device pixels of that capture.
  ui.Rect _around(double margin, List<double> to, ui.Rect area) {
    final r = _box(margin, to).shift(-area.topLeft),
        w = area.width,
        h = area.height;
    final x = r.left.roundToDouble().clamp(0.0, w - 1),
        y = r.top.roundToDouble().clamp(0.0, h - 1);
    return ui.Rect.fromLTRB(
      x,
      y,
      r.right.roundToDouble().clamp(x + 1, w),
      r.bottom.roundToDouble().clamp(y + 1, h),
    );
  }

  ui.Picture _draw(PageShot shot, List<double> to) {
    final laws = _laws!, pieces = _pieces, sight = laws.sight;
    // still.frag, for a single pane without a tail, is the only one that has nothing of what a style adds. The others take all their values each
    // time, also where they are 0: one that isn't set can be anything.
    final still =
        pieces == null &&
        laws.tail == null &&
        identical(_pose, GlassPose.rest) &&
        (laws.tint?.a ?? 0) == 0 &&
        laws.optics == null;
    final s = pieces != null
        ? _group ??= GlassPrograms.group!.fragmentShader()
        : laws.tail != null
        ? _tail ??= GlassPrograms.tail!.fragmentShader()
        : still
        ? _still ??= GlassPrograms.still!.fragmentShader()
        : _single ??= GlassPrograms.glass!.fragmentShader();
    final area = shot.area,
        focus = shot.focus,
        near = sight == null
            ? ui.Offset.zero & area.size
            : _around(sight, to, area);
    final far = laws.far;
    if (sight != null) _near = shot.near(near, laws.softBlur);
    laws.write(
      s,
      dpr: _dpr,
      toPage: [...to.take(4), to[4] - area.left, to[5] - area.top],
      page: area.size,
      near: near,
      focus: focus.shift(-area.topLeft),
      sharp: shot.sharpArea.shift(-area.topLeft),
      pose: _pose,
      material: !still && pieces == null,
    );
    if (pieces != null) {
      laws.writeGroup(
        s,
        dpr: _dpr,
        spacing: _spacing,
        melt: _melt,
        pieces: pieces,
      );
    }
    // Clear glass reads only the first two.
    final images = [
      shot.sharp,
      shot.detail(
        laws.kind == GlassKind.clear || laws.dense ? 0 : laws.detailBlur,
      ),
      // Clear glass reads the soft page only where words lie on it, to frost under them.
      _near?.image ??
          (laws.kind == GlassKind.clear && laws.words.isEmpty
              ? shot.mist
              : shot.soft),
      far == null ? shot.mist : shot.wide(far),
      laws.out == 0 ? shot.mist : shot.wide(laws.aroundBlur),
    ];
    for (var i = 0; i < images.length; i++) {
      s.setImageSampler(i, images[i], filterQuality: ui.FilterQuality.low);
    }
    final rec = ui.PictureRecorder(), c = ui.Canvas(rec)..scale(1 / _dpr);
    c.drawRect(
      (ui.Offset.zero & _rect.size * _dpr).inflate(
        (laws.reach() * _dpr).ceilToDouble(),
      ),
      GlassPrograms.paint(s),
    );
    return rec.endRecording();
  }

  /// Frees what it drew.
  void dispose() {
    _drop();
    _before?.dispose();
    _single?.dispose();
    _still?.dispose();
    _group?.dispose();
    _tail?.dispose();
  }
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
