import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawScrollPadding;

/// A drag of something carried over the page: while its finger is near an edge of the list under it, that list moves on.
class EdgeScroll implements Drag {
  /// Follows [_drag], which began at [_at] with what is in [_from].
  EdgeScroll(this._drag, this._at, this._from, {this.axis})
    : _view = View.of(_from).viewId;

  final Drag _drag;
  final BuildContext _from;
  final int _view;

  /// The way the thing can go; any when null.
  final Axis? axis;

  Offset _at;
  late final _own = SelfScroll(
    _speed,
    (_) => _drag.update(DragUpdateDetails(globalPosition: _at)),
  );

  // Apple's, on an iPhone 874 high under a bar that ends at 116 and over a foot of 34 (iOS 27.2). From the foot: nothing 104 points from the
  // screen's edge, 180 a second at 74, 758 at 44, 1101 at 29, 1200 at 14. From the top: 20 at 170, 283 at 150, 660 at 130. So it begins 49
  // from the bars. Ours: a list so low that both ends would meet has a quarter of itself for each.
  static const _reach = 49.3, _more = 19.3, _most = 1200.0;

  double _speed(MovedList list) {
    final edges = list.edges,
        at = list.across ? _at.dx : _at.dy,
        start = list.across ? edges.left : edges.top,
        end = list.across ? edges.right : edges.bottom,
        reach = math.min(_reach, (end - start) / 4);
    double by(double far) =>
        far >= reach ? 0 : math.min((reach - far) * _more, _most);
    return by(end - at) - by(at - start);
  }

  @override
  void update(DragUpdateDetails details) {
    _at = details.globalPosition;
    _drag.update(details);
    _own.follow(_under(), _at);
  }

  // The list under the finger. Over a bar that lies on it the finger is still on the list.
  MovedList? _under() {
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, _at, _view);
    for (final entry in hit.path) {
      if (entry.target case final RenderViewportBase it) {
        if (it.offset case final ScrollPosition position) {
          final list = MovedList(position, it);
          if (_moves(list)) return list;
        }
      }
    }
    if (_own.list case final last? when last.whole.contains(_at)) return last;
    final own = _from.mounted ? Scrollable.maybeOf(_from, axis: axis) : null;
    if (own?.context.findRenderObject() case final RenderBox box
        when box.hasSize) {
      final list = MovedList(own!.position, box);
      if (_moves(list) && list.whole.contains(_at)) return list;
    }
    return null;
  }

  bool _moves(MovedList list) =>
      (axis == null || list.position.axis == axis) && list.moves;

  @override
  void end(DragEndDetails details) {
    _own
      ..rest()
      ..dispose();
    _drag.end(details);
  }

  @override
  void cancel() {
    _own
      ..rest()
      ..dispose();
    _drag.cancel();
  }
}

/// Moves a list on by itself, as a trackpad's two fingers would, so that the bars and titles on it go along and come to rest with it. A finger's drag
/// would hide the rows from what is carried over them.
class SelfScroll {
  /// Goes as fast as [_speed] says, in points a second and below 0 towards the start of the screen, and tells [_moved] after each step how far that was.
  SelfScroll(this._speed, this._moved);

  final double Function(MovedList list) _speed;
  final ValueChanged<double> _moved;

  late final _clock = Ticker(_tick, debugLabel: 'SelfScroll');
  Duration _then = Duration.zero;
  Offset _at = Offset.zero;
  Drag? _pull;

  /// What it moves now.
  MovedList? get list => _list;
  MovedList? _list;

  /// The finger or the mouse is at [at] now, and [list] is what it would move.
  void follow(MovedList? list, Offset at) {
    _at = at;
    if (list?.position != _list?.position) rest();
    _list = list;
    if (list == null || _speed(list) == 0) return rest();
    if (_clock.isActive) return;
    _then = Duration.zero;
    _clock.start();
  }

  void _tick(Duration now) {
    final list = _list, past = (now - _then).inMicroseconds / 1e6;
    _then = now;
    if (list == null || !list.box.attached) return rest();
    final position = list.position,
        back = axisDirectionIsReversed(position.axisDirection),
        step = _speed(list) * past,
        left = (step > 0) == back
            ? position.pixels - position.minScrollExtent
            : position.maxScrollExtent - position.pixels,
        way = step.sign * math.min(step.abs(), math.max(left, 0));
    if (way == 0) return;
    final pull = _pull ??= position.drag(
      DragStartDetails(globalPosition: _at, kind: PointerDeviceKind.trackpad),
      () => _pull = null,
    );
    pull.update(
      DragUpdateDetails(
        globalPosition: _at,
        delta: list.across ? Offset(-way, 0) : Offset(0, -way),
        primaryDelta: -way,
      ),
    );
    // What is under the finger now is something else.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_clock.isActive) _moved(way);
    });
  }

  /// The list stays where it is.
  void rest() {
    _clock.stop();
    _pull?.end(DragEndDetails(primaryVelocity: 0));
    _pull = null;
  }

  /// Rests for good. For a widget that is taken away, perhaps with its list: a list that stays is let go once that is done.
  void dispose() {
    _clock.dispose();
    if (_pull == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _pull?.end(DragEndDetails(primaryVelocity: 0));
      _pull = null;
    });
  }
}

/// A list that can be moved on.
class MovedList {
  /// The list of [position], drawn in [box].
  MovedList(this.position, this.box);

  /// How far it is scrolled.
  final ScrollPosition position;

  /// Where it is.
  final RenderBox box;

  /// Whether it goes sideways.
  bool get across => position.axis == Axis.horizontal;

  /// Whether a finger could move it.
  bool get moves =>
      position.hasContentDimensions &&
      position.maxScrollExtent > position.minScrollExtent &&
      position.physics.shouldAcceptUserOffset(position);

  /// All of it, on the screen.
  Rect get whole => MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );

  /// Without what bars and the screen's safe area cover.
  Rect get edges => switch (position.context.notificationContext) {
    final context? when context.mounted => RawScrollPadding.freeOf(context),
    _ => whole,
  };
}
