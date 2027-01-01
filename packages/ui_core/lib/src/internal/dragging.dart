/// What picks up a thing, carries it under a pointer and puts it down. Inside
/// ui_core; not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../haptics.dart';
import '../motion.dart';
import 'announce.dart';
import 'cancel_key.dart';
import 'carried.dart';
import 'drags.dart' show SlopDragRecognizer;
import 'web_views.dart';

// How long the place is still looked for once nothing moves.
const Duration _settles = Duration(milliseconds: 500);

/// A thing that is picked up, as the widget it comes from knows it.
abstract class DraggedThing {
  /// A thing that is picked up, with the keyboard if [byKeys].
  DraggedThing({required this.byKeys});

  /// Picked up with the keyboard: it stays in its widget, and no copy of it
  /// follows a pointer.
  final bool byKeys;

  /// Let go of, on its way to its place.
  bool landing = false;

  /// Its size under a pointer.
  Size size = Size.zero;

  /// Where in it the pointer holds it.
  Offset grab = Offset.zero;

  /// Where the pointer is, in the view.
  Offset pointer = Offset.zero;

  /// What the pointer is; null if the app moves it.
  PointerDeviceKind? kind;

  /// Whether the pointer is over the widget that it comes from. Elsewhere what goes
  /// along stands beside the pointer, so that what is under that can be read.
  bool get isInside => true;

  /// How large what goes along is, which [carried] says.
  HeldFit fit = HeldFit.whole;

  /// What goes along: what the app builds, [own], or if that is null the thing
  /// itself, [face].
  Widget carried(Widget? own, Widget Function() face) {
    fit = own == null ? HeldFit.narrows : HeldFit.small;
    return own ?? face();
  }

  /// What its height follows; null keeps its own.
  BoxConstraints? get heights => null;

  /// The steps in which it moves, for a design on a grid; null moves it smoothly.
  Size? get step => null;

  /// What is taken: the thing itself, and what goes along with it.
  List<Object> get items;

  /// The one of [items] that was taken itself.
  Object? get taken => items.firstOrNull;

  /// The cursor while a mouse holds it.
  MouseCursor get cursor => SystemMouseCursors.grabbing;

  /// How it moves to its place.
  RawMotion get motion;

  /// How [Dragging.lift] goes as it is picked up and put down.
  RawMotion get lifts => motion;

  /// Whether it is seen on its way back if nothing took it. Else it is there in
  /// the next frame.
  bool get fliesBack => true;

  /// Where its top left corner goes for a pointer that has it at [corner].
  Offset within(Offset corner) => corner;

  /// Its box in the place it goes to; null while that isn't built.
  RenderBox? get home;

  /// Draws the copy under the pointer.
  Widget build(BuildContext context, Animation<double> lift);

  /// Where the copy is drawn if it is at [at], for a design on a grid. [home] is
  /// where it goes once it is let go of.
  Offset stepped(Offset at, {Offset? home}) => at;

  /// Rebuilds the widget it comes from: it was picked up, or is home.
  void changed();

  /// Gives it back its old place: it was let go of where nothing took it.
  void putBack();

  /// Called in the frame after it was let go of, when the app has moved it or
  /// not: says where it is. Returns false if the app took it away.
  bool settle({required bool putBack});

  /// Brings its place into view, once it is on its way there.
  void reveal();

  /// Called once nothing holds it any more, though it wasn't put down.
  void released() {}
}

/// How large what goes along with a pointer is.
enum HeldFit {
  /// As large as the thing.
  whole,

  /// As large as the thing, and no wider than 240 away from its widget.
  narrows,

  /// As large as it is itself, and at most as the thing.
  small,
}

/// Where a [DraggedThing] can be put.
abstract interface class DropTarget {
  /// Called in each frame while [thing] is over it: finds the place for it, and
  /// scrolls near an edge. [seconds] is the time since the last frame.
  void aim(DraggedThing thing, double seconds);

  /// Puts [thing] in the place that was found; false if there is none.
  bool put(DraggedThing thing);
}

