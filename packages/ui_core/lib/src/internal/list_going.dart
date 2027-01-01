/// Lets the list under a combobox or a tag input open and close with a movement.
/// Not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../anchored_overlay.dart' show RawPopoverSide;
import '../combobox.dart' show RawOptionsSurfaceBuilder;
import '../last_picture.dart';
import '../motion.dart';
import 'list_side.dart';
import 'overlay_order.dart';
import 'way_left.dart';

/// [surface] for a list that moves with [motion]; as it is without one.
RawOptionsSurfaceBuilder? rawListSurface(
  RawOptionsSurfaceBuilder? surface, {
  required RawMotion? motion,
}) => motion == null || surface == null
    ? surface
    : (context, list) => surface(context, RawListPiece(child: list));

/// [field] with its list, which opens with [motion] and closes with
/// [closeMotion]. Without a motion or a surface it is [field] as it is.
Widget rawListMoved(
  Widget field, {
  required RawMotion? motion,
  required RawMotion? closeMotion,
  required RawPopoverSide? side,
  required RawOptionsSurfaceBuilder? surfaceBuilder,
}) => motion == null || surfaceBuilder == null
    ? field
    : RawListGoing(
        motion: motion,
        closeMotion: closeMotion,
        side: side,
        surfaceBuilder: surfaceBuilder,
        child: field,
      );

/// Round a [RawAutocomplete], whose list is gone in the frame that closes it.
///
/// The last picture of the list then goes in its place, in the surface that
/// [surfaceBuilder] draws. It takes no pointer and no focus, and a screen reader
/// doesn't find it: the list itself has closed.
class RawListGoing extends StatefulWidget {
  /// Moves the list in [child] with [motion].
  const RawListGoing({
    super.key,
    required this.motion,
    required this.closeMotion,
    required this.side,
    required this.surfaceBuilder,
    required this.child,
  });

  /// How the list opens.
  final RawMotion motion;

  /// How it closes; null uses [motion].
  final RawMotion? closeMotion;

  /// The side of the field that the list is on, for [RawListSideScope].
  final RawPopoverSide? side;

  /// Builds the surface round the list.
  final RawOptionsSurfaceBuilder surfaceBuilder;

  /// The field with its list.
  final Widget child;

  /// How far the list round [context] is open; null without a movement.
  static Animation<double>? animationOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Scope>()?.state._open;

  @override
  State<RawListGoing> createState() => _RawListGoingState();
}

class _RawListGoingState extends State<RawListGoing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController.unbounded(
    vsync: this,
  )..addListener(_letGo);
  final OverlayPortalController _portal = OverlayPortalController(
    debugLabel: 'RawListGoing',
  );

  // The lists on the screen: two in a frame that puts one in the other's place.
  int _lists = 0;
  double _to = 0;
  RawWayLeft? _left;
  bool _isMoving = false;

  // It has closed, and its last picture stands for it.
  bool _isGoing = false;
  final RawLastPicture _picture = RawLastPicture();
  // How the list was laid out and how large it was, and where it was from the
  // field, as last drawn. The surface for its picture is laid out by them after
  // that frame, so that it only has to be painted in the one that closes the
  // list: Flutter may build the list in the layout.
  BoxConstraints? _room;
  Size _size = Size.zero, _drawnSize = Size.zero;
  Matrix4 _place = Matrix4.identity();
  _RenderStandIn? _standIn;
  _RenderPicture? _pictureBox;

  void _shown() {
    _lists++;
    if (_isGoing) {
      _isGoing = false;
      _picture.layer = null;
      _standIn?.markNeedsPaint();
    }
    _moveSoon();
  }

  void _drawn(BoxConstraints room, Matrix4 place) {
    _place = place;
    if (room == _room && _drawnSize == _size) return;
    _room = room;
    _size = _drawnSize;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _pictureBox?.markNeedsLayout();
      _standIn?.markNeedsLayout();
    }, debugLabel: 'RawListGoing.drawn');
  }

  void _gone(_RenderPiece? piece) {
    _lists--;
    final picture = piece?.picture;
    if (_lists == 0 && picture != null && _room != null) {
      _isGoing = true;
      _picture.layer = picture;
      _standIn?.markNeedsPaint();
    }
    _moveSoon();
  }

  // After the frame: what builds here may listen to it.
  void _moveSoon() {
    if (_isMoving) return;
    _isMoving = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isMoving = false;
      if (mounted) _move();
    }, debugLabel: 'RawListGoing.move');
  }

  void _move() {
    final double to = _lists > 0 ? 1 : 0;
    if (to == _to) return;
    _to = to;
    if (to == 1) {
      // It waits there, unseen, for the frame that closes the list.
      _portal.show();
    } else if (!_isGoing) {
      return _end();
    }
    final policy = RawMotionPolicy.of(context);
    final simulation = policy.simulationOf(
      to == 0 ? widget.closeMotion ?? widget.motion : widget.motion,
      from: _open.value,
      to: to,
      velocity: _open.velocity,
      effects: policy.reduceMotion,
    );
    if (to == 1) {
      _left = null;
      _open.animateWith(simulation);
      return;
    }
    _left = RawWayLeft(simulation, presence: _open.value);
    _open.animateBackWith(simulation).whenComplete(() {
      if (mounted && _to == 0) _end();
    });
  }

  void _letGo() {
    final elapsed = _open.lastElapsedDuration;
    if (elapsed == null ||
        !(_left?.isOver(_standIn, presence: _open.value, elapsed: elapsed) ??
            false)) {
      return;
    }
    _end();
  }

  void _end() {
    _left = null;
    _isGoing = false;
    _picture.layer = null;
    _open.value = 0;
    if (_portal.isShowing) _portal.hide();
  }

  @override
  void dispose() {
    _picture.layer = null;
    _open.dispose();
    super.dispose();
  }

  Widget _surface(BuildContext context, OverlayChildLayoutInfo info) {
    final Widget surface = Builder(
      builder: (context) =>
          widget.surfaceBuilder(context, _Picture(state: this)),
    );
    final side = widget.side;
    return OverlayOrder(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: _StandIn(
              state: this,
              field: info.childPaintTransform,
              child: _Scope(
                state: this,
                child: side == null
                    ? surface
                    : RawListSideScope(side: side, child: surface),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The portal is under the field, not round it. The list has a portal of its own
  // round the field, and of two round one field Flutter tells a screen reader
  // only what the outer one shows: it would not find the list.
  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topLeft,
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: ExcludeSemantics(
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: _portal,
            overlayChildBuilder: _surface,
            child: const SizedBox.expand(),
          ),
        ),
      ),
      _Scope(state: this, child: widget.child),
    ],
  );
}

