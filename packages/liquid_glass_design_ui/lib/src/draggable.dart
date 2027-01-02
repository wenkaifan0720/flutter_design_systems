import 'dart:async' show Timer;
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'edge_scroll.dart';
import 'faint.dart' show Strength;
import 'lifted.dart' show HoldShadow;
import 'lists.dart' show RowGround, RowGroundPainter;
import 'run.dart' show Moves;
import 'source.dart' show boxIn;
import 'squircle.dart';

/// Something a finger can hold and carry off, to a Flutter [DragTarget].
///
/// Held for half a second, [child] comes off the page under the finger, with a shadow round it, and its place stays empty meanwhile. Near the
/// edge of a list the list moves on, the faster the nearer. Let go where nothing takes it, [child] goes back, or fades if its place has gone out of sight. A mouse carries it off at once,
/// and Escape gives it up on its way, as on a Mac. This is Flutter's [Draggable] with an iPhone's hold, look and way back, and its parameters mean the same.
///
/// Inside a [GlassContextMenu] the hold opens the menu, and as the same finger goes on, the menu closes and [child] goes along.
///
/// Not everybody can drag: a screen reader and the keyboard can't, and some hands can't either. Give what the targets do as rows of that menu too,
/// such as "Move to Done" for a list of what is done.
///
/// ```dart
/// GlassContextMenu(
///   items: [GlassMenuItem(label: 'Delete', onPressed: () => delete(task))],
///   child: GlassDraggable<Task>(data: task, child: TaskRow(task)),
/// )
/// ```
class GlassDraggable<T extends Object> extends StatefulWidget {
  /// Creates it.
  const GlassDraggable({
    super.key,
    required this.data,
    this.axis,
    this.feedback,
    this.childWhenDragging,
    this.feedbackOffset = Offset.zero,
    this.shape = const RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    this.dragAnchorStrategy = childDragAnchorStrategy,
    this.enabled = true,
    this.onDragStarted,
    this.onDragUpdate,
    this.onDragEnd,
    this.onDragCompleted,
    this.onDraggableCanceled,
    required this.child,
  });

  /// What a [DragTarget] gets.
  final T data;

  /// The way it can go, as [Draggable.axis]; any when null.
  final Axis? axis;

  /// What goes with the finger; [child] in its own size, with a shadow round [shape], when null.
  final Widget? feedback;

  /// What stands in the place of [child] meanwhile; nothing, and the place stays as large as it is, when null.
  final Widget? childWhenDragging;

  /// Where a target finds it, from the finger, as [Draggable.feedbackOffset].
  final Offset feedbackOffset;

  /// The outline of the shadow under [child] on its way.
  final ShapeBorder shape;

  /// Where the finger has it, as [Draggable.dragAnchorStrategy].
  final DragAnchorStrategy dragAnchorStrategy;

  /// Whether it can be carried off now: not while a list is edited, for one. [child] stays as it is as this changes.
  final bool enabled;

  /// Called as it comes off the page.
  final VoidCallback? onDragStarted;

  /// Called as it moves.
  final DragUpdateCallback? onDragUpdate;

  /// Called as it is let go.
  final DragEndCallback? onDragEnd;

  /// Called when a target has taken it.
  final VoidCallback? onDragCompleted;

  /// Called when it was let go where nothing takes it, or given up with Escape, as it sets off back to its place.
  final DraggableCanceledCallback? onDraggableCanceled;

  /// What can be carried off.
  final Widget child;

  @override
  State<GlassDraggable<T>> createState() => _GlassDraggableState<T>();
}

// Apple's way back, frame by frame (108 points in .45 s, no overshoot).
final _back = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 196,
  ratio: 1,
);

// Let go where its place is out of sight, Apple's goes where it is: half as large again on a spring of half a second, its strength 1.35 times
// what is left of that (iOS 27.2, 50 ms apart: .83 .62 .43 .29 .2 .13 left, and 1 .81 .6 .42 .28 .18 of its words' ink).
final _off = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 158,
  ratio: 1,
);