// A pointer that is down on a thing, from there until it is up: a gesture of the
// design system's own can pick the thing up with it.
class _Down {
  _Down(this.key, this.take, PointerDownEvent event)
    : pointer = event.pointer,
      kind = event.kind,
      start = event.position,
      now = event.position;

  final Object key;
  final GestureMultiDragStartCallback take;
  final int pointer;
  final PointerDeviceKind kind;
  final Offset start;
  Offset now;

  // The thing it has picked up.
  Drag? drag;
}

/// Picks up one thing at a time, carries it and puts it down. A [State] has one,
/// shows its [DragLayer] and disposes it.
class Dragging {
  /// The dragging of [_state]. [targetAt] returns what is at a point of the view,
  /// such as the widget itself everywhere if it is alone.
  Dragging(this._state, {required TickerProvider vsync, required this.targetAt})
    : lift = AnimationController(vsync: vsync),
      _landing = AnimationController(vsync: vsync) {
    lift.addStatusListener(_lowered);
    _landing.addListener(_flyHome);
    _ticker = vsync.createTicker(_tick);
  }

  final State _state;

  /// Returns where a thing can be put at a point of the view.
  final DropTarget? Function(Offset at) targetAt;

  /// From 0 to 1 as a thing is picked up, and back to 0 as it is put down.
  final AnimationController lift;

  /// The thing that is picked up.
  DraggedThing? get held => _held;
  DraggedThing? _held;

  /// The thing whose [lift] runs, held or just put down.
  DraggedThing? get lifted => _lifted;
  DraggedThing? _lifted;

  // Where the copy is: its top left corner in the view.
  final ValueNotifier<Offset> _flying = ValueNotifier(Offset.zero);
  // What a screen reader is told, where the platform takes no announcements.
  final ValueNotifier<String> _said = ValueNotifier('');
  final OverlayPortalController _overlay = OverlayPortalController();

  // The way home: from where it was let go of to [_home], in the view.
  final AnimationController _landing;
  Offset _landedFrom = Offset.zero;
  Offset _home = Offset.zero;

  // Runs while a held thing moves or moves something on, and a moment longer:
  // what makes room for it still glides. The time of its last frame, and of the
  // last one in which something moved.
  late final Ticker _ticker;
  Duration _last = Duration.zero, _stirred = Duration.zero;
  // Where the pointer was as a frame last looked what is there.
  Offset? _aimedAt;

  MultiDragGestureRecognizer? _recognizer;
  _Down? _down;

  /// Whether a pointer holds a thing.
  bool get follows => switch (_held) {
    final held? => !held.byKeys && !held.landing,
    null => false,
  };

  /// The top left corner of the copy under the pointer, in the view.
  Offset get corner => _flying.value;

  /// Frees what it holds.
  void dispose() {
    // A pointer may still move what was held.
    _held = null;
    _holdWebViews(isHeld: false);
    _deafen();
    _recognizer?.dispose();
    _up();
    _ticker.dispose();
    lift.dispose();
    _landing.dispose();
    _flying.dispose();
    _said.dispose();
  }

