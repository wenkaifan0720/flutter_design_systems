import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'card_shape.dart';
import 'glass.dart';
import 'group.dart';
import 'programs.dart';
import 'squircle.dart';

/// Says what outline a box of an app's own has, so that what lies in it can have corners that follow it: a [GlassConcentricClip], and glass,
/// a button or a card with a [GlassShape.concentric]. It draws nothing.
///
/// A [GlassCard], a row's card in a [GlassListSection], a [GlassSheet], a [GlassPopover] and a [GlassHoverCard] say it themselves, and so does the
/// page, where the platform tells how round the screen's corners are. A piece of [Glass] doesn't: put this into it where that is wanted.
///
/// ```dart
/// DecoratedBox(
///   decoration: ShapeDecoration(color: tone, shape: GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.circular(40))),
///   child: GlassContainerShape(
///     shape: const GlassShape.rounded(40),
///     // 12 points in, its corners are 28 round.
///     child: Padding(padding: const EdgeInsets.all(12), child: GlassConcentricClip(child: photo)),
///   ),
/// )
/// ```
class GlassContainerShape extends StatelessWidget {
  /// Says that the box of [child] has the outline [shape].
  const GlassContainerShape({
    super.key,
    required this.shape,
    required this.child,
  });

  /// The outline of the box.
  final GlassShape shape;

  /// What is in the box.
  final Widget child;

  @override
  Widget build(BuildContext context) => placed(
    shape,
    without: GlassShape.rounded(shape.radius ?? 0),
    builder: (shape) => ShapeHolder(shape: shape, child: child),
  );
}

/// Cuts [child] to corners that follow those of what holds it, as a picture on a card has them.
///
/// Each corner is as round as the container's there less the distance to the container's sides, the larger of the two: 8 points inside a card
/// of 26 it is 18, and in the middle of the card it isn't round at all. What the containers are, and how an app names one of its own, says
/// [GlassContainerShape]. Glass, buttons and cards take the same corners as their [GlassShape.concentric].
///
/// ```dart
/// GlassCard(
///   padding: const EdgeInsets.all(8),
///   child: GlassConcentricClip(child: Image.asset('ridge.jpg')),
/// )
/// ```
class GlassConcentricClip extends SingleChildRenderObjectWidget {
  /// Cuts [child].
  const GlassConcentricClip({
    super.key,
    this.minimum = 0,
    this.uniform = false,
    super.child,
  });

  /// The least a corner is round, also where nothing holds it.
  final double minimum;

  /// Whether all four are as round as the roundest.
  final bool uniform;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderConcentricClip(minimum, uniform)..scrolls = _scrolls(context);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderConcentricClip)
        ..scrolls = _scrolls(context)
        ..update(minimum, uniform);
}

/// [placed] for a part of glass: in a [GlassGroup] it has one radius for all four corners, that of the roundest.
Widget placedGlass(
  BuildContext context,
  GlassShape shape, {
  GlassShape without = const GlassShape.capsule(),
  required Widget Function(GlassShape shape) builder,
}) => placed(
  shape,
  without: without,
  uniform:
      shape.concentric &&
      context.findAncestorWidgetOfExactType<GlassGroup>() != null,
  builder: builder,
);

/// Gives [builder] the outline a part has where it lies: [shape] itself, or, where that is concentric, one that follows what holds the part. Where
/// nothing does it is [without], the part's own, unless [shape] has a least radius. What [builder] returns has the size of the part.
Widget placed(
  GlassShape shape, {
  required GlassShape without,
  bool uniform = false,
  required Widget Function(GlassShape shape) builder,
}) => shape.concentric
    ? _Placed(
        shape,
        without: shape.radius == null
            ? without
            : GlassShape.rounded(shape.radius!),
        uniform: uniform || shape.uniform,
        builder: builder,
      )
    : builder(shape);

/// [shape] for what opens over the page and lies in nothing: a concentric one is only its least radius, and null, for the part's own, without.
GlassShape? alone(GlassShape? shape) => switch (shape) {
  GlassShape(concentric: true, :final radius?) => GlassShape.rounded(radius),
  GlassShape(concentric: true) => null,
  _ => shape,
};

class _Placed extends StatefulWidget {
  const _Placed(
    this.asked, {
    required this.without,
    required this.uniform,
    required this.builder,
  });

