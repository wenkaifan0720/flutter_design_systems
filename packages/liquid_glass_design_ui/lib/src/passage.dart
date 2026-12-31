import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'glass.dart';
import 'run.dart';
import 'tone.dart';
import 'soft.dart';

/// Glass that goes back into a [piece] of the page goes with it, as the page scrolls on meanwhile: shows its child as far from its place as the
/// piece lies from where it was, [from], when the glass turned back. That is found out as it is painted, once all of the page is laid out.
class GoesWith extends SingleChildRenderObjectWidget {
  /// Shows [child], which moves as [motion] says.
  const GoesWith({
    super.key,
    required this.motion,
    required this.piece,
    required this.from,
    super.child,
  });

  /// Tells of each step.
  final Listenable motion;

  /// What it goes back into; null where it doesn't.
  final ValueGetter<RenderBox?> piece;

  /// Where the top left corner of that was, as this one lies.
  final ValueGetter<Offset> from;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGoesWith(motion, piece, from);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGoesWith)
        ..motion = motion
        ..piece = piece
        ..from = from;
}

class _RenderGoesWith extends RenderProxyBox {
  _RenderGoesWith(this._motion, this.piece, this.from);

  ValueGetter<RenderBox?> piece;
  ValueGetter<Offset> from;

  Listenable _motion;
  set motion(Listenable value) {
    if (value == _motion) return;
    if (attached) _motion.removeListener(markNeedsPaint);
    _motion = value;
    if (attached) value.addListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _motion.removeListener(markNeedsPaint);
    super.detach();
  }

  Offset get _by => switch (piece()) {
    final box? when box.attached && box.hasSize =>
      MatrixUtils.transformPoint(box.getTransformTo(this), Offset.zero) -
          from(),
    _ => Offset.zero,
  };

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final by = _by;
    transform.translateByDouble(by.dx, by.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _by,
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, offset + _by);
}

/// Carries a sheet or a page out of what asked for it and back: out of the glass of a button, or out of a card. All rects are in the overlay.
abstract class Passage extends ChangeNotifier {
  /// Whether it is asked to be open.
  bool get asked;

  /// Whether nothing of it is left.
  bool get gone;

  /// Whether it is open and has come to rest.
  bool get resting;

  /// Where it is, a finger's pull left out.
  Rect get free;

  /// Where it is.
  Rect get rect {
    final at = free, size = at.size * pulledScale;
    return Offset(at.center.dx - size.width / 2, at.top + lowered) & size;
  }

  /// Where it lies at rest.
  Rect get goal;

  /// The radius of its corners when they are [end] at rest.
  double radius(double end);

  /// Opens out of [from].
  void unfold(Rect from, Moves moves);

  /// Goes back into where it came from, which lies at [to] now.
  void fold(Moves moves, {Rect? to});

  /// Fades where it is.
  void vanish(Moves moves);

  /// Where it will be at rest, found out in the layout.
  void place(Rect to);

  /// It rests [at] this place: from here it goes back.
  void put(Rect at);

  /// How many points a finger has pulled it down from its place, where [put] says it is by then: it gets smaller on the way, all of it, round
  /// the middle of its upper edge.
  double pulled = 0;

  /// How much of [pulled] isn't in where [put] or [place] says it is.
  double lowered = 0;

  /// How large it is for that, 1 at its place.
  // Apple's from 386 points wide is 343 after 90 points and 219 after 337, in a straight line all the way.
  double get pulledScale => math.max(1 - pulled / 780, .3);

  /// The finger has let go: it goes on from where it is and as large as it is.
  void letGo() {
    final at = rect;
    pulled = lowered = 0;
    put(at);
  }

  /// How what it carries is laid out for its place at rest, and where that is once its size is known. Told in the layout, before what it
  /// carries is laid out.
  abstract PassageRoom room;

  /// How much there is of what it carries, 0 to 1.
  double get carriedShare;

  /// How what it carries, as large as [size] at rest, is shown on the glass now.
  Carried carry(Size size);
}

