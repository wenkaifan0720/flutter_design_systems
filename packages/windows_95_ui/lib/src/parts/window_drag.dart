import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../grid/grid.dart';

/// Which edges of a window follow the pointer.
///
/// -1 is the left or the top one, 1 the right or the bottom one, 0 none.
typedef Win95WindowEdge = ({int x, int y});

/// A window that the user drags, from the press until it is let go.
///
/// It counts from where the press began, as a mouse can move several times
/// between two frames, and as a window that was held up by its smallest size has
/// to meet the pointer again where it lost it.
class Win95WindowDrag {
  /// The pointer was pressed on [window] at [from], on the screen. Without an
  /// [edge] it drags the whole window. Its [place] is the one in the stack round it
  /// unless the app says another.
  factory Win95WindowDrag(
    RenderBox window,
    Offset from, {
    required Win95Grid grid,
    Win95WindowEdge? edge,
    Size least = Size.zero,
    Rect? place,
  }) {
    final room = _roomOf(window);
    return Win95WindowDrag._(
      room,
      place ??
          MatrixUtils.transformRect(
            window.getTransformTo(room),
            Offset.zero & window.size,
          ),
      room.globalToLocal(from),
      grid,
      edge,
      least,
    );
  }

  Win95WindowDrag._(
    this._room,
    this._from,
    this._pressed,
    this._grid,
    this.edge,
    this._least,
  ) : place = _from;

  final RenderBox _room;
  final Rect _from;
  final Offset _pressed;
  final Win95Grid _grid;
  final Size _least;

  /// The edges that follow the pointer; null while the whole window does.
  final Win95WindowEdge? edge;

  /// Where the window is now, in the stack round it.
  Rect place;

  /// Whether it is somewhere else than before.
  bool get hasMoved => place != _from;

  /// Where it is now, in [other].
  Rect placeIn(RenderBox other) =>
      MatrixUtils.transformRect(_room.getTransformTo(other), place);

  // The stack that the window stands in, or else all there is.
  static RenderBox _roomOf(RenderBox window) {
    RenderObject node = window;
    while (node.parent is RenderBox) {
      final isInStack = node.parentData is StackParentData;
      node = node.parent!;
      if (isInStack) break;
    }
    return node as RenderBox;
  }

  /// The pointer is at [to] now, on the screen.
  void follow(Offset to) {
    // The edges of the room stop it, as those of a screen do, so that the user
    // can always take hold of the window again.
    final at = _room.globalToLocal(to);
    double whole(double v) => _grid.round(v) * _grid.unit;
    final x = whole(at.dx.clamp(0, _room.size.width) - _pressed.dx);
    final y = whole(at.dy.clamp(0, _room.size.height) - _pressed.dy);
    final edge = this.edge;
    if (edge == null) {
      place = _from.shift(Offset(x, y));
      return;
    }
    final width = math.max(_least.width, _from.width + edge.x * x);
    final height = math.max(_least.height, _from.height + edge.y * y);
    place = Rect.fromLTWH(
      edge.x < 0 ? _from.right - width : _from.left,
      edge.y < 0 ? _from.bottom - height : _from.top,
      width,
      height,
    );
  }
}
