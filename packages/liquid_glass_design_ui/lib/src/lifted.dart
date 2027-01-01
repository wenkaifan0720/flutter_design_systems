import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show Drag;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'over_all.dart' show placeOver;
import 'squircle.dart';

/// Where what a context menu lifts is: set as the menu is laid out, read as it is painted. Both in the same coordinates.
class LiftedSpot {
  /// Where it is now.
  Rect box = Rect.zero;

  /// Where it stands once it is there.
  Rect place = Rect.zero;

  /// How much smaller than laid out it stands there, for a menu that needs the room.
  double less = 1;
}

/// How much larger than in the page a lifted thing is, where the room allows it.
const liftedBy = 206 / 180;

// Read off Apple's film. Coming, a preview is .27 there when its box is .43 of its way, .55 at .58, .72 at .7 and .88 at .88. Going, it is .88
// there at .86, .67 at .7, .37 at .54 and gone at .4. The menu comes and goes with it.
/// How strong the preview and the menu are once they have come [v] of their way.
double liftComes(double v) =>
    1 - math.pow(1 - ((v - .3) / .7).clamp(0.0, 1.0), 1.6).toDouble();

/// How much of that is left with [way] of the way back before them.
double liftStays(double way) => ((way - .35) / .55).clamp(0.0, 1.0);

/// Paints the shadow round what a finger holds, or a menu lifts, [strength] of it. There is none under it, where a preview may still be
/// see-through.
void paintLiftShadow(Canvas canvas, Path outline, double strength) {
  if (strength <= 0) return;
  final shadow = BoxShadow(
    color: const Color(0xFF000000).withValues(alpha: .3 * strength),
    blurRadius: 34,
  );
  LayerCut.outside(
    canvas,
    outline.getBounds().inflate(80),
    outline,
    () => canvas.drawPath(outline, shadow.toPaint()),
  );
}

/// That shadow behind what a finger holds, as [grown] goes from 0 to 1.
class HoldShadow extends CustomPainter {
  /// Creates it.
  HoldShadow(this.grown, this.shape, this.way) : super(repaint: grown);

  /// How far the hold has come.
  final Animation<double> grown;

  /// What is held has this outline.
  final ShapeBorder shape;

  /// For [shape].
  final TextDirection way;

  @override
  void paint(Canvas canvas, Size size) => paintLiftShadow(
    canvas,
    shape.getOuterPath(Offset.zero & size, textDirection: way),
    grown.value,
  );

  @override
  bool shouldRepaint(HoldShadow old) =>
      old.grown != grown || old.shape != shape || old.way != way;
}

/// The rows of a menu under a preview that leaves them too little room, as Apple's: a finger that moves them up makes the preview smaller, until
/// the whole menu is in sight, and the next one scrolls them. Down it is the other way round: once they are at their first row, the preview
/// gets its size back. No finger does both.
class GivingScroll extends ScrollController {
  /// Creates it.
  GivingScroll(this.given, this.most);

  /// How much of [most] the preview has given: 0 none, 1 all.
  final AnimationController given;