  final GlassShape asked, without;
  final bool uniform;
  final Widget Function(GlassShape shape) builder;

  @override
  State<_Placed> createState() => _PlacedState();
}

class _PlacedState extends State<_Placed> {
  late PlacedShape _shape = PlacedShape._(widget.without);

  @override
  void didUpdateWidget(_Placed old) {
    super.didUpdateWidget(old);
    if (widget.without != old.without) {
      _shape.place.dispose();
      _shape = PlacedShape._(widget.without);
    }
  }

  @override
  void dispose() {
    _shape.place.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PlaceBox(
    place: _shape.place,
    least: widget.asked.radius ?? 0,
    uniform: widget.uniform,
    child: widget.builder(_shape),
  );
}

/// An outline that follows what holds the part it is of. It is worked out when it is read, which is while the part is painted.
class PlacedShape extends GlassShape {
  PlacedShape._(this.without) : super.capsule();

  /// The outline where nothing holds the part.
  final GlassShape without;

  /// Where the part is; it tells when the outline has changed though the part itself has not.
  final place = ShapePlace();

  @override
  double? get radius => switch (place.corners) {
    final c? => math.max(c.topLeft.x, c.topRight.x),
    null => without.radius,
  };

  @override
  double? get bottom => switch (place.corners) {
    final c? => math.max(c.bottomLeft.x, c.bottomRight.x),
    null => without.bottom,
  };

  @override
  BorderRadius cornersOn(Size size) {
    final now = place.corners;
    if (now == null) return without.cornersOn(size);
    final most = Radius.circular(size.shortestSide / 2);
    Radius at(Radius r) => r.x > most.x ? most : r;
    return BorderRadius.only(
      topLeft: at(now.topLeft),
      topRight: at(now.topRight),
      bottomLeft: at(now.bottomLeft),
      bottomRight: at(now.bottomRight),
    );
  }

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}

/// See [PlacedShape.place].
class ShapePlace extends ChangeNotifier {
  _RenderPlaceBox? _box;

  /// The four corners; null where nothing holds the part.
  BorderRadius? get corners => _box?.corners;

  void _tell() => notifyListeners();
}

/// What tells that [shape] has another outline though it is the same shape; null for one that never does.
Listenable? changesOf(GlassShape shape) => switch (shape) {
  PlacedShape(:final place) => place,
  CardShape(:final shape) => changesOf(shape),
  _ => null,
};

/// Cuts [child], what lies on a glass, to its [shape].
class ShapeCut extends StatelessWidget {
  /// Cuts to [shape].
  const ShapeCut({
    super.key,
    required this.shape,
    this.clipBehavior = Clip.antiAlias,
    this.child,
  });

  /// The outline.
  final GlassShape shape;

  /// How it cuts.
  final Clip clipBehavior;

  /// What it cuts.
  final Widget? child;

  @override
  Widget build(BuildContext context) => Squircle.round
      ? RoundClip(
          clipper: _ShapeBox(shape),
          clipBehavior: clipBehavior,
          child: child,
        )
      : ClipPath(
          clipper: _ShapeClip(shape),
          clipBehavior: clipBehavior,
          child: child,
        );
}

class _ShapeClip extends CustomClipper<Path> {
  _ShapeClip(this.shape) : super(reclip: changesOf(shape));

  final GlassShape shape;

  @override
  Path getClip(Size size) => shape.path(Offset.zero & size);

  @override
  bool shouldReclip(_ShapeClip old) => old.shape != shape;
}

class _ShapeBox extends CustomClipper<RRect> {
  _ShapeBox(this.shape) : super(reclip: changesOf(shape));

  final GlassShape shape;

  @override
  RRect getClip(Size size) => Squircle.rounded(
    shape.cornersOn(size).toRSuperellipse(Offset.zero & size),
  );

  @override
  bool shouldReclip(_ShapeBox old) => old.shape != shape;

  // The widget makes one at every build.
  @override
  bool operator ==(Object other) => other is _ShapeBox && other.shape == shape;

  @override
  int get hashCode => shape.hashCode;
}

/// The outline of what holds [child], for the parts in it: null where it isn't known, as a screen's, and the parts then have their own. Its widgets
/// need not build again for a new one.
class ShapeHolder extends SingleChildRenderObjectWidget {
  /// Says it.
  const ShapeHolder({super.key, required this.shape, super.child});