class _GlassDraggableState<T extends Object> extends State<GlassDraggable<T>>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final _home = AnimationController.unbounded(vsync: this)
    ..addStatusListener(_there);
  OverlayEntry? _flying;
  // Let go while its place was out of sight.
  bool _fades = false;
  Size _size = Size.zero;
  CapturedThemes? _themes;
  Color? _ground;
  bool _away = false;
  Carry? _by;
  GestureMultiDragStartCallback? _start;

  // A list that moves on under the finger doesn't throw away what is carried out of it.
  @override
  bool get wantKeepAlive => _away || _flying != null;

  void _setAway(bool away) {
    _away = away;
    if (away) {
      _deafen();
      FocusManager.instance.addEarlyKeyEventHandler(_key);
    } else if (_escape == null) {
      _deafen();
    }
    if (mounted) updateKeepAlive();
  }

  // The finger or the mouse that has it, and the Escape that made it go back, until that is let go: held longer, it isn't for what is round it.
  int? _pointer;
  LogicalKeyboardKey? _escape;

  KeyEventResult _key(KeyEvent event) {
    final key = event.logicalKey;
    if (key == _escape) {
      if (event is KeyUpEvent) _deafen();
      return KeyEventResult.handled;
    }
    final pointer = _pointer;
    if (!_away ||
        pointer == null ||
        event is! KeyDownEvent ||
        key != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _escape = key;
    GestureBinding.instance.cancelPointer(pointer);
    return KeyEventResult.handled;
  }

  void _deafen() {
    _escape = null;
    FocusManager.instance.removeEarlyKeyEventHandler(_key);
  }

  Drag? _starts(Offset at) => _start?.call(at);

  // Tells the menu round it that its hold can carry it off, while it can.
  void _offer(Carry? by) {
    if (_by?._start == _starts) _by!._start = null;
    _by = by;
    if (widget.enabled) by?._start = _starts;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _offer(CarryScope._of(context));
  }

  @override
  void didUpdateWidget(GlassDraggable<T> old) {
    super.didUpdateWidget(old);
    if (widget.enabled != old.enabled) _offer(_by);
  }

  // In a menu's hold a finger is the menu's.
  bool _takes(PointerDownEvent event) {
    if (!_away) _pointer = event.pointer;
    return widget.enabled &&
        (_by == null || event.kind == PointerDeviceKind.mouse);
  }

  @override
  void dispose() {
    _deafen();
    _offer(null);
    _drop();
    _home.dispose();
    super.dispose();
  }

  void _drop() {
    _flying
      ?..remove()
      ..dispose();
    _flying = null;
  }

  void _there(AnimationStatus status) {
    if (status != AnimationStatus.completed || _flying == null) return;
    setState(_drop);
    updateKeepAlive();
  }

  Offset _taken(Draggable<Object> it, BuildContext context, Offset at) {
    setState(_drop);
    _setAway(true);
    _size = (context.findRenderObject()! as RenderBox).size;
    _ground = RowGround.of(this.context) ?? _ground;
    _themes = InheritedTheme.capture(
      from: context,
      to: Overlay.of(context, rootOverlay: true).context,
    );
    return widget.dragAnchorStrategy(it, context, at);
  }

  // Let go where nothing takes it, at [from] on the screen.
  void _return(Velocity velocity, Offset from) {
    if (!mounted) return;
    widget.onDraggableCanceled?.call(velocity, from);
    if (Moves.of(context) != Moves.all) return;
    final overlay = Overlay.of(context, rootOverlay: true),
        layer = overlay.context.findRenderObject()! as RenderBox,
        start = layer.globalToLocal(from);
    var home = _place(layer);
    _fades = home == null;
    setState(() {
      _flying = OverlayEntry(
        builder: (context) => AnimatedBuilder(
          animation: _home,
          builder: (context, child) {
            final share = _home.value;
            if (_fades) {
              return Positioned(
                left: start.dx,
                top: start.dy,
                child: Transform.scale(
                  scale: 1 + share / 2,
                  child: Strength(
                    strength: math.min((1 - share) * 1.35, 1),
                    child: child,
                  ),
                ),
              );
            }
            // Its place goes along with the page, and may leave it meanwhile.
            home = _place(layer) ?? home;
            final at = Offset.lerp(start, home, share)!;
            return Positioned(left: at.dx, top: at.dy, child: child!);
          },
          child: IgnorePointer(child: ExcludeSemantics(child: _carried)),
        ),
      );
    });
    overlay.insert(_flying!);
    // There once it is half a point off and all but still: a page that comes meanwhile would have it on top.
    final way = math.max((start - (home ?? start)).distance, 20.0);
    _home
      ..value = 0
      ..animateWith(
        SpringSimulation(
          _fades ? _off : _back,
          0,
          1,
          0,
          snapToEnd: true,
          tolerance: Tolerance(distance: .5 / way, velocity: 10 / way),
        ),
      );
  }

  // Where its place is on [layer]; null while that is out of sight, as in a list that has moved on.
  Offset? _place(RenderBox layer) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    // A list has no place for a row it only keeps.
    if (box.getTransformTo(layer).determinant() == 0) return null;
    final own = boxIn(box, layer);
    for (
      RenderObject? round = box.parent;
      round != null && round != layer;
      round = round.parent
    ) {
      if (round case final RenderBox view
          when round is RenderAbstractViewport) {
        if (!own.overlaps(boxIn(view, layer))) return null;
      }
    }
    return own.topLeft;
  }

  Widget get _carried => Builder(
    builder: (context) => _themes!.wrap(
      widget.feedback ??
          CustomPaint(
            painter: HoldShadow(
              kAlwaysCompleteAnimation,
              Squircle.border(widget.shape),
              Directionality.of(context),
            ),
            child: CustomPaint(
              painter: RowGroundPainter(_ground),
              child: SizedBox.fromSize(size: _size, child: widget.child),
            ),
          ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final empty =
        widget.childWhenDragging ??
        // It keeps its place, and its state.
        Visibility.maintain(visible: false, child: widget.child);
    return _Carried<T>(
      takes: _takes,
      ready: (start) => _start = start,
      follow: (drag, at) =>
          EdgeScroll(drag, at, this.context, axis: widget.axis),
      data: widget.data,
      axis: widget.axis,
      feedbackOffset: widget.feedbackOffset,
      feedback: _carried,
      childWhenDragging: empty,
      dragAnchorStrategy: _taken,
      onDragStarted: widget.onDragStarted,
      onDragUpdate: widget.onDragUpdate,
      onDragEnd: (details) {
        _setAway(false);
        widget.onDragEnd?.call(details);
      },
      onDragCompleted: widget.onDragCompleted,
      onDraggableCanceled: _return,
      child: _flying == null ? widget.child : empty,
    );
  }
}

/// What a [GlassContextMenu] carries off as the finger that opened it goes on: the [GlassDraggable] in it.
class Carry {
  GestureMultiDragStartCallback? _start;
  Drag? _drag;
  Offset _at = Offset.zero;

  /// Whether there is something to carry.
  bool get can => _start != null;

  /// Whether it is on its way.
  bool get on => _drag != null;

  /// Takes it from where the finger went down, at [from].
  void start(Offset from) {
    _at = from;
    _drag = _start?.call(from);
  }

  /// Moves it with the finger, which is at [at] now.
  void move(Offset at) {
    _drag?.update(DragUpdateDetails(globalPosition: at, delta: at - _at));
    _at = at;
  }

  /// Lets it go.
  void end(Velocity velocity) {
    final drag = _drag;
    _drag = null;
    drag?.end(DragEndDetails(velocity: velocity));
  }

  /// The finger was lost.
  void cancel() {
    final drag = _drag;
    _drag = null;
    drag?.cancel();
  }
}

/// Tells a [GlassDraggable] in it that a hold is the menu's.
class CarryScope extends InheritedWidget {
  /// Creates it.
  const CarryScope({super.key, required this.carry, required super.child});

  /// Null where a hold opens no menu.
  final Carry? carry;

  static Carry? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CarryScope>()?.carry;

  @override
  bool updateShouldNotify(CarryScope old) => old.carry != carry;
}

/// What a [GlassContextMenu] carries off where something else follows the finger from there, as a board follows it with a card.
class CarriedOff extends StatefulWidget {
  /// Creates it.
  const CarriedOff({super.key, required this.onStart, required this.child});

  /// Called as the finger that opened the menu goes on.
  final VoidCallback onStart;

  /// What is carried off.
  final Widget child;

  @override
  State<CarriedOff> createState() => _CarriedOffState();
}

class _CarriedOffState extends State<CarriedOff> {
  Carry? _by;

  Drag _start(Offset at) {
    widget.onStart();
    return _Followed();
  }

  void _leave() {
    if (_by?._start == _start) _by!._start = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final by = CarryScope._of(context);
    if (by == _by) return;
    _leave();
    _by = by?.._start = _start;
  }

  @override
  void dispose() {
    _leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Something else follows the finger.
class _Followed extends Drag {}

class _Carried<T extends Object> extends Draggable<T> {
  const _Carried({
    required this.takes,
    required this.ready,
    required this.follow,
    required super.data,
    super.axis,
    super.feedbackOffset,
    required super.feedback,
    required super.childWhenDragging,
    required super.dragAnchorStrategy,
    super.onDragStarted,
    super.onDragUpdate,
    super.onDragEnd,
    super.onDragCompleted,
    super.onDraggableCanceled,
    required super.child,
  }) : super(maxSimultaneousDrags: 1, rootOverlay: true);

  // Flutter makes the recognizer once: what may change is asked of the state each time.
  final bool Function(PointerDownEvent event) takes;
  final ValueSetter<GestureMultiDragStartCallback> ready;
  final Drag Function(Drag drag, Offset at) follow;

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) {
    Drag? start(Offset at) => switch (onStart(at)) {
      final drag? => follow(drag, at),
      null => null,
    };
    ready(start);
    return _Hands(takes)..onStart = start;
  }
}

// A finger carries it off after half a second, or, in a menu's hold, when the menu says so; a mouse as soon as it moves.
class _Hands extends MultiDragGestureRecognizer {
  _Hands(this.takes) : super(debugOwner: null);

  final bool Function(PointerDownEvent event) takes;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      takes(event) &&
      event.buttons == kPrimaryButton &&
      super.isPointerAllowed(event);

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) =>
      event.kind == PointerDeviceKind.mouse
      ? _Mouse(event.position, event.kind, gestureSettings)
      : _Finger(event.position, event.kind, gestureSettings);

  @override
  String get debugDescription => 'GlassDraggable';
}

class _Mouse extends MultiDragPointerState {
  _Mouse(super.initialPosition, super.kind, super.gestureSettings);

  // As far as Apple's guidelines have the pointer go before the thing is lifted: a click that slips by less is a click.
  static const _slop = 3.0;

  GestureMultiDragStartCallback? _starter;

  bool get _moved => pendingDelta!.distance >= _slop;

  @override
  void checkForResolutionAfterMove() {
    if (!_moved) return;
    if (_starter case final start?) {
      _starter = null;
      start(initialPosition);
    } else {
      resolve(GestureDisposition.accepted);
    }
  }

  // Alone it has the mouse from the press on, and still waits for it to move.
  @override
  void accepted(GestureMultiDragStartCallback starter) =>
      _moved ? starter(initialPosition) : _starter = starter;
}

class _Finger extends MultiDragPointerState {
  _Finger(super.initialPosition, super.kind, super.gestureSettings) {
    _timer = Timer(kLongPressTimeout, _held);
  }

  Timer? _timer;
  GestureMultiDragStartCallback? _starter;

  void _held() {
    _timer = null;
    if (_starter case final start?) {
      start(initialPosition);
      _starter = null;
    } else {
      resolve(GestureDisposition.accepted);
    }
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) =>
      _timer == null ? starter(initialPosition) : _starter = starter;

  @override
  void checkForResolutionAfterMove() {
    // Alone in the arena it has the finger before its time; it still waits, and a finger that moves meanwhile scrolls instead.
    if (_timer == null ||
        pendingDelta!.distance <= computeHitSlop(kind, gestureSettings)) {
      return;
    }
    resolve(GestureDisposition.rejected);
    _stop();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