  /// How many points the preview can give.
  final double Function() most;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _GivingPosition(
    this,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _GivingPosition extends ScrollPositionWithSingleContext {
  _GivingPosition(
    this.of, {
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final GivingScroll of;

  // Whether the finger that is down moves the preview, and how far up it has moved.
  bool? _ours;
  double _up = 0;

  // Whether the preview is what moves, up or down.
  bool _gives(bool up) =>
      of.most() > 0 &&
      (up
          ? of.given.value < 1
          : of.given.value > 0 && pixels <= minScrollExtent);

  @override
  Drag drag(DragStartDetails details, VoidCallback dragCancelCallback) {
    _ours = null;
    return super.drag(details, dragCancelCallback);
  }

  @override
  void applyUserOffset(double delta) {
    final most = of.most();
    if (_ours == null) {
      _ours = _gives(delta < 0);
      _up = of.given.value * most;
    }
    // The rows hear that the finger moves them, also where they are at an end, and doesn't choose one.
    notifyListeners();
    if (!_ours!) return super.applyUserOffset(delta);
    _up -= delta;
    // Past the end it gives way less and less, 17 points for 140, as Apple's.
    final past = _up - most;
    of.given.value =
        (past <= 0 ? math.max(0, _up) : most + 22.3 * past / (past + 40.5)) /
        most;
  }

  @override
  void pointerScroll(double delta) {
    if (!_gives(delta > 0)) return super.pointerScroll(delta);
    of.given.value = (of.given.value + delta / of.most()).clamp(0.0, 1.0);
  }

  // Let go half way it goes on to the end that is nearer, or the way it was thrown.
  @override
  void goBallistic(double velocity) {
    if (_ours ?? false) {
      _ours = null;
      final at = of.given.value;
      if (at != 0 && at != 1) {
        final to = at > 1 || (velocity.abs() > 200 ? velocity > 0 : at > .5);
        of.given.animateWith(
          SpringSimulation(
            SpringDescription.withDurationAndBounce(
              duration: const Duration(milliseconds: 350),
            ),
            at,
            to ? 1 : 0,
            at > 1 ? 0 : velocity / of.most(),
            snapToEnd: true,
          ),
        );
      }
      velocity = 0;
    }
    super.goBallistic(velocity);
  }
}

/// The two things in a [LiftedBox].
enum LiftedPart {
  /// What the finger held.
  held,

  /// What is shown in its place.
  preview,
}

/// Builds and lays out a preview while a finger still holds what it is of, so that its pictures are there as it flies.
///
/// It is drawn as a speck of 2 points at [at], a 255th strong: the first drawing of a large picture takes long, and is over then.
class LiftAhead extends SingleChildRenderObjectWidget {
  /// Creates it.
  const LiftAhead({
    super.key,
    required this.at,
    required this.most,
    super.child,
  });

  /// Where the speck is.
  final Offset at;

  /// How large the preview may be.
  final BoxConstraints most;

  @override
  RenderLiftAhead createRenderObject(BuildContext context) =>
      RenderLiftAhead(this);

  @override
  void updateRenderObject(BuildContext context, RenderLiftAhead renderObject) =>
      renderObject.update(this);
}

/// Paints a [LiftAhead].
class RenderLiftAhead extends RenderProxyBox {
  /// Creates it.
  RenderLiftAhead(this._of);

  LiftAhead _of;

  /// Takes over what the widget says now.
  void update(LiftAhead of) {
    if (of.most != _of.most) markNeedsLayout();
    _of = of;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void performLayout() {
    child?.layout(_of.most, parentUsesSize: true);
    size = constraints.biggest;
  }

  double get _scale => 2 / math.max(child!.size.longestSide, 2);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || child.size.isEmpty) return;
    context.pushOpacity(
      offset + _of.at,
      1,
      (context, at) => context.pushTransform(
        true,
        at,
        Matrix4.diagonal3Values(_scale, _scale, 1),
        (context, at) => context.paintChild(child, at),
      ),
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) => transform
    ..translateByDouble(_of.at.dx, _of.at.dy, 0, 1)
    ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {}
}

// Measured on Apple's: a preview comes out of a card and out of a list's row, and goes back.
/// What a context menu lifts on its way from its place in the page and back.
///
/// [held] and [preview] fly as one box. Both are as wide as the box and hang from its top, cut off at its foot; [held] goes out as
/// [preview] comes. Without a [preview], [held] stays and grows. Each is laid out once, at its own size, and only painted larger or smaller.
///
/// Where the picture of [preview] isn't there yet, [held] fills the box, and goes once it is.
class LiftedBox
    extends SlottedMultiChildRenderObjectWidget<LiftedPart, RenderBox> {
  /// Creates it.
  const LiftedBox({
    super.key,
    required this.animation,
    required this.spot,
    required this.rest,
    required this.going,
    required this.from,
    required this.shape,
    required this.came,
    this.stayed = false,
    this.gone = false,
    required this.held,
    this.preview,
  });

  /// How far it has come: 0 in its place in the page, 1 lifted.
  final Animation<double> animation;

  /// Where it is.
  final LiftedSpot spot;

  /// How large [held] is in the page.
  final Size rest;

  /// Whether it goes back, and how far it had come when it began to.
  final bool going;

  /// See [going].
  final double from;

  /// Its outline.
  final ShapeBorder shape;

  /// How far a picture that was late has come over what was held; run forward from 0 when it is there.
  final AnimationController came;

  /// Whether what was held stayed in the page, and [held] is empty.
  final bool stayed;

  /// Whether a finger has carried it off: nothing of it is seen here then.
  final bool gone;

  /// What the finger held.
  final Widget held;

  /// What is shown in its place.
  final Widget? preview;

  @override
  Iterable<LiftedPart> get slots => LiftedPart.values;

  @override
  Widget? childForSlot(LiftedPart slot) => switch (slot) {
    LiftedPart.held => held,
    LiftedPart.preview => preview,
  };

  @override
  RenderLiftedBox createRenderObject(BuildContext context) =>
      RenderLiftedBox(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderLiftedBox renderObject) =>
      renderObject.update(this, Directionality.of(context));
}

/// Paints a [LiftedBox].
class RenderLiftedBox extends RenderBox
    with SlottedContainerRenderObjectMixin<LiftedPart, RenderBox> {
  /// Creates it.
  RenderLiftedBox(this._of, this._way);

  LiftedBox _of;
  TextDirection _way;

  /// Takes over what the widget says now.
  void update(LiftedBox of, TextDirection way) {
    if (of.rest != _of.rest) markNeedsLayout();
    if (attached && of.animation != _of.animation) {
      _of.animation.removeListener(markNeedsPaint);
      of.animation.addListener(markNeedsPaint);
    }
    _of = of;
    _way = way;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _of.animation.addListener(markNeedsPaint);
    _of.came.addListener(_comes);
  }

  @override
  void detach() {
    _of.animation.removeListener(markNeedsPaint);
    _of.came.removeListener(_comes);
    super.detach();
  }

  // Whether the preview was without its picture as it was lifted, and whether nothing told its size either. Seen as it is first painted, and
  // first laid out.
  bool? _late, _unsized;

  // How far the preview has come over what was held.
  double get _there => _late ?? _unsized ?? false ? _of.came.value : 1;

  void _comes() => _unsized ?? false ? markNeedsLayout() : markNeedsPaint();

  // Whether the preview is still without its picture: one that fills half of it or more, or all there is in it.
  bool get _waits {
    final preview = _preview!,
        half = preview.size.width * preview.size.height / 2;
    if (half == 0) return true;
    var missing = false, large = false, other = false;
    void look(RenderObject o) {
      if (o is RenderImage && o.image == null) {
        missing = true;
        large = large || o.size.width * o.size.height >= half;
      } else if (o is RenderImage || o is RenderParagraph) {
        other = true;
      }
      o.visitChildren(look);
    }

    look(preview);
    return missing && (large || !other);
  }

  // A picture that comes has a frame drawn, and is seen after it.
  void _watch() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!attached) return;
    _waits || _of.going ? _watch() : _of.came.forward();
  });

  RenderBox get _held => childForSlot(LiftedPart.held)!;
  RenderBox? get _preview => childForSlot(LiftedPart.preview);

  // Its parts are drawn see-through and at another size, each on a layer.
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void performLayout() {
    _held.layout(BoxConstraints.tight(_of.rest));
    final preview = _preview;
    if (preview == null) {
      size = constraints.biggest;
    } else {
      preview.layout(constraints, parentUsesSize: true);
      size = preview.size;
      _unsized ??= size.isEmpty;
      // Without a size it is lifted as what is held is without a preview.
      if (_unsized!) {
        size = Size.lerp(
          constraints.constrainSizeAndAttemptToPreserveAspectRatio(
            _of.rest * liftedBy,
          ),
          size,
          _there,
        )!;
      }
    }
  }

  // Coming, what was held is gone half way, as Apple's; going, it comes as the preview goes.
  double _leaves(double v) => 1 - ((v - .1) / .4).clamp(0.0, 1.0);

  /// How strong what was held and the preview are.
  (double, double) get strengths {
    final v = _of.animation.value.clamp(0.0, 1.0);
    if (_preview == null) return (1, 0);
    var held = _leaves(v), shown = liftComes(v);
    if (_of.going) {
      final stays = _of.from <= 0 ? 0.0 : liftStays(v / _of.from);
      held = 1 - (1 - _leaves(_of.from)) * stays;
      shown = liftComes(_of.from) * stays;
    }
    // What was held lies over a late preview, and goes as that has come.
    final there = _there;
    return _of.stayed
        ? (0, shown * there)
        : (1 + (held - 1) * there, there == 0 ? 0 : shown);
  }

  /// The box as it is seen now, from this object's own corner.
  Rect get seen => _of.spot.box.shift(-_of.spot.place.topLeft);

  double _scale(RenderBox child) {
    final box = _of.spot.box.size, size = child.size;
    if (size.isEmpty) return 1;
    final wide = box.width / size.width;
    return _late ?? false ? math.max(wide, box.height / size.height) : wide;
  }

  // Where it starts in the box: what is wider than it lies in its middle.
  double _left(RenderBox child) =>
      (_of.spot.box.width - child.size.width * _scale(child)) / 2;

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = seen.shift(offset);
    if (_of.gone || box.width <= 0 || box.height <= 0) return;
    if (_late == null) {
      _late = _preview != null && _waits;
      if (_late!) _watch();
    }
    final v = _of.animation.value.clamp(0.0, 1.0), preview = _preview;
    final (held, shown) = strengths;
    final inside = Offset.zero & box.size;
    // In its place in the page what was held has the corners it draws itself.
    final late = _late ?? false,
        shape = preview == null
            ? _of.shape.scale(_scale(_held) * math.min(1, 4 * v))
            : _of.shape.scale(_of.spot.less * (late ? math.min(1, 4 * v) : 1));
    paintLiftShadow(
      context.canvas,
      shape.getOuterPath(inside, textDirection: _way).shift(box.topLeft),
      preview == null ? v : v * math.max(shown, _of.stayed ? 0 : 1 - _there),
    );
    if (preview != null && shown > 0) {
      _part(context, box, shape, preview, shown, _shownCut);
    }
    if (held > 0) {
      _part(
        context,
        box,
        preview == null || late ? shape : null,
        _held,
        held,
        _heldCut,
      );
    }
  }