  /// Tells a screen reader [message].
  void say(String message) {
    final context = _state.context;
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      rawAnnounce(context, message);
    } else {
      _said.value = message;
    }
  }

  // Whether web views hear nothing for now: a browser would give them the moves
  // over them.
  bool _holdsWebViews = false;

  void _holdWebViews({required bool isHeld}) {
    if (isHeld == _holdsWebViews) return;
    _holdsWebViews = isHeld;
    isHeld ? WebViews.hold() : WebViews.release();
  }

  // -- The pointer -----------------------------------------------------

  /// A pointer went down on the thing [key]. A mouse picks it up as it moves, a
  /// finger after it has rested for [rest]: zero picks it up as the finger moves
  /// too, and null leaves a finger to [pickUp]. If a [mouseRests] it does so too.
  /// [take] picks it up with [takeAt].
  ///
  /// A tooltip in [context], the thing, doesn't open for a finger that rests on it.
  void pointerDown(
    PointerDownEvent event, {
    required BuildContext? context,
    required Object key,
    required Duration? rest,
    bool mouseRests = false,
    required GestureMultiDragStartCallback take,
  }) {
    _up();
    final down = _down = _Down(key, take, event);
    GestureBinding.instance.pointerRouter.addRoute(event.pointer, _goesOn);
    _recognizer?.dispose();
    _recognizer = null;
    final mouse =
        !mouseRests &&
        (event.kind == PointerDeviceKind.mouse ||
            event.kind == PointerDeviceKind.trackpad);
    if (!mouse && rest == null) return;
    // A moment before the tooltip, which hears the finger first.
    final beforeTooltip =
        !mouse && context != null && _hasTooltip(context, event.position)
        ? kLongPressTimeout - const Duration(milliseconds: 1)
        : null;
    final page = _state.context;
    _recognizer =
        (mouse || rest == Duration.zero
              ? SlopDragRecognizer(
                  debugOwner: _state,
                  // A handle isn't clicked.
                  slop: mouse && rest == Duration.zero ? 1 : 5,
                  hold: beforeTooltip,
                )
              : DelayedMultiDragGestureRecognizer(
                  debugOwner: _state,
                  delay: beforeTooltip != null && beforeTooltip < rest!
                      ? beforeTooltip
                      : rest!,
                ))
          ..gestureSettings = MediaQuery.maybeGestureSettingsOf(page)
          ..onStart = ((position) {
            final drag = take(position);
            if (drag != null &&
                event.kind == PointerDeviceKind.touch &&
                rest != Duration.zero) {
              RawHaptics.of(page).longPress?.call();
            }
            return drag == null ? null : _AtPointer(drag, down);
          })
          ..addPointer(event);
  }

  // Whether a finger that rests at [position] opens a tooltip in [context].
  static bool _hasTooltip(BuildContext context, Offset position) {
    var isFound = false;
    void look(Element element) {
      if (isFound) return;
      if (element.widget case RawTooltip(
        triggerMode: TooltipTriggerMode.longPress,
      )) {
        final box = element.findRenderObject();
        isFound =
            box is RenderBox &&
            box.hasSize &&
            box.size.contains(box.globalToLocal(position));
      }
      if (!isFound) element.visitChildElements(look);
    }

    context.visitChildElements(look);
    return isFound;
  }

  /// Picks up the thing [key] with the pointer that is down on it, for the
  /// design system's own gesture. It follows that pointer itself from here on:
  /// in another place the thing is a new widget, and the gesture is gone with the
  /// old one.
  void pickUp(Object key) {
    final down = _down;
    if (down == null || down.key != key || down.drag != null) return;
    down.drag = down.take(down.start)
      ?..update(DragUpdateDetails(globalPosition: down.now));
  }

  void _goesOn(PointerEvent event) {
    final down = _down;
    if (down == null) return;
    down.now = event.position;
    switch (event) {
      case PointerMoveEvent():
        down.drag?.update(DragUpdateDetails(globalPosition: event.position));
      case PointerUpEvent():
        _up();
        down.drag?.end(DragEndDetails());
      case PointerCancelEvent():
        _up();
        down.drag?.cancel();
    }
  }

  void _up() {
    final down = _down;
    _down = null;
    if (down == null) return;
    GestureBinding.instance.pointerRouter.removeRoute(down.pointer, _goesOn);
  }

  // -- Picking up and carrying -----------------------------------------

  /// Picks up [thing] with the keyboard.
  void take(DraggedThing thing) {
    _held = _lifted = thing;
    _aimedAt = null;
    thing.changed();
    _driveLift(1);
  }

  /// Picks up [thing], whose top left corner is [corner], with a pointer at
  /// [pointer], and returns what moves it.
  Drag takeAt(
    DraggedThing thing, {
    required Offset corner,
    required Offset pointer,
  }) {
    thing
      ..grab = pointer - corner
      ..pointer = pointer
      ..kind = _down?.kind;
    _flying.value = thing.within(corner);
    _landing.value = 0;
    take(thing);
    _holdWebViews(isHeld: true);
    _overlay.show();
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_escape)
      ..addEarlyKeyEventHandler(_escape);
    follow();
    return _ThingDrag(this, thing);
  }

  // The key that put a thing back, until it comes up.
  LogicalKeyboardKey? _cancelledBy;

  // Escape puts back a thing a pointer holds, wherever the focus is. Only that: a
  // dialog round it stays open, also while the key is held on.
  KeyEventResult _escape(KeyEvent event) {
    if (_held case final held? when follows && pressesCancel(event)) {
      _cancelledBy = event.logicalKey;
      put(held, commit: false);
      return KeyEventResult.handled;
    }
    if (event.logicalKey != _cancelledBy) return KeyEventResult.ignored;
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    _cancelledBy = null;
    if (!follows) _deafen();
    return event is KeyUpEvent
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  void _deafen() => FocusManager.instance.removeEarlyKeyEventHandler(_escape);

  void _moveTo(DraggedThing thing, Offset pointer) {
    if (!identical(_held, thing) || thing.landing) return;
    thing.pointer = pointer;
    _flying.value = thing.within(pointer - thing.grab);
    follow();
  }

  /// Looks for the place again: the thing under a pointer has moved, or what is
  /// under it.
  void follow() {
    _stirred = _last;
    if (_ticker.isActive) return;
    _last = _stirred = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final held = _held;
    if (held == null || held.landing) return;
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _aimedAt = held.pointer;
    targetAt(held.pointer)?.aim(held, seconds);
    if (elapsed - _stirred > _settles) _ticker.stop();
  }

  void _driveLift(double to) => _lifted?.lifts.drive(
    lift,
    to,
    mode: RawMotionScope.of(_state.context),
    effects: true,
  );

  void _lowered(AnimationStatus status) {
    final lifted = _lifted;
    if (!status.isDismissed || _held != null || lifted == null) return;
    if (!_state.mounted) return;
    _lifted = null;
    lifted.changed();
  }

  // -- Putting down ----------------------------------------------------

  /// Lets go of [thing]: where it is, or with [commit] false in its old place.
  /// The app moves it or not, and it goes to where the app then has it.
  void put(DraggedThing thing, {required bool commit}) {
    if (!_state.mounted || !identical(_held, thing) || thing.landing) return;
    _ticker.stop();
    _holdWebViews(isHeld: false);
    final target = targetAt(thing.pointer);
    // Let go of before a frame has looked where the pointer is.
    if (commit && !thing.byKeys && _aimedAt != thing.pointer) {
      target?.aim(thing, 0);
    }
    thing.landing = true;
    final isPut = commit && (target?.put(thing) ?? false);
    if (!isPut && !thing.byKeys && !thing.fliesBack) {
      letGo();
      thing.changed();
      return;
    }
    if (!isPut) thing.putBack();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!_state.mounted || !identical(_held, thing)) return;
        if (!thing.settle(putBack: !isPut)) {
          letGo();
          thing.changed();
          return;
        }
        if (thing.byKeys) {
          _held = null;
          thing.changed();
          _driveLift(0);
        } else {
          _land(thing);
        }
        thing.reveal();
      })
      ..ensureVisualUpdate();
  }

  void _land(DraggedThing thing) {
    _landedFrom = _flying.value;
    _landing.value = 0;
    _driveLift(0);
    thing.motion
        .drive(
          _landing,
          1,
          // Under Reduce Motion it is there at once.
          mode: RawMotionScope.of(_state.context) == RawMotionMode.full
              ? RawMotionMode.full
              : RawMotionMode.off,
        )
        .whenComplete(() {
          if (!_state.mounted || !identical(_held, thing)) return;
          _held = null;
          thing.changed();
          _stopFlying();
        });
  }

  // Draws a thing let go of on its way to its place, wherever that scrolls to.
  void _flyHome() {
    final held = _held;
    if (held == null || !held.landing) return;
    final box = held.home;
    if (box == null || !box.attached || !box.hasSize) return;
    _home = box.localToGlobal(Offset.zero);
    _flying.value = Offset.lerp(_landedFrom, _home, _landing.value)!;
  }

  /// Brings a thing that is on its way home there at once: the next one is taken.
  void land() {
    final held = _held;
    if (held == null || !held.landing) return;
    _held = null;
    held.changed();
    _stopFlying();
  }

  /// Ends a hold with nothing more to show. Rebuild the widget after it, unless
  /// that is being built.
  void letGo() {
    final held = _held;
    _held = null;
    _holdWebViews(isHeld: false);
    _stopFlying();
    _driveLift(0);
    held?.released();
  }

  /// Call it from [State.didChangeDependencies]. Hidden with a thing in hand or
  /// on its way home (another tab in front), nothing moves, so the thing would
  /// stay over the app.
  void letGoIfHidden() {
    final hidden = !TickerMode.valuesOf(_state.context).enabled;
    if (!hidden || _held == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final held = _held;
      if (!_state.mounted || held == null) return;
      letGo();
      held.changed();
    });
  }

  void _stopFlying() {
    _ticker.stop();
    _landing.stop();
    if (_cancelledBy == null) _deafen();
    // The overlay is built by the frame under way.
    if (_overlay.isShowing) {
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_state.mounted && _held == null && _overlay.isShowing) {
            _overlay.hide();
          }
        });
      } else {
        _overlay.hide();
      }
    }
  }
}

