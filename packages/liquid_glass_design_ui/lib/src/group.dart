import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'glass.dart';
import 'laws.dart';
import 'motion.dart';
import 'page.dart';
import 'presence.dart';
import 'programs.dart';
import 'run.dart' show Moves;
import 'slab.dart';
import 'style.dart';
import 'tone.dart' show GlassToneLayer;
import 'squircle.dart';
import 'soft.dart';

/// Lets the glass inside it flow together where it comes close, like drops.
///
/// All glass of a group must be of one kind and brightness. It lies in one layer, under what is on it and over what the group painted before
/// its first piece. A clip around only some of the pieces may cut off the others.
class GlassGroup extends SingleChildRenderObjectWidget {
  /// Creates a group.
  const GlassGroup({super.key, this.spacing = 8, super.child})
    : lean = true,
      melt = 0,
      held = false;

  /// The same, with what only this package's own parts set.
  @internal
  const GlassGroup.internal({
    super.key,
    this.spacing = 8,
    this.lean = true,
    super.child,
  }) : melt = 0,
       held = false;

  /// Glass that turns into other glass: where pieces overlap, their outlines run into each other over [melt] points.
  const GlassGroup.melting({super.key, required this.melt, super.child})
    : spacing = 2 * melt,
      lean = true,
      held = false;

  /// The glass of a bar, whose pieces rest [spacing] apart: each is by itself, and only while a finger holds one of them, and until that has
  /// come to rest, it flows together with the one beside it that it grows up to. Pieces of another kind or brightness stay by themselves.
  @internal
  const GlassGroup.held({super.key, required this.spacing, super.child})
    : melt = 0,
      lean = true,
      held = true;

  /// How near glass has to be to other glass, in points, to reach for it. It touches at half of that.
  ///
  /// Pieces that rest closer together than this are pulled out of shape, each towards the other. To keep a row of buttons true at rest, make
  /// this no larger than the gap between them; at exactly the gap, a new one still comes out of its neighbour and goes back into it.
  final double spacing;

  /// Over how much of their depth pieces run into each other; 0 for pieces that lie beside each other.
  final double melt;

  /// Whether glass that comes out of a neighbour leans both over to its side and back meanwhile, as Apple's containers do. Turn it off where
  /// the pair has a motion of its own, such as a search field that moves one way while its close button comes out of its end: then neither
  /// leans, and the neighbour swells only towards the newcomer, so that its far end stays where it is.
  @internal
  final bool lean;

  /// See [GlassGroup.held].
  @internal
  final bool held;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGlassGroup(
    spacing,
    melt,
    MediaQuery.devicePixelRatioOf(context),
    lean,
    _stickiness(context),
    _growth(context),
    Moves.of(context) != Moves.all,
    held,
  );

  // The page's feel, where everything may move.
  double _stickiness(BuildContext context) =>
      Moves.of(context) == Moves.all ? pageStyle(context).feel.stickiness : 1;
  double _growth(BuildContext context) => Moves.of(context) == Moves.all
      ? math.min(pageStyle(context).feel.growth, 1)
      : 1;

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGlassGroup).update(
        spacing,
        melt,
        MediaQuery.devicePixelRatioOf(context),
        lean,
        _stickiness(context),
        _growth(context),
        Moves.of(context) != Moves.all,
      );
}

/// The [GlassGroup] that [glass] lies in, if any.
RenderBox? glassGroupOf(RenderObject glass) {
  for (var o = glass.parent; o != null; o = o.parent) {
    if (o is _RenderGlassGroup) return o;
  }
  return null;
}

class _RenderGlassGroup extends RenderProxyBox {
  _RenderGlassGroup(
    this._spacing,
    this._melt,
    this._dpr,
    this._lean,
    this._stickiness,
    this._growth,
    this._calm,
    this._held,
  );

  // One group is one or the other for good.
  final bool _held;

  double _spacing, _melt, _dpr, _stickiness, _growth;
  bool _lean, _calm;

  void update(
    double spacing,
    double melt,
    double dpr,
    bool lean,
    double stickiness,
    double growth,
    bool calm,
  ) {
    if (spacing == _spacing &&
        melt == _melt &&
        dpr == _dpr &&
        lean == _lean &&
        stickiness == _stickiness &&
        growth == _growth &&
        calm == _calm) {
      return;
    }
    _spacing = spacing;
    _melt = melt;
    _dpr = dpr;
    _lean = lean;
    _stickiness = stickiness;
    _growth = growth;
    _calm = calm;
    markNeedsPaint();
  }

  final _group = LayerHandle<GlassGroupLayer>();

  // What draws two pieces as one is made at the first touch, so that it is there when they meet.
  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    if (_held &&
        !_calm &&
        event is PointerDownEvent &&
        event.kind != ui.PointerDeviceKind.mouse) {
      GlassPrograms.want(.group);
    }
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final layer = _group.layer ??= GlassGroupLayer();
    layer
      ..held = _held
      ..spacing = _spacing
      ..stickiness = _stickiness
      ..growth = _growth
      ..melt = _melt
      ..lean = _lean
      ..calm = _calm
      ..dpr = _dpr
      ..middle = offset + size.center(Offset.zero);
    context.pushLayer(layer, super.paint, offset);
  }

  @override
  void dispose() {
    _group.layer = null;
    super.dispose();
  }
}

// One piece of glass in its group, for one frame. Lengths are in the group's points.
class _Piece {
  _Piece(this.layer, this.toGroup)
    : scale = math.sqrt(toGroup.entry(0, 0) * toGroup.entry(1, 1)),
      rest = MatrixUtils.transformRect(toGroup, layer.rect) {
    now = rest;
    radius = layer.laws.radius * layer.pose.scale * scale;
  }