  final _shownCut = RoundCut(), _heldCut = RoundCut();

  @override
  void dispose() {
    _shownCut.clear();
    _heldCut.clear();
    super.dispose();
  }

  // [child] within [box], cut to [shape], or to the box alone.
  void _part(
    PaintingContext context,
    Rect box,
    ShapeBorder? shape,
    RenderBox child,
    double strength,
    RoundCut cut,
  ) {
    final scale = _scale(child),
        left = Offset(_left(child), 0),
        inside = Offset.zero & box.size;
    void sized(PaintingContext context, Offset at) {
      at += left;
      if ((scale - 1).abs() < 1e-4) return context.paintChild(child, at);
      context.pushTransform(
        true,
        at,
        Matrix4.diagonal3Values(scale, scale, 1),
        (context, at) => context.paintChild(child, at),
      );
    }

    void drawn(PaintingContext context, Offset at) => strength >= 1
        ? sized(context, at)
        : context.pushOpacity(at, (strength * 255).round(), sized);
    // As Squircle.round says; an outline of another kind an app gives.
    final corners = switch (shape) {
      null => BorderRadius.zero,
      RoundedSuperellipseBorder(:final borderRadius) ||
      RoundedRectangleBorder(:final borderRadius) => borderRadius.resolve(_way),
      _ => null,
    };
    if (Squircle.round && corners != null) {
      return cut.paint(
        context,
        box.topLeft,
        corners.toRRect(inside).scaleRadii(),
        drawn,
        composited: true,
      );
    }
    context.pushClipPath(
      true,
      box.topLeft,
      inside,
      shape?.getOuterPath(inside, textDirection: _way) ??
          (Path()..addRect(inside)),
      drawn,
    );
  }