  /// The outline.
  final GlassShape? shape;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHolder(shape);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHolder).shape = shape;
}

/// The page or the app, with the round corners of the screen it fills, where the platform tells them.
class ScreenHolder extends StatelessWidget {
  /// Holds [child].
  const ScreenHolder({super.key, required this.child});

  /// What fills the screen.
  final Widget child;

  @override
  Widget build(BuildContext context) => ShapeHolder(
    shape: switch (MediaQuery.maybeDisplayCornerRadiiOf(context)) {
      final corners? => _Screen(corners, MediaQuery.sizeOf(context)),
      null => null,
    },
    child: child,
  );
}

// The screen's outline, on what is as large as the screen.
class _Screen extends GlassShape {
  const _Screen(this.corners, this.screen) : super.capsule();

  final BorderRadius corners;
  final Size screen;

  bool fits(Size size) =>
      (size.width - screen.width).abs() < .5 &&
      (size.height - screen.height).abs() < .5;

  @override
  BorderRadius cornersOn(Size size) => corners;

  @override
  bool operator ==(Object other) =>
      other is _Screen && other.corners == corners && other.screen == screen;

  @override
  int get hashCode => Object.hash(corners, screen);
}

class _RenderHolder extends RenderProxyBox {
  _RenderHolder(this._shape);

  GlassShape? _shape;
  set shape(GlassShape? value) {
    if (value == _shape) return;
    if (attached) _changes?.removeListener(_tell);
    _shape = value;
    if (attached) _changes?.addListener(_tell);
    _tell();
  }

  Listenable? get _changes => switch (_shape) {
    final shape? => changesOf(shape),
    null => null,
  };

  // The parts in it whose corners follow it.
  final _parts = <_Follows>{};

  void _tell() {
    for (final part in _parts) {
      part.heldAnew();
    }
  }

  BorderRadius? get corners => switch (_shape) {
    null => null,
    final _Screen screen when !screen.fits(size) => null,
    final shape => shape.cornersOn(size),
  };

  Size? _was;

  // The parts may be painted on their own, and then don't hear that it has grown round them.
  @override
  void performLayout() {
    super.performLayout();
    if (size != _was) _tell();
    _was = size;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _changes?.addListener(_tell);
  }

  @override
  void detach() {
    _changes?.removeListener(_tell);
    super.detach();
  }
}

// What the scroll views round a part tell as they scroll, the nearest first.
List<Listenable> _scrolls(BuildContext context) {
  final all = <Listenable>[];
  var view = Scrollable.maybeOf(context);
  while (view != null) {
    all.add(view.position);
    view = view.context.findAncestorStateOfType<ScrollableState>();
  }
  return all;
}

// A part whose corners follow what holds it.
mixin _Follows on RenderProxyBox {
  _RenderHolder? _holder;

  // Of the scroll views round it, those that move it within its holder. A row is moved without being painted, so it has to hear of that.
  var _heard = const <Listenable>[];
  var _within = 0;

  List<Listenable> _all = const [];
  set scrolls(List<Listenable> value) {
    if (listEquals(value, _all)) return;
    _all = value;
    if (attached) _hear();
  }

  void _hear() {
    for (final view in _heard) {
      view.removeListener(heldAnew);
    }
    _heard = [..._all.take(_within)];
    for (final view in _heard) {
      view.addListener(heldAnew);
    }
  }

  double get least;
  bool get uniform;

  // What holds it is another size, or has another outline.
  void heldAnew();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var o = parent, within = 0;
    while (o != null && o is! _RenderHolder) {
      within += switch (o) {
        // It scrolls both ways, by a view for each.
        RenderTwoDimensionalViewport() => 2,
        RenderAbstractViewport() => 1,
        _ => 0,
      };
      o = o.parent;
    }
    _holder = (o as _RenderHolder?)?.._parts.add(this);
    _within = o == null ? 0 : within;
    _hear();
  }

  @override
  void detach() {
    _holder?._parts.remove(this);
    _holder = null;
    _within = 0;
    _hear();
    super.detach();
  }

  BorderRadius? get corners {
    final holder = _holder;
    if (holder == null || !holder.hasSize || !hasSize) return null;
    final round = holder.corners;
    if (round == null) return null;
    if (size.isEmpty) return BorderRadius.zero;
    final box = MatrixUtils.transformRect(
      getTransformTo(holder),
      Offset.zero & size,
    );
    // Drawn smaller or larger, its own points are that much more or fewer.
    final scale = box.width / size.width,
        most = size.shortestSide / 2,
        left = box.left,
        top = box.top,
        right = holder.size.width - box.right,
        bottom = holder.size.height - box.bottom;
    double at(Radius round, double across, double down) {
      final r = math.max((round.x - math.max(across, down)) / scale, least);
      // To a hundredth, so that a sum of places that comes out otherwise by a hair is no other corner.
      return r.isFinite ? (math.min(r, most) * 100).roundToDouble() / 100 : 0;
    }

    var a = at(round.topLeft, left, top),
        b = at(round.topRight, right, top),
        c = at(round.bottomLeft, left, bottom),
        d = at(round.bottomRight, right, bottom);
    if (uniform) a = b = c = d = math.max(math.max(a, b), math.max(c, d));
    return BorderRadius.only(
      topLeft: Radius.circular(a),
      topRight: Radius.circular(b),
      bottomLeft: Radius.circular(c),
      bottomRight: Radius.circular(d),
    );
  }
}