  final GlassLayer layer;
  final Matrix4 toGroup;
  final double scale;

  // How blurred what lies on glass that comes or goes where it stands is at the most, in points.
  static const _farBlur = 6.0;

  /// Where it lies, and where it is drawn while it or its neighbour comes or goes.
  final Rect rest;
  late Rect now;
  late double radius;

  GlassPresence? get presence => layer.presence;

  /// The glass it comes out of or goes back into.
  _Piece? host;

  /// What comes out of it or goes back into it within reach: only that makes it swell, lean and blur what lies on it, as Apple's does.
  /// Glass that names it from further away ([Glass.from]) leaves it as it is.
  final List<_Piece> guests = [];

  late _Drop drop;

  /// Its own short side at rest.
  double get short => layer.laws.size.shortestSide * scale;

  /// The short side of the glass that it scatters and throws shadow like.
  double get thick => layer.laws.thickest * scale;

  bool get changing => presence?.changing ?? false;

  /// Whether it turns into its host or out of it ([Glass.from]): what lies on it stays where it is meanwhile.
  bool get handed => host != null && (presence?.handed ?? false);

  /// Whether its glass is drawn by the glass it turns into, or out of, or by the first glass of its union.
  bool giver = false;

  /// The first glass of its union, which draws its glass ([Glass.union]); and, on that one, the others it draws.
  _Piece? unitedTo;
  final List<_Piece> united = [];

  /// Whether what lies on it stays where it is however its glass is drawn: in a union, or parting from one.
  bool stays = false;

  /// How it is touched, as it is drawn: the first glass of a union is touched where any of it is.
  GlassPose get pose => posed ?? layer.pose;
  GlassPose? posed;

  /// Where it lies untouched.
  Rect get calm => _untouched(now);

  /// Where it lies at rest, untouched. How far apart two pieces rest is told by this: under a finger one grows, and let go it springs back
  /// past its size, which carries it no nearer to the other and no further away.
  late final Rect still = _untouched(rest);

  // [box] without what a finger makes of it.
  Rect _untouched(Rect box) {
    final s = layer.pose;
    return Rect.fromCenter(
      center: box.center - s.shift * scale,
      width: box.width / s.scaleX,
      height: box.height / s.scaleY,
    );
  }

  /// While it parts from a union: the dye of the union's glass, and how far it has turned from that to its own.
  List<double>? dyeFrom;
  double dyeOwn = 1;

  /// The union it is drawn in, or parts from ([Glass.union]).
  Object? get union => layer.union ?? (parting ? layer.unite!.key : null);

  /// How far it is one with the rest of its union, 0 to 1; see [GlassUnite.joined].
  double get joined {
    final u = layer.unite;
    return u != null && u.changing ? u.joined : 1;
  }

  /// Whether it parts from its union.
  bool get parting => layer.unite?.parting ?? false;

  /// Whether its outline is a capsule, and whether that is a circle.
  bool get capsule => radius >= rest.shortestSide / 2 - .5;
  bool get round => capsule && (rest.width - rest.height).abs() < .5;

  /// Whether other glass can come out of it.
  bool get settled =>
      !changing ||
      presence!.shown &&
          presence!.placed &&
          math.min(presence!.way, presence!.size) > .9;

  /// How much of the spacing it reaches over. Glass that fades in joins its neighbours only once it is there, and parts from them before it fades;
  /// so does glass that is there in part ([GlassShared]).
  double get reach => (layer.there?.glass ?? 1) < 1
      ? 0
      : host == null && changing
      ? presence!.reach
      : 1;

  /// How opaque its glass is.
  double get fade => giver
      ? 0
      : (host == null && changing ? presence!.far : 1) *
            (layer.there?.glass ?? 1);

  /// How much of its own light its glass has, 0 to 1 (see [GlassLaws.light]).
  double get light => host == null && changing ? presence!.farLight : 1;

  /// How strong what lies on it is, 0 to 1.
  double get strength =>
      (!changing ? 1 : (host == null ? presence!.farWords : presence!.clear)) *
      (layer.there?.words ?? 1);

  /// How blurred what lies on it is, in points. Glass that stays only notices a neighbour of at least a third of its own area.
  double get soft {
    if (changing) {
      return (host == null ? _farBlur : 11) *
          (1 - (host == null ? presence!.farSharp : presence!.clear)) *
          (handed ? 1 : now.shortestSide / rest.shortestSide);
    }
    final near = guests.where(
      (g) => 3 * g.still.width * g.still.height >= still.width * still.height,
    );
    return near.fold(0, (most, g) => math.max(most, g.presence!.soft));
  }

  /// Between the outlines of two pieces, or [atRest] where they lie untouched ([still]); negative where they overlap.
  double gap(_Piece o, {bool atRest = false}) {
    final a = atRest ? still : now,
        b = atRest ? o.still : o.now,
        d = a.center - b.center;
    double round(_Piece p, Rect box) => math.min(
      atRest ? p.layer.laws.radius * p.scale : p.radius,
      box.shortestSide / 2,
    );
    final ra = round(this, a), rb = round(o, b);
    final x = d.dx.abs() - (a.width + b.width) / 2 + ra + rb,
        y = d.dy.abs() - (a.height + b.height) / 2 + ra + rb;
    return Offset(math.max(x, 0), math.max(y, 0)).distance - ra - rb;
  }
}

// Pieces that are drawn together.
class _Drop {
  _Drop(this.pieces, this.slab) : at = pieces.first;
  final List<_Piece> pieces;
  final GlassSlab slab;

  /// The piece whose layer draws it: the lowest of its own, or of glass that has turned into it.
  _Piece at;

  double get fade => pieces.map((p) => p.fade).reduce(math.max);