class _ThingDrag extends Drag {
  _ThingDrag(this.dragging, this.thing);

  final Dragging dragging;
  final DraggedThing thing;

  @override
  void update(DragUpdateDetails details) =>
      dragging._moveTo(thing, details.globalPosition);

  @override
  void end(DragEndDetails details) => dragging.put(thing, commit: true);

  @override
  void cancel() => dragging.put(thing, commit: false);
}

// A drag where its pointer is. Flutter begins one where the pointer went down, also
// if that is far from there by now.
class _AtPointer implements Drag {
  _AtPointer(this.drag, this.down);

  final Drag drag;
  final _Down down;

  @override
  void update(DragUpdateDetails details) =>
      drag.update(DragUpdateDetails(globalPosition: down.now));

  @override
  void end(DragEndDetails details) => drag.end(details);

  @override
  void cancel() => drag.cancel();
}

/// Shows [child], and over everything the thing that [dragging] carries.
class DragLayer extends StatelessWidget {
  /// The layer of [dragging] over [child].
  const DragLayer({
    super.key,
    required this.dragging,
    required this.useRootOverlay,
    this.changes,
    required this.child,
  });

  /// What carries the things.
  final Dragging dragging;

  /// Says when the pointer may be over another widget.
  final Listenable? changes;

  /// Whether the copy is in the root overlay and not in the nearest one.
  final bool useRootOverlay;

