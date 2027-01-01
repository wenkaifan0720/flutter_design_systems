import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show
        GestureVelocityTrackerBuilder,
        MultitouchDragStrategy,
        PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

import 'app.dart' show GlassBouncingScrollPhysics;

/// What a finger on a list moves in place of the list: the sheet it lies on, or its page.
abstract class ListHand {
  /// Whether the list's finger came down with the list at its top. One that came down with it scrolled takes it back to its top and no
  /// further, the list bouncing there, as on iPhone, where the sheet stays put however fast the finger goes on.
  bool fromTop = true;

  /// Whether the list's finger moves it now.
  bool active = false;

  /// How far it lies below its place.
  double get down;

  /// Whether a finger may move it.
  bool get free;

  /// Whether the list gives as one on a sheet does past an edge, not as one on a page.
  bool get onSheet;

  /// The finger takes hold of it.
  @protected
  void take();

  /// The finger has gone [way] further down.
  @protected
  void pull(double way);

  /// The finger lets go of it, with [speed] down in points a second.
  @protected
  void letGo(double speed);

  /// Moves it [way] down.
  void move(double way) {
    if (!active) {
      active = true;
      take();
    }
    pull(way);
  }

  /// The finger has left the list, with [speed] down in points a second.
  void end(double speed) {
    if (!active) return;
    active = false;
    letGo(speed);
  }
}

/// The scrolling of [inner], for one that changes a part of it.
abstract class OtherScrolling extends ScrollBehavior {
  /// On top of [inner].
  const OtherScrolling(this.inner);

  /// How what is under it scrolls else.
  final ScrollBehavior inner;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      inner.getPlatform(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      inner.getScrollPhysics(context);

  // How fast a finger left: on an iPhone also where it rested for a moment before it did.
  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      inner.velocityTrackerBuilder(context);

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      inner.getMultitouchDragStrategy(context);

  @override
  Set<PointerDeviceKind> get dragDevices => inner.dragDevices;

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      inner.pointerAxisModifiers;

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => inner.getKeyboardDismissBehavior(context);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => inner.buildScrollbar(context, child, details);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => inner.buildOverscrollIndicator(context, child, details);

  @override
  bool shouldNotify(OtherScrolling old) =>
      old.runtimeType != runtimeType || inner != old.inner;
}

/// Lets the lists under it hand their finger over to [hand].
class HandOver extends OtherScrolling {
  /// On top of [inner].
  const HandOver(super.inner, this.hand);

  /// What their finger moves.
  final ListHand hand;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      _HandPhysics(hand, parent: super.getScrollPhysics(context));

  @override
  bool shouldNotify(HandOver old) =>
      super.shouldNotify(old) || hand != old.hand;
}

// A list on a sheet, or on a page that a finger can pull away: a finger that pulls the list down at its top pulls that instead, and pushes it
// back up before the list scrolls on. A finger that set off on the list scrolled away takes it to its top and on past it, the sheet staying
// where it is, as Apple's; past an edge the list on a sheet gives less than a page's under a large title.
class _HandPhysics extends ScrollPhysics {
  const _HandPhysics(this.hand, {super.parent});
  final ListHand hand;

  // Past an edge it lies .437 d (1 - e^(-f / .753 d)) past it for f points of finger, d its length on screen: some .58 of the finger at
  // first, .44 by 300 points. (A Form on the large sheet of an iPhone 16e scrolled 209 down, a finger down 510 points in 1.34 s: the list to
  // its top and 130 past, the sheet still; an inline list on its page, the same within 5 points to 500 of finger.) Letting go is the
  // parent's.
  static const _give = .437, _reach = .753;
  static double _past(double finger, double d) =>
      _give * d * (1 - math.exp(-finger / (_reach * d)));
  static double _fingerFor(double past, double d) =>
      -_reach * d * math.log(1 - math.min(past / (_give * d), 1 - 1e-9));

  bool get _bounces {
    for (ScrollPhysics? p = parent; p != null; p = p.parent) {
      if (p is GlassBouncingScrollPhysics || p is BouncingScrollPhysics) {
        return true;
      }
    }
    return false;
  }

  // As the parent's, along this list's own give past an edge where the list may go past it.
  double _pull(ScrollMetrics position, double offset) {
    if (position.axis != Axis.vertical || !hand.onSheet || !_bounces) {
      return super.applyPhysicsToUserOffset(position, offset);
    }
    final view = position.viewportDimension,
        d = view > 0 && view.isFinite ? view : 800.0;
    final toStart = offset > 0, step = offset.abs(), sign = offset.sign;
    final ahead = toStart
        ? position.minScrollExtent - position.pixels
        : position.pixels - position.maxScrollExtent;
    final behind = toStart
        ? position.pixels - position.maxScrollExtent
        : position.minScrollExtent - position.pixels;
    if (behind > 0) {
      // Back from past the other edge: along the same curve, and one to one once there.
      final finger = _fingerFor(behind, d);
      return sign *
          (step <= finger
              ? behind - _past(finger - step, d)
              : behind + step - finger);
    }
    final room = math.max(-ahead, 0.0);
    if (step <= room) return offset;
    final past = math.max(ahead, 0.0);
    return sign * (room + _past(_fingerFor(past, d) + step - room, d) - past);
  }

  @override
  _HandPhysics applyTo(ScrollPhysics? ancestor) =>
      _HandPhysics(hand, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (position.axis == Axis.vertical && hand.free) {
      final top = position.axisDirection == AxisDirection.down
          ? position.pixels <= position.minScrollExtent
          : position.pixels >= position.maxScrollExtent;
      // Downwards at its top, the sheet goes.
      if (offset > 0 && top && hand.fromTop) {
        hand.move(offset);
        return 0;
      }
      // Upwards while the sheet lies lower, or rests lower than its highest place, the sheet goes up first.
      if (offset < 0 && hand.down > 0) {
        final back = math.max(offset, -hand.down);
        hand.move(back);
        final rest = offset - back;
        return rest == 0 ? 0 : _pull(position, rest);
      }
    }
    return _pull(position, offset);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Let go while it moved the sheet: the sheet decides, the list stays.
    if (hand.active) {
      hand.end(-velocity);
      return null;
    }
    return super.createBallisticSimulation(position, velocity);
  }
}