  /// See [_Piece.light].
  double get light => pieces.map((p) => p.light).reduce(math.max);
}

/// Finds the glass in a group when the scene is built, and draws what is near each other as one.
class GlassGroupLayer extends PaneLayer {
  /// See [GlassGroup.spacing].
  double spacing = 8;

  /// How sticky the page's glass is; see [GlassFeel.stickiness].
  double stickiness = 1;

  /// How much the page's glass grows, up to Apple's; see [GlassFeel.growth]. Glass that does not grow fades where it is without swelling.
  double growth = 1;

  /// See [GlassGroup.melt].
  double melt = 0;

  /// See [GlassGroup.lean].
  bool lean = true;

  /// Whether less motion is asked for: then glass that names glass out of reach fades where it is ([Glass.from]).
  bool calm = false;

  /// Whether each piece draws itself but for those that a finger brings together ([GlassGroup.held]).
  bool held = false;

  @override
  bool get apart => !held;

  /// Device pixels per point.
  double dpr = 1;

  /// The middle of the group, in the parent layer.
  Offset middle = Offset.zero;

  final _slabs = <GlassSlab>[], _keys = <List<Object?>>[];
  Map<GlassLayer, _Piece> _pieces = {};
  List<_Drop> _drops = [];

  // Its glass can move by itself, for example in a list.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) {
    _arrange();
    return [for (final d in _drops) d.slab];
  }

  void _arrange() {
    final pieces = <_Piece>[];
    void visit(ContainerLayer l) {
      for (var c = l.firstChild; c != null; c = c.nextSibling) {
        if (c is GlassLayer) {
          if (c.lent) {
            c.group = null;
            continue;
          }
          // Turned glass stays by itself, and so do glass on glass and glass whose lower corners are others, as a sheet's.
          final m = wayUp(c, this),
              straight =
                  // What comes or goes in a bar does so by itself.
                  !(held && (c.presence?.changing ?? false)) &&
                  c.laws.foot == c.laws.radius &&
                  m.entry(0, 1).abs() + m.entry(1, 0).abs() < 1e-6 &&
                  m.entry(0, 0) > 0 &&
                  m.entry(1, 1) > 0;
          c.group = straight ? this : null;
          if (straight) pieces.add(_Piece(c, m));
        } else if (c is ContainerLayer && c is! PaneLayer) {
          visit(c);
        }
      }
    }

    visit(this);
    _drops = [];
    if (held) return _join(pieces);
    assert(
      pieces.every((p) => _alike(p.layer, pieces.first.layer)),
      'All glass in a GlassGroup must be of the same kind and brightness.',
    );
    _pieces = {for (final p in pieces) p.layer: p};
    _findHosts(pieces);
    _move(pieces);
    _unite(pieces);
    if (pieces.isEmpty) return;

    // Glass that comes or goes changes the measure of the whole group along with its own.
    final still = pieces.where((p) => !p.changing),
        all = still.isEmpty ? pieces : still;
    final thick = all.map((p) => p.thick).reduce(math.max),
        thin = all.map((p) => p.short).reduce(math.min);
    var thickest = thick, thinnest = thin;
    for (final p in pieces.where((p) => p.changing)) {
      final part = p.host == null
          ? p.presence!.far
          : p.presence!.way.clamp(0.0, 1.0);
      thickest = math.max(thickest, thick + (p.thick - thick) * part);
      thinnest = math.min(thinnest, thin + (p.short - thin) * part);
    }
    final together = _together([
      for (final p in pieces)
        if (!p.giver) p,
    ]);
    for (var i = 0; i < together.length; i++) {
      _drop(together[i], thickest, thinnest, _spacings[i]);
    }
    // Glass that has turned into other glass is drawn by that, under what lies on either.
    final order = {for (var i = 0; i < pieces.length; i++) pieces[i]: i};
    for (final g in pieces.where((p) => p.giver)) {
      final drop = g.drop = (g.unitedTo ?? g.host!).drop;
      if (order[g]! < order[drop.at]!) drop.at = g;
    }
  }

  // Draws [pieces] as one.
  void _drop(
    List<_Piece> pieces,
    double thickest,
    double thinnest,
    double spacing,
  ) {
    final i = _drops.length;
    if (i == _slabs.length) {
      _slabs.add(GlassSlab(this));
      _keys.add(const []);
    }
    final drop = _Drop(pieces, _slabs[i]);
    _drops.add(drop);
    for (final p in pieces) {
      p.drop = drop;
    }
    _set(i, pieces, thickest, thinnest, spacing);
  }

  // The pieces of a bar that have flowed together, each with the number of its drop. They stay one until all rest: as they swing back they
  // come within reach of each other again and again, and each time would need the page afresh.
  Map<GlassLayer, int> _met = {};

  // Of a bar's glass only what a finger holds flows together with what it grows up to, each as thick as it is by itself.
  void _join(List<_Piece> pieces) {
    final still =
        calm || pieces.every((p) => identical(p.layer.pose, GlassPose.rest));
    final together = still ? const <List<_Piece>>[] : _together(pieces);
    _met = {};
    _pieces = {};
    for (final p in pieces) {
      p.layer.group = null;
    }
    for (final (i, set) in together.indexed) {
      if (set.length < 2) continue;
      for (final p in set) {
        p.layer.group = this;
        _pieces[p.layer] = p;
        _met[p.layer] = i;
      }
      _drop(
        set,
        set.map((p) => p.thick).reduce(math.max),
        set.map((p) => p.short).reduce(math.min),
        _spacings[i],
      );
    }
  }

  static bool _alike(GlassLayer a, GlassLayer b) =>
      a.laws.kind.alike(b.laws.kind) && a.laws.dark == b.laws.dark;

  // New glass comes out of the nearest glass within reach, or within reach of a neighbour. What is further away fades in where it is.
  void _findHosts(List<_Piece> pieces) {
    _findSources(pieces);
    for (final p in pieces) {
      final presence = p.presence;
      if (presence == null || !p.changing) continue;
      if (!presence.placed) {
        final near = {p};
        for (var step = 0; step < 2; step++) {
          near.addAll(
            pieces
                .where(
                  (o) =>
                      near.any((n) => n.gap(o, atRest: true) <= spacing + 1e-3),
                )
                .toList(),
          );
        }
        _Piece? best;
        for (final o in near) {
          if (o != p &&
              o.settled &&
              (best == null ||
                  p.gap(o, atRest: true) < p.gap(best, atRest: true))) {
            best = o;
          }
        }
        // With no glass there near, it comes along with a neighbour that set out before it, out of what that comes out of. Glass that comes at
        // the same moment as its neighbours, as far away, fades in where it is.
        if (best == null && presence.shown) {
          for (final o in near) {
            final on =
                o.presence == null || o.presence!.shown && o.presence!.fade > 0;
            if (o != p &&
                on &&
                !_leads(o, p) &&
                (best == null ||
                    p.gap(o, atRest: true) < p.gap(best, atRest: true))) {
              best = o;
            }
          }
        }
        presence.place(best?.layer);
      }
      final host = p.host = _pieces[presence.host];
      if (host != null && p.gap(host, atRest: true) <= spacing + 1e-3) {
        host.guests.add(p);
      }
    }
  }

  // Glass that names the glass it comes out of ([Glass.from]) comes out of that, however far away. Where that one goes as it comes, or comes
  // as it goes, the one turns into the other; rigid glass fades where it is instead, and for people who ask for less motion nothing
  // crosses the page: what is out of reach fades where it is, as Apple's does.
  void _findSources(List<_Piece> pieces) {
    for (final p in pieces) {
      final presence = p.presence, source = p.layer.source;
      if (source == null ||
          presence == null ||
          !p.changing ||
          presence.placed) {
        continue;
      }
      final named = [
        for (final o in pieces)
          if (o != p && o.layer.id == source) o,
      ];
      assert(
        named.length == 1,
        'Glass(from: $source) has to name one piece of glass in its GlassGroup, but ${named.length} have that key.',
      );
      if (named.length != 1) continue;
      final o = named.single, other = o.presence;
      final turns =
          other != null && o.changing && other.shown != presence.shown;
      // Rigid glass comes out of none, as it reaches none ([_rest]): where the one goes as the other comes, the one fades out where it is in the
      // time the other fades in where that is.
      if (stickiness == 0 || calm && p.gap(o, atRest: true) > spacing + 1e-3) {
        presence.place(null);
        if (turns && stickiness == 0) {
          for (final g in [presence, other]) {
            g.place(null, cross: !g.shown);
          }
        }
      } else if (turns) {
        presence.place(o.layer, hand: true);
        other.place(p.layer, hand: true);
      } else {
        presence.place(o.layer);
      }
    }
  }

  // Of two pieces that turn into each other, the one that names the other moves, and where both do, the one that comes.
  static bool _moves(_Piece p) =>
      p.layer.source == p.host!.layer.id &&
      (p.host!.layer.source != p.layer.id || p.presence!.shown);

  // Whether [from] comes out of [to], or out of glass that does, however far back.
  bool _leads(_Piece from, _Piece to) {
    var n = 0;
    for (
      var h = _pieces[from.presence?.host];
      h != null && n++ < _pieces.length;
      h = _pieces[h.presence?.host]
    ) {
      if (h == to) return true;
    }
    return false;
  }

  // Sides longer than this swell no more than it does.
  static const _swells = 80.0;

  // The side glass grows from: away from the middle of the group, from both sides at the middle. Chosen once when a change begins and
  // kept for it ([GlassPresence.side]), so glass that moves across the middle meanwhile keeps growing from the same side.
  Offset _side(Offset from) {
    double part(double d) => d < -.5 ? 0 : (d > .5 ? 1 : .5);
    return Offset(part(from.dx - middle.dx), part(from.dy - middle.dy));
  }

  // The side to grow from for glass that grows towards [way]: the opposite one along each axis, both where [way] runs along it.
  static Offset _towards(Offset way) {
    double part(double d) => d > .5 ? 0 : (d < -.5 ? 1 : .5);
    return Offset(part(way.dx), part(way.dy));
  }

  Rect _grown(Rect r, double wide, double high, Offset side) {
    final w = math.min(r.width, _swells) * wide,
        h = math.min(r.height, _swells) * high;
    return Rect.fromLTWH(
      r.left - w * side.dx,
      r.top - h * side.dy,
      r.width + w,
      r.height + h,
    );
  }

  void _move(List<_Piece> pieces) {
    // Glass that comes out of glass on its way itself moves after it.
    final order = <_Piece>[], seen = <_Piece>{};
    void after(_Piece p) {
      if (!seen.add(p)) return;
      if (p.host case final host?) after(host);
      order.add(p);
    }

    pieces.forEach(after);
    for (final p in order) {
      final host = p.host;
      if (p.handed) {
        if (!_moves(p)) {
          p.giver = true;
          continue;
        }
        // From the box of the glass it turns out of to its own, in the shape of the one it turns into, as SwiftUI fits a shape to a frame:
        // a circle stays a circle in the middle of it, a capsule's ends stay round.
        final t = p.presence!, to = t.shown ? p : host!, radius = to.radius;
        var box = Rect.lerp(host!.rest, p.rest, t.hand)!;
        if (to.round) {
          box = Rect.fromCenter(
            center: box.center,
            width: box.shortestSide,
            height: box.shortestSide,
          );
        }
        p.now = box;
        p.radius = to.capsule
            ? box.shortestSide / 2
            : math.min(radius, box.shortestSide / 2);
      } else if (host != null) {
        // From inside the corner of its neighbour that is nearest, and no larger than it there; from where that neighbour is now when it is
        // on its way itself, so that nothing is left behind where it was.
        final a = host.host == null ? host.rest : host.now,
            b = p.rest,
            t = p.presence!;
        final w = math.min(a.width, b.width), h = math.min(a.height, b.height);
        final start = Rect.fromLTWH(
          b.left <= a.left + .01 ? a.left : a.right - w,
          b.top <= a.top + .01 ? a.top : a.bottom - h,
          w,
          h,
        );
        final way = t.way, k = math.max(.2 + .8 * t.size, .01);
        Offset lerp(Offset x, Offset y) => x + (y - x) * way;
        final box = Rect.fromCenter(
          center: lerp(start.center, b.center),
          width: (w + (b.width - w) * way) * k,
          height: (h + (b.height - h) * way) * k,
        );
        final swell = t.steady ? growth : 1.0;
        p.now = _grown(
          box,
          t.wide * swell,
          t.high * swell,
          t.side ??= _side(host.rest.center),
        ).shift((b.center - host.rest.center) * (lean ? t.lean : 0));
        p.radius *= k;
      } else if (p.guests.isNotEmpty) {
        GlassPresence strongest(double Function(GlassPresence) of) => p.guests
            .map((g) => g.presence!)
            .reduce((a, b) => of(a).abs() >= of(b).abs() ? a : b);
        final to =
            p.guests.fold(Offset.zero, (sum, g) => sum + g.rest.center) /
            p.guests.length.toDouble();
        final wide = strongest((g) => g.wide), high = strongest((g) => g.high);
        if (wide.steady) {
          // Steadied, it swells round its middle, which stays where it is; rigid glass keeps its size.
          final r = p.rest;
          p.now = Rect.fromCenter(
            center: r.center,
            width: r.width + math.min(r.width, _swells) * wide.wide * growth,
            height: r.height + math.min(r.height, _swells) * high.high * growth,
          );
        } else {
          // Without the lean it grows only towards its newcomers, so that its far end stays where it is.
          final side = lean
              ? wide.side ??= _side(p.rest.center)
              : _towards(to - p.rest.center);
          p.now = _grown(p.rest, wide.wide, high.high, side).shift(
            (to - p.rest.center) * (lean ? strongest((g) => g.lean).lean : 0),
          );
        }
      } else if (p.changing) {
        final over = p.presence!.over * growth, r = p.rest;
        p.now = Rect.fromCenter(
          center: r.center,
          width: r.width + math.min(r.width, _swells) * over,
          height: r.height + math.min(r.height, _swells) * over,
        );
        p.radius *= p.now.shortestSide / r.shortestSide;
      } else {
        continue;
      }
      final laws = p.layer.laws, short = p.now.shortestSide / 2;
      if (laws.radius < laws.size.shortestSide / 2 - .01) {
        p.radius = math.min(p.radius, short);
      } else {
        p.radius = short;
        if (laws.size.width == laws.size.height) {
          p.now = Rect.fromCircle(
            center: p.now.center,
            radius: short,
          ); // a circle stays one
        }
      }
    }
  }

  // Glass of one union ([Glass.union]) is drawn as one, by the first of it, in that one's shape over the box around all of it, as Apple's
  // glassEffectUnion is. Glass that joins gives up its own glass at once and the box springs over to it; glass that parts grows again where it
  // is, from a fifth, while the box springs back. Of two that change, the one further from being one leads the way (the first may part too).
  void _unite(List<_Piece> pieces) {
    final unions = <Object, List<_Piece>>{};
    for (final p in pieces) {
      if (p.giver || (p.presence?.gone ?? false)) continue;
      if (p.union case final key?) (unions[key] ??= []).add(p);
    }
    for (final members in unions.values) {
      if (members.length < 2) continue;
      final lead = members.first, capsule = lead.capsule;
      // Each where it lies untouched: a finger on any of them is answered by the one glass below.
      final calm = {for (final m in members) m: m.calm};
      var box = calm[lead]!, swell = lead.layer.unite?.swell ?? 0;
      for (final m in members.skip(1)) {
        final way = m.joined <= lead.joined ? m : lead;
        box = box.expandToInclude(Rect.lerp(calm[lead], calm[m], way.joined)!);
        final s = m.layer.unite?.swell ?? 0;
        if (s.abs() > swell.abs()) swell = s;
        m.stays = true;
        if (way.parting) {
          final k = .2 + .8 * way.layer.unite!.grow;
          m
            ..dyeFrom = lead.layer.laws.dye
            ..dyeOwn = m.layer.unite?.own ?? 1
            ..now = Rect.fromCenter(
              center: m.now.center,
              width: m.now.width * k,
              height: m.now.height * k,
            )
            ..radius *= k;
        } else {
          m
            ..giver = true
            ..unitedTo = lead;
          lead.united.add(m);
        }
      }
      // The one glass answers the finger on any of them, as glass of its own size does (Apple's: about 1.1 times as large over a union of two
      // 64 point circles 24 apart): the press of the piece under the finger, in proportion to how much glass that size grows.
      final pressed =
          members
              .where((m) => !m.parting)
              .fold<_Piece?>(
                null,
                (a, b) => a == null || b.layer.pose.scale > a.layer.pose.scale
                    ? b
                    : a,
              ) ??
          lead;
      final pose = pressed.layer.pose, own = calm[pressed]!;
      var k = 1.0;
      if (pose.scale != 1) {
        final mine =
                TouchLaws(own.size / pressed.scale).growth /
                own.longestSide *
                pressed.scale,
            all =
                TouchLaws(box.size / lead.scale).growth /
                box.longestSide *
                lead.scale;
        k = all / mine;
      }
      box = Rect.fromCenter(
        center: box.center + pose.shift * pressed.scale * k,
        width: box.width * (1 + (pose.scaleX - 1) * k),
        height: box.height * (1 + (pose.scaleY - 1) * k),
      );
      box = _grown(box, swell, swell, const Offset(.5, .5));
      lead
        ..now = box
        ..radius = capsule
            ? box.shortestSide / 2
            : math.min(
                lead.layer.laws.radius *
                    lead.scale *
                    (1 + (pose.scale - 1) * k),
                box.shortestSide / 2,
              )
        ..stays = true
        ..posed = GlassPose(
          lift: pose.lift,
          light: pose.light,
          spread: pose.spread,
          finger: pose.finger + (own.center - box.center) / pressed.scale,
          through: members.map((m) => m.layer.pose.through).reduce(math.max),
        );
    }
  }

  // Pairs of pieces that have flowed into each other and, with a sticky feel, keep a thread between them while they are pulled apart.
  Set<(GlassLayer, GlassLayer)> _bonds = {};

  // How far pieces reach for each other at first: the spacing, less for a feel that is less sticky.
  double get _rest => spacing * math.min(stickiness, 1);

  // How fast the reach of pieces held by a thread grows as they are pulled apart: the thread is thinner the further they are.
  static const _thread = 2.6;

  // How far pieces reach for each other, by pair. Pieces that have flowed into each other, pulled apart, keep reaching for each other as far
  // as a stickier feel lets them: the spacing times the stickiness, by which the thread between them has thinned away.
  Map<(_Piece, _Piece), double> _reaches(List<_Piece> pieces) {
    final rest = _rest, far = spacing * stickiness, bonds = _bonds;
    _bonds = {};
    if (stickiness <= 1) return const {};
    final reaches = <(_Piece, _Piece), double>{};
    for (var i = 0; i < pieces.length; i++) {
      for (var j = i + 1; j < pieces.length; j++) {
        final a = pieces[i], b = pieces[j], key = (a.layer, b.layer);
        final gap = a.gap(b);
        if (gap <= rest / 2 || bonds.contains(key) && gap < far) {
          _bonds.add(key);
          reaches[(a, b)] = (rest + _thread * math.max(gap - rest / 2, 0))
              .clamp(rest, far);
        }
      }
    }
    return reaches;
  }

  // How far [a] and [b], in this order among the pieces, reach for each other.
  double _reach(_Piece a, _Piece b, Map<(_Piece, _Piece), double> reaches) =>
      reaches[(a, b)] ?? reaches[(b, a)] ?? _rest;

  /// The spacing each drop of [_together] is drawn with.
  final _spacings = <double>[];

  List<List<_Piece>> _together(List<_Piece> pieces) {
    final reaches = _reaches(pieces);
    final sets = [
      for (final p in pieces) [p],
    ];
    for (var i = 0; i < sets.length; i++) {
      for (var j = i + 1; j < sets.length; j++) {
        // Glass that fades where it is joins nothing, not even glass it lies on: one drop has one opacity.
        if (sets[i].length + sets[j].length > GlassLaws.most ||
            !sets[i].any(
              (a) => sets[j].any((b) {
                if (_met[a.layer] case final met? when met == _met[b.layer]) {
                  return true;
                }
                final reach = math.min(a.reach, b.reach);
                return reach > 0 && a.gap(b) < _reach(a, b, reaches) * reach;
              }),
            ) ||
            // Two bars' buttons can be of two kinds.
            held &&
                !sets[i].every(
                  (a) => sets[j].every((b) => _alike(a.layer, b.layer)),
                ) ||
            // Glass of other settings stands apart (GlassSettings), but for that of one union, which the first one draws.
            !sets[i].every(
              (a) => sets[j].every(
                (b) =>
                    a.layer.laws.joins(b.layer.laws) ||
                    a.union != null && a.union == b.union,
              ),
            )) {
          continue;
        }
        sets[i].addAll(sets.removeAt(j));
        j = i; // it may now reach others
      }
    }
    // For the frame or two until what draws several as one has come, each is drawn by itself: glass that comes out of a piece lies on it still.
    if (sets.length < pieces.length &&
        GlassPrograms.ready &&
        !GlassPrograms.has(.group) &&
        RendererBinding.instance.sendFramesToEngine) {
      GlassPrograms.want(.group);
      sets
        ..clear()
        ..addAll([
          for (final p in pieces) [p],
        ]);
    }
    final order = {for (var i = 0; i < pieces.length; i++) pieces[i]: i};
    for (final s in sets) {
      s.sort((a, b) => order[a]! - order[b]!);
    }
    sets.sort((a, b) => order[a.first]! - order[b.first]!);
    _spacings
      ..clear()
      ..addAll([
        for (final s in sets)
          [
            for (var i = 0; i < s.length; i++)
              for (var j = i + 1; j < s.length; j++)
                _reach(s[i], s[j], reaches),
          ].fold(_rest, math.max),
      ]);
    return sets;
  }

  void _set(
    int i,
    List<_Piece> pieces,
    double thickest,
    double thinnest,
    double spacing,
  ) {
    final look = _lead(pieces).laws,
        before = pieces.any((p) => p.layer.before != null),
        share = pieces.map((p) => p.layer.share).reduce(math.min);
    final key = <Object?>[
      look.kind,
      look.dark,
      look.dense,
      look.contrast,
      look.optics,
      look.glass,
      look.amount,
      look.face,
      thickest,
      thinnest,
      dpr,
      spacing,
      melt,
      before,
      share, //
      for (final p in pieces) ...[
        p.now,
        p.radius,
        for (final g in p.united) ...[
          g.rest,
          ...g.layer.laws.words,
          g.layer.laws.wordInk,
        ],
        p.pose,
        p.layer.laws.tint,
        p.dyeOwn,
        p.layer.laws.fade,
        ...p.layer.laws.words,
        p.layer.laws.wordInk,
        p.layer.laws.thin,
        p.layer.laws.pane,
        p.light,
      ],
    ];
    if (listEquals(key, _keys[i])) return;
    _keys[i] = key;
    _draw(_slabs[i], pieces, thickest, thinnest, spacing, (l) => l.laws);
    if (before) {
      _slabs[i].mix(
        share,
        (slab) => _draw(
          slab,
          pieces,
          thickest,
          thinnest,
          spacing,
          (l) => l.before ?? l.laws,
        ),
      );
    }
  }

  // Glass that parts from a union goes straight from the dye of the union's glass to its own.
  static List<double> _dyeOf(_Piece p, List<double> own) {
    final from = p.dyeFrom, t = p.dyeOwn;
    if (from == null || t >= 1) return own;
    return [
      for (var k = 0; k < own.length; k++) from[k] + (own[k] - from[k]) * t,
    ];
  }

  // The one all take their look from: the one that is on its way to another, if any is, as a sheet's is on its way into a button's.
  static GlassLayer _lead(List<_Piece> pieces) => pieces
      .firstWhere((p) => p.layer.before != null, orElse: () => pieces.first)
      .layer;

  // The boxes words lie in on each piece, where [into] draws it: at most six, as GlassLaws.words keeps them.
  static List<Rect> _words(
    List<_Piece> pieces,
    Rect Function(_Piece piece) into,
    GlassLaws Function(GlassLayer layer) of,
  ) => fewestBoxes([
    for (final p in pieces)
      if (of(p.layer) case final laws when !laws.size.isEmpty)
        for (final w in laws.words) _into(w, laws.size, into(p)),
  ]);

  // The luminance of the ink of the words on the pieces, where all of it is light or all of it dark.
  static double? _ink(
    List<_Piece> pieces,
    GlassLaws Function(GlassLayer layer) of,
  ) {
    double? ink;
    for (final p in pieces) {
      final y = of(p.layer).wordInk;
      if (y == null) continue;
      if (ink != null && (ink > .5) != (y > .5)) return null;
      ink ??= y;
    }
    return ink;
  }

  // [box], on glass of [size], where that glass is drawn as [to].
  static Rect _into(Rect box, Size size, Rect to) {
    final x = to.width / size.width, y = to.height / size.height;
    return Rect.fromLTRB(
      to.left + box.left * x,
      to.top + box.top * y,
      to.left + box.right * x,
      to.top + box.bottom * y,
    );
  }

  void _draw(
    GlassSlab slab,
    List<_Piece> pieces,
    double thickest,
    double thinnest,
    double spacing,
    GlassLaws Function(GlassLayer layer) of,
  ) {
    final look = of(_lead(pieces)),
        light = pieces.map((p) => p.light).reduce(math.max);
    if (pieces.length == 1) {
      final p = pieces.single,
          pose = p.pose,
          size = Size(p.now.width / pose.scaleX, p.now.height / pose.scaleY);
      final laws = GlassLaws(
        size: size,
        radius: p.radius / pose.scale,
        kind: look.kind,
        dark: look.dark,
        dense: look.dense,
        contrast: look.contrast,
        rounded: false,
        tint: look.tint,
        fade: look.fade,
        optics: look.optics,
        thickest: thickest,
        thinnest: thinnest,
        // What lies on glass that turns into other glass stays where it is, and so does what lies on the glass of a union.
        words: _words(
          [p, ...p.united],
          (q) => p.handed || p.stays
              ? q.rest.shift(-p.now.topLeft)
              : Offset.zero & size,
          of,
        ),
        wordInk: _ink([p, ...p.united], of),
        thin: look.thin,
        pane: look.pane,
        light: light,
        glass: look.glass,
        amount: look.amount,
        face: look.face,
      );
      slab.set(laws, p.now, dpr, pose: pose);
      return;
    }
    final rect = pieces
        .map((p) => p.now)
        .reduce((a, b) => a.expandToInclude(b));
    final laws = GlassLaws(
      size: rect.size,
      radius: pieces.first.radius,
      kind: look.kind,
      dark: look.dark,
      dense: look.dense,
      contrast: look.contrast,
      rounded: false,
      optics: look.optics,
      thickest: thickest,
      thinnest: thinnest,
      words: _words(
        [
          for (final p in pieces) ...[p, ...p.united],
        ],
        (p) => (p.handed || p.stays ? p.rest : p.now).shift(-rect.topLeft),
        of,
      ),
      wordInk: _ink([
        for (final p in pieces) ...[p, ...p.united],
      ], of),
      thin: look.thin,
      pane: look.pane,
      light: light,
      glass: look.glass,
      amount: look.amount,
      face: look.face,
    );
    slab.set(
      laws,
      rect,
      dpr,
      spacing: spacing,
      melt: melt,
      pose: GlassPose(
        through: pieces.map((p) => p.pose.through).reduce(math.max),
      ),
      pieces: [
        for (final p in pieces)
          GlassLaws.piece(
            middle: (p.now.center - rect.topLeft) * dpr,
            size:
                Size(
                  p.now.width * p.pose.scale / p.pose.scaleX,
                  p.now.height * p.pose.scale / p.pose.scaleY,
                ) *
                dpr,
            radius: p.radius * dpr,
            reach: p.reach,
            pose: p.pose,
            own: p.pose.scale * dpr,
            dye: _dyeOf(p, of(p.layer).dye),
            // Along a thread the tint reaches half as far as the spacing grew past its rest: past the middle of the longest thread drawn.
            thread: math.max(spacing - _rest, 0) / 2 * dpr,
          ),
      ],
    );
  }

  /// Draws [layer] with what is on it, and before the first piece of each drop the glass of all its pieces.
  void draw(ui.SceneBuilder builder, GlassLayer layer) {
    final piece = _pieces[layer];
    if (piece == null) return;
    final drop = piece.drop, first = identical(drop.at, piece);
    void both() {
      if (first) _drawDrop(builder, drop, piece.toGroup);
      _drawContent(builder, piece);
    }

    if (builder is! PageRecorder) return both();
    if (first) drop.slab.prepare(builder);
    final r = MatrixUtils.transformRect(wayUp(this, builder.page), piece.now),
        k = builder.page.dpr,
        own = Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    builder.glass(
      !first
          ? own
          : piece.giver
          ? drop.slab.box(builder.page).expandToInclude(own)
          : drop.slab.box(builder.page),
      both,
    );
  }

  /// The glass that [layer] is part of once more, for what lies on it in a layer of its own.
  void addGlass(ui.SceneBuilder builder, GlassLayer layer) {
    final piece = _pieces[layer];
    if (piece == null) return;
    final turned = _turned;
    if (turned != null) {
      forOneFrame(builder, builder.pushTransform(turned.storage));
    }
    _drawDrop(builder, piece.drop, piece.toGroup);
    if (turned != null) builder.pop();
  }

  // While what lies on a piece is drawn larger, smaller or beside its place: the way back from there.
  Matrix4? _turned;

  void _drawDrop(ui.SceneBuilder builder, _Drop drop, Matrix4 toGroup) {
    final alpha = (255 * drop.fade).round();
    if (alpha == 0) return;
    final moved = !toGroup.isIdentity();
    if (moved) {
      forOneFrame(
        builder,
        builder.pushTransform(Matrix4.inverted(toGroup).storage),
      );
    }
    if (alpha < 255) forOneFrame(builder, builder.pushOpacity(alpha));
    drop.slab.draw(builder);
    if (alpha < 255) builder.pop();
    if (moved) builder.pop();
  }

  // What is on the glass goes with it, and sharpens as it arrives. While glass comes, goes or changes its shape, what lies on it is cut at its
  // outline, as Apple's is; glass that has turned into other glass is cut at the outline of that. At rest nothing is cut.
  //
  // Words and fills that are a step from the glass under them ([GlassToned]) are left out of its layer and its blur, and added after it on
  // the glass itself, at its strength: a layer starts from nothing, and a step there would be a step from nothing.
  void _drawContent(ui.SceneBuilder builder, _Piece piece) {
    final alpha = (255 * piece.strength).round();
    // A piece without any room has nothing to show.
    if (alpha == 0 || piece.rest.isEmpty) return;
    final blur = Soft.points(piece.soft),
        a = piece.rest,
        b = piece.now,
        by = math.min(b.width / a.width, b.height / a.height),
        sign = piece.presence?.sign ?? (scale: 1.0, about: Offset.zero),
        k = by * sign.scale,
        middle = b.center + sign.about * (by - k),
        cut = piece.giver ? (piece.unitedTo ?? piece.host!) : piece,
        toned = piece.layer.toned;
    var pushed = 0;
    // What lies on a union's glass is cut by none of it.
    if (piece.unitedTo == null &&
        (piece.changing || cut.changing || piece.guests.isNotEmpty)) {
      final m = Matrix4.inverted(piece.toGroup),
          box = MatrixUtils.transformRect(m, cut.now),
          corner = Radius.circular(cut.radius / piece.scale);
      if (Squircle.round || cut.radius >= cut.now.shortestSide / 2 - .01) {
        forOneFrame(
          builder,
          builder.pushClipRRect(
            Squircle.edge(RRect.fromRectAndRadius(box, corner)),
            clipBehavior: Clip.antiAlias,
          ),
        );
      } else {
        forOneFrame(
          builder,
          builder.pushClipRSuperellipse(
            RSuperellipse.fromRectAndRadius(box, corner),
            clipBehavior: Clip.antiAlias,
          ),
        );
      }
      pushed++;
    }
    final faded = alpha < 255;
    if (faded) forOneFrame(builder, builder.pushOpacity(alpha));
    final m = piece.toGroup,
        to = (a != b || k != 1) && !piece.handed && !piece.stays
            ? (Matrix4.inverted(m)
                ..multiply(
                  Matrix4.diagonal3Values(k, k, 1)..setTranslationRaw(
                    middle.dx - a.center.dx * k,
                    middle.dy - a.center.dy * k,
                    0,
                  ),
                )
                ..multiply(m))
            : null;
    void moved(VoidCallback add) {
      if (to == null) return add();
      forOneFrame(builder, builder.pushTransform(to.storage));
      _turned = Matrix4.tryInvert(to);
      add();
      _turned = null;
      builder.pop();
    }

    final blurred = blur > .05, apart = toned && (faded || blurred);
    if (blurred) {
      forOneFrame(builder, builder.pushImageFilter(Soft.filter(blur)));
    }
    moved(() => piece.layer.addContent(builder, withToned: !apart));
    if (blurred) builder.pop();
    if (faded) builder.pop();
    if (apart) {
      GlassToneLayer.strength = alpha / 255;
      moved(() => piece.layer.addToned(builder));
      GlassToneLayer.strength = 1;
    }
    for (; pushed > 0; pushed--) {
      builder.pop();
    }
  }

  @override
  void dispose() {
    for (final s in _slabs) {
      s.dispose();
    }
    super.dispose();
  }
}
