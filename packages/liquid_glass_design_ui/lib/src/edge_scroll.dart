import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show UnderBar;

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
  late final _clock = Ticker(_tick);
  Duration _then = Duration.zero;
  _List? _list;
  Drag? _pull;

  // Apple's, on an iPhone 874 high under a bar that ends at 116 and over a foot of 34 (iOS 27.2). From the foot: nothing 104 points from the
  // screen's edge, 180 a second at 74, 758 at 44, 1101 at 29, 1200 at 14. From the top: 20 at 170, 283 at 150, 660 at 130. So it begins 49
  // from the bars. Ours: a list so low that both ends would meet has a quarter of itself for each.
  static const _reach = 49.3, _more = 19.3, _most = 1200.0;

  double _speed(_List list) {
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
    _look();
  }

  void _look() {
    final list = _under();
    if (list?.position != _list?.position) _stop();
    _list = list;
    if (list == null || _speed(list) == 0) return _stop();
    if (_clock.isActive) return;
    _then = Duration.zero;
    _clock.start();
  }

  // The list under the finger. Over a bar that lies on it the finger is still on the list.
  _List? _under() {
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, _at, _view);
    for (final entry in hit.path) {
      if (entry.target case final RenderViewportBase it) {
        if (it.offset case final ScrollPosition position) {
          final list = _List(position, it);
          if (_moves(list)) return list;
        }
      }
    }
    if (_list case final last? when last.whole.contains(_at)) return last;
    final own = _from.mounted ? Scrollable.maybeOf(_from, axis: axis) : null;
    if (own?.context.findRenderObject() case final RenderBox box
        when box.hasSize) {
      final list = _List(own!.position, box);
      if (_moves(list) && list.whole.contains(_at)) return list;
    }
    return null;
  }

  bool _moves(_List list) =>
      (axis == null || list.position.axis == axis) &&
      list.position.hasContentDimensions &&
      list.position.maxScrollExtent > list.position.minScrollExtent &&
      list.position.physics.shouldAcceptUserOffset(list.position);

  void _tick(Duration now) {
    final list = _list, past = (now - _then).inMicroseconds / 1e6;
    _then = now;
    if (list == null || !list.box.attached) return _stop();
    final position = list.position,
        back = axisDirectionIsReversed(position.axisDirection),
        step = _speed(list) * past,
        left = (step > 0) == back
            ? position.pixels - position.minScrollExtent
            : position.maxScrollExtent - position.pixels,
        way = step.sign * math.min(step.abs(), math.max(left, 0));
    if (way == 0) return;
    // As a drag, so that bars and titles on the list go along and come to rest with it. A trackpad's, as a finger's would hide the rows from
    // what is carried over them.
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
      if (_clock.isActive) _drag.update(DragUpdateDetails(globalPosition: _at));
    });
  }

  void _stop() {
    _clock.stop();
    _pull?.end(DragEndDetails(primaryVelocity: 0));
    _pull = null;
  }

  @override
  void end(DragEndDetails details) {
    _stop();
    _clock.dispose();
    _drag.end(details);
  }

  @override
  void cancel() {
    _stop();
    _clock.dispose();
    _drag.cancel();
  }
}

class _List {
  _List(this.position, this.box);

  final ScrollPosition position;
  final RenderBox box;

  bool get across => position.axis == Axis.horizontal;
  Rect get whole => MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );

  /// Without what bars and the screen's safe area cover.
  Rect get edges {
    final it = whole, context = position.context.notificationContext;
    if (context == null || !context.mounted) return it;
    final screen = context.getInheritedWidgetOfExactType<MediaQuery>()?.data,
        bar = context.getInheritedWidgetOfExactType<UnderBar>()?.edge ?? 0,
        safe = screen == null
            ? it
            : screen.padding.deflateRect(Offset.zero & screen.size);
    return Rect.fromLTRB(
      math.max(it.left, safe.left),
      math.max(it.top, math.max(safe.top, bar)),
      math.min(it.right, safe.right),
      math.min(it.bottom, safe.bottom),
    );
  }
}