  /// The widget whose things are carried.
  final Widget child;

  // What the copy is drawn in.
  RenderBox? get _overlay => switch (Overlay.of(
    dragging._state.context,
    rootOverlay: useRootOverlay,
  ).context.findRenderObject()) {
    final RenderBox box when box.attached && box.hasSize => box,
    _ => null,
  };

  // The thing under the pointer, with a cursor that holds it wherever it goes.
  Widget _copy(BuildContext context) {
    final held = dragging._held;
    if (held == null) return const SizedBox.shrink();
    return Positioned.fill(
      child: CarriedCover(
        isCarried: () => !held.landing,
        cursor: held.cursor,
        hidesHover: held.kind == PointerDeviceKind.mouse,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: ExcludeFocus(
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    width: held.size.width,
                    height: held.size.height,
                    child: ValueListenableBuilder(
                      valueListenable: dragging._flying,
                      builder: (context, at, child) {
                        final overlay = _overlay;
                        final shown = held.stepped(
                          at,
                          home: held.landing ? dragging._home : null,
                        );
                        return Transform.translate(
                          offset: overlay?.globalToLocal(shown) ?? shown,
                          child: child,
                        );
                      },
                      child: _Beside(
                        layer: this,
                        held: held,
                        child: RepaintBoundary(
                          child: held.build(context, dragging.lift),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      OverlayPortal(
        controller: dragging._overlay,
        overlayLocation: useRootOverlay
            ? OverlayChildLocation.rootOverlay
            : OverlayChildLocation.nearestOverlay,
        overlayChildBuilder: _copy,
        child: child,
      ),
      Positioned(
        width: 1,
        height: 1,
        child: ValueListenableBuilder(
          valueListenable: dragging._said,
          builder: (context, said, _) => said.isEmpty
              ? const SizedBox.expand()
              : Semantics(
                  container: true,
                  liveRegion: true,
                  label: said,
                  child: const SizedBox.expand(),
                ),
        ),
      ),
    ],
  );
}

// Where a copy is: from 0 in the hand, where the pointer took it, to 1 away from
// its widget; and there from 0 to 1 on the other side of the pointer, as at the
// edge of the window.
typedef _Stand = ({double away, double acrossX, double acrossY});

class _StandTween extends Tween<_Stand> {
  _StandTween({super.end});

  @override
  _Stand lerp(double t) {
    final from = begin!, to = end!;
    return (
      away: lerpDouble(from.away, to.away, t)!,
      acrossX: lerpDouble(from.acrossX, to.acrossX, t)!,
      acrossY: lerpDouble(from.acrossY, to.acrossY, t)!,
    );
  }
}

// Places the copy of [held], the [child]. Over the widget it comes from it stays in
// the hand. Elsewhere it stands beside a mouse, and above a finger.
class _Beside extends StatefulWidget {
  const _Beside({required this.layer, required this.held, required this.child});

  final DragLayer layer;
  final DraggedThing held;
  final Widget child;

  @override
  State<_Beside> createState() => _BesideState();
}

class _BesideState extends State<_Beside> {
  _Stand _stand = (away: 0, acrossX: 0, acrossY: 0);

  // The size of the copy as it was laid out.
  Size _size = Size.zero;

  late TextDirection _direction;
  late EdgeInsets _padding;

  @override
  void initState() {
    super.initState();
    _listen(widget.layer);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _direction = Directionality.of(context);
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  void didUpdateWidget(_Beside old) {
    super.didUpdateWidget(old);
    _deafen(old.layer);
    _listen(widget.layer);
    _look();
  }

  @override
  void dispose() {
    _deafen(widget.layer);
    super.dispose();
  }

  void _listen(DragLayer layer) {
    layer.dragging._flying.addListener(_look);
    layer.changes?.addListener(_look);
  }

  void _deafen(DragLayer layer) {
    layer.dragging._flying.removeListener(_look);
    layer.changes?.removeListener(_look);
  }

  void _look() {
    if (!mounted) return;
    // While the page is built what is under the pointer may be on its way out.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _look());
      return;
    }
    final stand = _find();
    if (stand != _stand) setState(() => _stand = stand);
  }

  _Stand _find() {
    final held = widget.held, overlay = widget.layer._overlay;
    final (away: _, :acrossX, :acrossY) = _stand;
    if (held.landing || held.isInside || overlay == null) {
      return (away: 0, acrossX: acrossX, acrossY: acrossY);
    }
    final at = overlay.globalToLocal(held.pointer);
    final room = _padding.deflateRect(Offset.zero & overlay.size);
    final width = held.fit == HeldFit.narrows
        ? math.min(_size.width, _narrow)
        : _size.width;
    final fitsLeft = at.dx - _besideX - width >= room.left;
    final fitsRight = at.dx + _besideX + width <= room.right;
    final (fitsHere, fitsAcross) = switch (_direction) {
      TextDirection.ltr => (fitsRight, fitsLeft),
      TextDirection.rtl => (fitsLeft, fitsRight),
    };
    final y = held._isByMouse ? _belowMouse : _aboveFinger;
    final fitsAbove = at.dy - y - _size.height >= room.top;
    final fitsBelow = at.dy + y + _size.height <= room.bottom;
    return (
      away: 1,
      acrossX: held._isByMouse && !fitsHere && fitsAcross ? 1 : 0,
      acrossY: held._isByMouse
          ? (!fitsBelow && fitsAbove ? 1 : 0)
          : (!fitsAbove && fitsBelow ? 1 : 0),
    );
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: _StandTween(end: _stand),
    duration:
        widget.held.step == null &&
            RawMotionScope.of(context) == RawMotionMode.full
        ? const Duration(milliseconds: 120)
        : Duration.zero,
    curve: Curves.easeOut,
    builder: (context, stand, child) => CustomSingleChildLayout(
      delegate: _BesideDelegate(
        held: widget.held,
        stand: stand,
        direction: _direction,
        onSize: (size) => _size = size,
      ),
      child: child,
    ),
    child: widget.child,
  );
}

// How wide a copy that narrows is, away from its widget.
const double _narrow = 240;

// How far from a mouse a copy stands, and how far above a finger: the row under
// that can be read.
const double _besideX = 12, _belowMouse = 10, _aboveFinger = 36;

extension on DraggedThing {
  bool get _isByMouse => switch (kind) {
    PointerDeviceKind.mouse || PointerDeviceKind.trackpad || null => true,
    _ => false,
  };
}

class _BesideDelegate extends SingleChildLayoutDelegate {
  const _BesideDelegate({
    required this.held,
    required this.stand,
    required this.direction,
    required this.onSize,
  });

  final DraggedThing held;
  final _Stand stand;
  final TextDirection direction;
  final ValueSetter<Size> onSize;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    if (held.fit == HeldFit.small) return BoxConstraints.loose(size);
    final width = held.fit == HeldFit.whole
        ? size.width
        : lerpDouble(size.width, math.min(size.width, _narrow), stand.away)!;
    final heights =
        held.heights ??
        // Narrower, its text may need another line.
        BoxConstraints(
          minHeight: size.height,
          maxHeight: width < size.width ? double.infinity : size.height,
        );
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: heights.minHeight,
      maxHeight: heights.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    onSize(childSize);
    final grab = held.grab;
    final left = grab.dx - _besideX - childSize.width;
    final right = grab.dx + _besideX;
    final inHand = Offset(
      size.width > 0
          ? (size.width - childSize.width) * grab.dx / size.width
          : 0,
      size.height > 0
          ? (size.height - childSize.height) * grab.dy / size.height
          : 0,
    );
    final beside = held._isByMouse
        ? Offset(
            switch (direction) {
              TextDirection.ltr => lerpDouble(right, left, stand.acrossX)!,
              TextDirection.rtl => lerpDouble(left, right, stand.acrossX)!,
            },
            lerpDouble(
              grab.dy + _belowMouse,
              grab.dy - _belowMouse - childSize.height,
              stand.acrossY,
            )!,
          )
        : Offset(
            inHand.dx,
            lerpDouble(
              grab.dy - _aboveFinger - childSize.height,
              grab.dy + _aboveFinger,
              stand.acrossY,
            )!,
          );
    final at = Offset.lerp(inHand, beside, stand.away)!;
    final step = held.step;
    if (step == null || step.isEmpty || stand.away == 0) return at;
    return Offset(
      (at.dx / step.width).roundToDouble() * step.width,
      (at.dy / step.height).roundToDouble() * step.height,
    );
  }

  @override
  bool shouldRelayout(_BesideDelegate old) =>
      old.stand != stand ||
      old.direction != direction ||
      !identical(old.held, held);
}

/// How far past the start (below 0) or the end (above) of a box [reach] wide
/// [at] is, as a share of it: how fast a held thing scrolls the box there.
double pastEdge(double at, double start, double end, double reach) =>
    at < start + reach
    ? -math.min(1.0, (start + reach - at) / reach)
    : at > end - reach
    ? math.min(1.0, (at - end + reach) / reach)
    : 0;

/// Scrolls [controller] by [by], as far as it goes.
void scrollOn(ScrollController controller, double by) {
  if (by == 0 || !controller.hasClients) return;
  final position = controller.position;
  final to = (position.pixels + by).clamp(
    position.minScrollExtent,
    position.maxScrollExtent,
  );
  if (to != position.pixels) position.jumpTo(to);
}
