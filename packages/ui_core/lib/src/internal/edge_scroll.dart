/// How a list scrolls by itself while a drag is near one of its ends. Inside
/// ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show clampDouble, defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../scroll_padding.dart';

/// What a drag does near the end of a list, which says where the list begins to
/// scroll and how fast it goes.
///
/// Both as read of the lists of iOS 27.2, for a frame and for words of the grids
/// and the text views of macOS 27.3, and for a row on a Mac of SwiftUI's list
/// there.
enum EdgePull {
  /// It carries a row to another place.
  carries(49.3),

  /// The same on a Mac, where the list begins later, goes more slowly and then
  /// gets faster.
  carriesOnMac(22.5),

  /// It chooses the rows it goes over.
  chooses(56),

  /// It draws a frame round cards, with a mouse that may leave the list.
  frames(50),

  /// It marks words in a field, with a mouse that is past its edge.
  marks(0);

  const EdgePull(this.reach);

  /// How far before the end of the list, or the bar that covers it, the list
  /// begins to scroll.
  final double reach;

  /// What carries a row here.
  static EdgePull get carrying =>
      defaultTargetPlatform == TargetPlatform.macOS ? carriesOnMac : carries;

  /// How fast the list goes, in pixels a second, once the pointer is [way]
  /// pixels past where it begins, and the list has gone for so many [seconds].
  double speed(double way, [double seconds = 0]) => switch (this) {
    carries => clampDouble(way * 19.3, 0, _most),
    // 4.5 in by 75 all the time; 14.5 in by 240, and by 440 after 1.7 seconds.
    carriesOnMac =>
      clampDouble(way, 0, reach) * 16.5 +
          clampDouble(way - 4.5, 0, reach) * 11.8 * math.min(seconds, 1.7),
    chooses => _most * math.pow(clampDouble(way / 62, 0, 1), 1.4),
    // Past the edge a Mac's begins again at 20, so for a moment it goes slower
    // the farther the mouse is. Here it keeps its pace until it has caught up.
    frames =>
      way <= 0 ? 0 : math.max(math.min(way, reach) * 8, (way - reach) * 20),
    // As far as the mouse is past the edge, ten times a second.
    marks => math.max(way, 0) * 10,
  };

  static const _most = 1200.0;
}

/// Scrolls [list] while the pointer of a drag is near one of its ends, faster
/// the nearer it is.
class EdgeScroll {
  /// Scrolls [list] for a drag that [pull]s so, and calls [onScrolled] once
  /// something else is under the pointer.
  EdgeScroll(
    this.list, {
    required this.pull,
    required this.held,
    this.onScrolled,
  });

  /// What scrolls.
  final ScrollableState list;

  /// What the drag does.
  final EdgePull pull;

  /// Whether the drag goes on. Once it doesn't the list rests.
  final bool Function() held;

  /// Called after each frame in which the list has moved.
  final VoidCallback? onScrolled;

  Ticker? _clock;
  Offset _at = Offset.zero;
  Duration _then = Duration.zero;
  Drag? _drag;

  /// Whether the list goes on by itself now.
  bool get goes => _clock != null && _speed() != 0;

  /// The pointer is at [at] on the screen now.
  void follow(Offset at) {
    _at = at;
    if (_speed() == 0) return stop();
    if (_clock != null) return;
    _then = Duration.zero;
    _clock = Ticker(_tick, debugLabel: 'EdgeScroll')..start();
  }

  /// The pointer is away.
  void stop() {
    _clock?.dispose();
    _clock = null;
    _drag?.end(DragEndDetails(primaryVelocity: 0));
    _drag = null;
  }

  // Below 0 towards the start of the screen, 0 where nothing is left there.
  double _speed() {
    if (!list.mounted || !held()) return 0;
    final position = list.position, box = list.context.findRenderObject();
    if (box is! RenderBox ||
        !box.hasSize ||
        !position.hasContentDimensions ||
        // A field of one line on iOS can't be scrolled by hand, and still shows
        // what is marked.
        pull != EdgePull.marks &&
            !position.physics.shouldAcceptUserOffset(position)) {
      return 0;
    }
    final free = RawScrollPadding.freeOf(list.context),
        across = position.axis == Axis.horizontal,
        at = across ? _at.dx : _at.dy,
        start = across ? free.left : free.top,
        end = across ? free.right : free.bottom,
        // In a low list the two ends leave half of it between them.
        reach = math.min(
          pull.reach,
          (end - start) / 4,
        ),
        seconds = _then.inMicroseconds / Duration.microsecondsPerSecond,
        speed =
            pull.speed(at - end + reach, seconds) -
            pull.speed(start - at + reach, seconds);
    return _left(speed) > 0 ? speed : 0;
  }

  // How far the list can still go the way of [speed].
  double _left(double speed) {
    final position = list.position;
    return (speed > 0) == axisDirectionIsReversed(position.axisDirection)
        ? position.pixels - position.minScrollExtent
        : position.maxScrollExtent - position.pixels;
  }

  void _tick(Duration now) {
    final past = (now - _then).inMicroseconds / Duration.microsecondsPerSecond;
    _then = now;
    final speed = _speed();
    if (speed == 0) return stop();
    final way = speed.sign * math.min(speed.abs() * past, _left(speed));
    if (way == 0) return;
    if (pull == EdgePull.marks) {
      // A field shows its caret as more is marked, which would end a drag.
      list.position.jumpTo(
        list.position.pixels +
            (axisDirectionIsReversed(list.position.axisDirection) ? -way : way),
      );
      return _tell();
    }
    // As a drag, so that the bars of the page go along and come to rest with
    // it. Two fingers' on a trackpad: a finger's would hide the rows from the
    // pointer.
    final drag = _drag ??= list.position.drag(
      DragStartDetails(globalPosition: _at, kind: PointerDeviceKind.trackpad),
      () => _drag = null,
    );
    drag.update(
      DragUpdateDetails(
        globalPosition: _at,
        delta: list.position.axis == Axis.horizontal
            ? Offset(-way, 0)
            : Offset(0, -way),
        primaryDelta: -way,
      ),
    );
    _tell();
  }

  void _tell() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (_clock != null && held()) onScrolled?.call();
  });
}