/// See [Passage.carry]: where its corner is on the glass, how large it is, and how blurred.
typedef Carried = ({Offset at, double scale, double blur});

/// See [Passage.room].
typedef PassageRoom = ({BoxConstraints box, Offset Function(Size size) at});

/// The room of what hasn't been laid out yet.
final PassageRoom noRoom = (
  box: const BoxConstraints(),
  at: (_) => Offset.zero,
);

/// What a [Passage] carries: laid out for its place at rest and shown as that says.
class CarriedWords extends SingleChildRenderObjectWidget {
  /// Shows [child] as [passage] says: build it anew as that moves.
  const CarriedWords({
    super.key,
    required this.passage,
    this.ground,
    super.child,
  });

  /// How it moves; null at rest, when [child] lies there as it is.
  final Passage? passage;

  /// What lies between the glass and [child] on the way, as much of it as there is of that.
  final CustomPainter? ground;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCarried(passage, ground);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderCarried).update(passage, ground);
}

class _RenderCarried extends RenderProxyBox {
  _RenderCarried(this._passage, this._ground);

  Passage? _passage;
  CustomPainter? _ground;

  void update(Passage? passage, CustomPainter? ground) {
    final was = _passage;
    _passage = passage;
    _ground = ground;
    if (passage == null && was == null) return;
    markNeedsLayout();
    markNeedsPaint();
    if (passage == null || was == null) markNeedsCompositingBitsUpdate();
  }

  @override
  void performLayout() {
    final passage = _passage;
    if (passage == null) return super.performLayout();
    final (:box, :at) = passage.room;
    final child = this.child!..layout(box, parentUsesSize: true),
        to = at(child.size) & child.size;
    // On its way back it goes on from where it was, whatever its room does.
    if (passage.pulled > 0 && passage.resting) {
      passage.put(to);
    } else if (passage.asked) {
      passage.place(to);
    }
    size = constraints.constrain(passage.rect.size);
  }

  Matrix4 _turn(Passage passage) {
    final c = passage.carry(child!.size);
    return Matrix4.translationValues(c.at.dx, c.at.dy, 0)
      ..scaleByDouble(c.scale, c.scale, 1, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_passage case final passage?) transform.multiply(_turn(passage));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _passage == null ? null : _turn(_passage!),
        position: position,
        hitTest: (result, at) => child?.hitTest(result, position: at) ?? false,
      );

  @override
  bool get alwaysNeedsCompositing => _passage != null;

  final _layer = LayerHandle<_CarriedLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    final passage = _passage;
    if (passage == null) {
      _layer.layer = null;
      return super.paint(context, offset);
    }
    context.pushLayer(
      (_layer.layer ??= _CarriedLayer())
        ..share = passage.carriedShare
        ..blur = Soft.points(passage.carry(child!.size).blur),
      (context, offset) {
        if (_ground case final ground?) {
          final canvas = context.canvas
            ..save()
            ..translate(offset.dx, offset.dy);
          ground.paint(canvas, size);
          canvas.restore();
        }
        context.pushTransform(true, offset, _turn(passage), super.paint);
      },
      offset,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

// Fades and blurs what is carried. A field's fill and toned words are a step from the glass under them, which a layer of their own would
// part them from: it starts from that glass, which shows as it is where it lies on itself.
class _CarriedLayer extends OwnWordsLayer {
  double share = 1, blur = 0;

  int get _alpha => (255 * share).round();

  @override
  bool get draws => _alpha < 255 || blur > 0;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) =>
      draws ? withToned(() => _draw(builder)) : addChildrenToScene(builder);

  void _draw(ui.SceneBuilder builder) {
    final alpha = _alpha;
    if (alpha == 0) return;
    if (alpha < 255) forOneFrame(builder, builder.pushOpacity(alpha));
    if (blur > 0) {
      forOneFrame(builder, builder.pushImageFilter(Soft.filter(blur)));
    }
    GlassLayer.under(this)?.addGlass(builder);
    addChildrenToScene(builder);
    if (blur > 0) builder.pop();
    if (alpha < 255) builder.pop();
  }
}