  // What can be touched and heard: what is seen once it is there.
  RenderBox get _front => _preview ?? _held;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final box = seen, scale = _scale(child);
    transform
      ..translateByDouble(box.left + _left(child), box.top, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  bool hitTestSelf(Offset position) => seen.contains(position);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!seen.contains(position)) return false;
    final transform = Matrix4.identity();
    applyPaintTransform(_front, transform);
    return result.addWithPaintTransform(
      transform: transform,
      position: position,
      hitTest: (result, position) => _front.hitTest(result, position: position),
    );
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    // Asked while the page is built, what was held may be back there already.
    final front = _preview ?? childForSlot(LiftedPart.held);
    if (front != null) visitor(front);
  }
}

/// Keeps [child] on a layer of its own, whose picture [RenderKeptLayer.picture] gives.
class KeptLayer extends SingleChildRenderObjectWidget {
  /// Creates it.
  const KeptLayer({super.key, super.child});

  @override
  RenderKeptLayer createRenderObject(BuildContext context) => RenderKeptLayer();
}

/// See [KeptLayer].
class RenderKeptLayer extends RenderRepaintBoundary {
  /// What it showed last, also once something in it is to be painted anew; null before it has been painted.
  ui.Image? picture(double ratio) => switch (layer) {
    final OffsetLayer kept when hasSize && !size.isEmpty => kept.toImageSync(
      Offset.zero & size,
      pixelRatio: ratio,
    ),
    _ => null,
  };
}