class _Scope extends InheritedWidget {
  const _Scope({required this.state, required super.child});

  final _RawListGoingState state;

  static _RawListGoingState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Scope>()?.state;

  @override
  bool updateShouldNotify(_Scope oldWidget) => state != oldWidget.state;
}

/// Round a list with its surface: says where it is.
class RawListPlace extends StatelessWidget {
  /// Round [child].
  const RawListPlace({super.key, required this.child});

  /// The list in its surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (_Scope.maybeOf(context)) {
    null => child,
    final state => _Place(state: state, child: child),
  };
}

class _Place extends SingleChildRenderObjectWidget {
  const _Place({required this.state, required super.child});

  final _RawListGoingState state;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPlace(state);
}

class _RenderPlace extends RenderProxyBox {
  _RenderPlace(this.state);

  final _RawListGoingState state;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (state.mounted) {
      state._drawn(
        constraints,
        getTransformTo(state.context.findRenderObject()),
      );
    }
    super.paint(context, offset);
  }
}

/// Round a list in its surface: what is drawn of it is kept as it closes.
class RawListPiece extends StatefulWidget {
  /// Round [child].
  const RawListPiece({super.key, required this.child});

  /// The list.
  final Widget child;

  @override
  State<RawListPiece> createState() => _RawListPieceState();
}

class _RawListPieceState extends State<RawListPiece> {
  _RawListGoingState? _going;

  @override
  void initState() {
    super.initState();
    _going = _Scope.maybeOf(context)?.._shown();
  }

  @override
  void activate() {
    super.activate();
    _going = _Scope.maybeOf(context)?.._shown();
  }

  @override
  void deactivate() {
    _going?._gone(context.findRenderObject() as _RenderPiece?);
    _going = null;
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => switch (_going) {
    null => widget.child,
    final state => _Piece(state: state, child: widget.child),
  };
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({required this.state, required super.child});

  final _RawListGoingState state;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPiece(state);
}

class _RenderPiece extends RenderProxyBox {
  _RenderPiece(this.state);

  final _RawListGoingState state;

  @override
  void performLayout() {
    super.performLayout();
    state._drawnSize = Size.copy(size);
  }

  @override
  bool get isRepaintBoundary => true;

  OffsetLayer? get picture => layer as OffsetLayer?;
}

// The surface with the picture in it, where the list was from the field. It is
// drawn only while that goes.
class _StandIn extends SingleChildRenderObjectWidget {
  const _StandIn({
    required this.state,
    required this.field,
    required super.child,
  });

  final _RawListGoingState state;
  final Matrix4 field;

  @override
  SingleChildRenderObjectElement createElement() => _StandInElement(this);

  @override
  _RenderStandIn createRenderObject(BuildContext context) =>
      _RenderStandIn(state, field);

  @override
  void updateRenderObject(BuildContext context, _RenderStandIn renderObject) =>
      renderObject.field = field;
}

class _StandInElement extends SingleChildRenderObjectElement {
  _StandInElement(_StandIn super.widget);

  // As an Offstage: a test finds it only while it is seen.
  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    if ((widget as _StandIn).state._isGoing) {
      super.debugVisitOnstageChildren(visitor);
    }
  }
}

class _RenderStandIn extends RenderProxyBox {
  _RenderStandIn(this.state, this._field);

  final _RawListGoingState state;

  Matrix4 _field;
  set field(Matrix4 value) {
    if (value == _field) return;
    _field = value;
    markNeedsPaint();
  }

  Matrix4 get _at => _field.multiplied(state._place);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    state._standIn = this;
  }

  @override
  void detach() {
    if (identical(state._standIn, this)) state._standIn = null;
    super.detach();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    if (state._room case final room?) child?.layout(room);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.multiply(_at);

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = state._isGoing
        ? context.pushTransform(
            needsCompositing,
            offset,
            _at,
            super.paint,
            oldLayer: layer as TransformLayer?,
          )
        : null;
  }
}

// The last picture of the list.
class _Picture extends LeafRenderObjectWidget {
  const _Picture({required this.state});

  final _RawListGoingState state;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPicture(state);
}

class _RenderPicture extends RenderBox {
  _RenderPicture(this.state);

  final _RawListGoingState state;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    state._pictureBox = this;
  }

  @override
  void detach() {
    if (identical(state._pictureBox, this)) state._pictureBox = null;
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) => state._size.width;

  @override
  double computeMaxIntrinsicWidth(double height) => state._size.width;

  @override
  double computeMinIntrinsicHeight(double width) => state._size.height;

  @override
  double computeMaxIntrinsicHeight(double width) => state._size.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(state._size);

  @override
  void performLayout() => size = constraints.constrain(state._size);

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (state._picture.layer case final picture?) {
      picture.offset = offset;
      context.addLayer(picture);
    }
  }
}