class _PlaceBox extends SingleChildRenderObjectWidget {
  const _PlaceBox({
    required this.place,
    required this.least,
    required this.uniform,
    super.child,
  });

  final ShapePlace place;
  final double least;
  final bool uniform;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlaceBox(place, least, uniform)..scrolls = _scrolls(context);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPlaceBox)
        ..scrolls = _scrolls(context)
        ..update(place, least, uniform);
}

class _RenderPlaceBox extends RenderProxyBox with _Follows {
  _RenderPlaceBox(this._place, this.least, this.uniform) {
    _place._box = this;
  }

  ShapePlace _place;
  @override
  double least;
  @override
  bool uniform;

  void update(ShapePlace place, double least, bool uniform) {
    if (place != _place) {
      if (_place._box == this) _place._box = null;
      _place = place.._box = this;
      _painted = null;
    }
    if (least == this.least && uniform == this.uniform) return;
    this
      ..least = least
      ..uniform = uniform;
    heldAnew();
  }

  @override
  void heldAnew() {
    markNeedsPaint();
    _place._tell();
  }

  // The corners it was last painted with.
  (BorderRadius?,)? _painted;

  // Moved within what holds it, glass in it is not painted again by itself: it is in the next frame.
  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final now = (corners,), was = _painted;
    _painted = now;
    if (was == null || was == now) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _place._box == this) _place._tell();
    });
  }

  @override
  void dispose() {
    if (_place._box == this) _place._box = null;
    super.dispose();
  }
}

class _RenderConcentricClip extends RenderProxyBox with _Follows {
  _RenderConcentricClip(this.least, this.uniform);

  @override
  double least;
  @override
  bool uniform;

  void update(double least, bool uniform) {
    if (least == this.least && uniform == this.uniform) return;
    this
      ..least = least
      ..uniform = uniform;
    heldAnew();
  }

  @override
  void heldAnew() => markNeedsPaint();

  BorderRadius get _corners =>
      corners ?? BorderRadius.circular(math.min(least, size.shortestSide / 2));

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _corners.toRRect(Offset.zero & size).contains(position) &&
      super.hitTest(result, position: position);

  @override
  Rect? describeApproximatePaintClip(RenderObject child) => Offset.zero & size;

  final _cut = RoundCut();

  @override
  void dispose() {
    _cut.clear();
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      return;
    }
    final box = Offset.zero & size, round = _corners;
    if (GlassPrograms.withoutWasm || Squircle.round) {
      return _cut.paint(
        context,
        offset,
        round.toRRect(box),
        super.paint,
        composited: needsCompositing,
      );
    }
    layer = round == BorderRadius.zero
        ? context.pushClipRect(
            needsCompositing,
            offset,
            box,
            super.paint,
            oldLayer: switch (layer) {
              final ClipRectLayer old => old,
              _ => null,
            },
          )
        : context.pushClipRSuperellipse(
            needsCompositing,
            offset,
            box,
            round.toRSuperellipse(box),
            super.paint,
            oldLayer: switch (layer) {
              final ClipRSuperellipseLayer old => old,
              _ => null,
            },
          );
  }
}