/// What is left of something that is gone from the page with a menu open over it: its picture, which fades where it was.
///
/// Its entry lies over the page while the menu is open and draws nothing, so that the picture is there in the very frame the menu goes.
class Afterimage {
  /// Puts it over the others of [overlay], or in the [Afterimages] round [context].
  Afterimage(OverlayState overlay, BuildContext context)
    : _in = context.getInheritedWidgetOfExactType<_AfterimagesIn>()?.of {
    _in == null ? overlay.insert(_entry) : _in._add(this);
  }

  final _AfterimagesState? _in;
  late final _entry = OverlayEntry(
    builder: (_) => Positioned.fill(child: _view),
  );
  late final Widget _view = IgnorePointer(
    key: ObjectKey(this),
    child: ExcludeSemantics(child: _Afterimage(of: this)),
  );
  final _picture = ValueNotifier<ui.Image?>(null);
  bool _done = false;

  /// Shows [picture], and lets it fade.
  void show(ui.Image picture) => _picture.value = picture;

  /// Takes it back: what it is of is still there.
  void drop() {
    _picture.value?.dispose();
    _picture.value = null;
  }

  /// Ends it, at once.
  void remove() {
    if (_done) return;
    _done = true;
    _in == null
        ? (_entry
            ..remove()
            ..dispose())
        : _in._take(this);
    drop();
    _picture.dispose();
  }

  /// Ends it: once its picture has faded, or at once where it has none.
  void leave() {
    if (_picture.value == null) remove();
  }
}

/// Where every [Afterimage] in it is shown: over what is open by then, and under what comes over the page later, as a card that is carried off
/// while its menu closes.
class Afterimages extends StatefulWidget {
  /// Creates it.
  const Afterimages({super.key, required this.child});

  /// What has such menus in it.
  final Widget child;

  @override
  State<Afterimages> createState() => _AfterimagesState();
}

class _AfterimagesState extends State<Afterimages> {
  final _over = OverlayPortalController();
  final _shown = <Afterimage>[];

  void _add(Afterimage it) {
    setState(() => _shown.add(it));
    _over.show();
  }

  void _take(Afterimage it) {
    void take() {
      if (!mounted) return;
      setState(() => _shown.remove(it));
      if (_shown.isEmpty && _over.isShowing) _over.hide();
    }

    // As its menu goes from the tree, the tree is locked.
    final binding = WidgetsBinding.instance;
    binding.schedulerPhase == SchedulerPhase.persistentCallbacks
        ? binding.addPostFrameCallback((_) => take())
        : take();
  }

  @override
  Widget build(BuildContext context) => _AfterimagesIn(
    of: this,
    child: OverlayPortal(
      controller: _over,
      overlayLocation: placeOver(context),
      overlayChildBuilder: (_) => Stack(
        fit: StackFit.expand,
        children: [for (final it in _shown) it._view],
      ),
      child: widget.child,
    ),
  );
}

class _AfterimagesIn extends InheritedWidget {
  const _AfterimagesIn({required this.of, required super.child});

  final _AfterimagesState of;

  @override
  bool updateShouldNotify(_AfterimagesIn old) => false;
}

class _Afterimage extends StatefulWidget {
  const _Afterimage({required this.of});

  final Afterimage of;

  @override
  State<_Afterimage> createState() => _AfterimageState();
}

class _AfterimageState extends State<_Afterimage>
    with SingleTickerProviderStateMixin {
  late final _fade =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.of.remove();
      });

  @override
  void initState() {
    super.initState();
    widget.of._picture.addListener(_changed);
  }

  void _changed() =>
      widget.of._picture.value == null ? _fade.reset() : _fade.forward(from: 0);

  @override
  void dispose() {
    widget.of._picture.removeListener(_changed);
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _AfterimagePainter(widget.of._picture, _fade));
}

class _AfterimagePainter extends CustomPainter {
  _AfterimagePainter(this.picture, this.fade)
    : super(repaint: Listenable.merge([picture, fade]));

  final ValueNotifier<ui.Image?> picture;
  final Animation<double> fade;

  @override
  void paint(Canvas canvas, Size size) {
    final image = picture.value;
    if (image == null) return;
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          1 - Curves.easeOut.transform(fade.value),
        )
        ..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_AfterimagePainter old) =>
      old.picture != picture || old.fade != fade;
}
