import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// A window that follows the pointer, from the press until it is let go.
///
/// It counts from where the press began, as a mouse can move several times
/// between two frames, and as a window that was held up by an edge or by its
/// smallest size has to meet the pointer again where it lost it.
class MacOsXWindowDrag {
  /// The pointer was pressed on [window] at [from], on the screen. Its [place] is
  /// the one in the stack round it unless the app says another.
  factory MacOsXWindowDrag(RenderBox window, Offset from, {Rect? place}) {
    final room = _roomOf(window);
    return MacOsXWindowDrag._(
      room,
      place ??
          MatrixUtils.transformRect(
            window.getTransformTo(room),
            Offset.zero & window.size,
          ),
      room.globalToLocal(from),
    );
  }

  MacOsXWindowDrag._(this._room, this._place, this._from);

  final RenderBox _room;
  final Rect _place;
  final Offset _from;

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

  // How far the pointer went. The edges of the room stop it, as those of a screen
  // do, so that the user can always take hold of the window again.
  Offset _by(Offset to) {
    final at = _room.globalToLocal(to);
    final by =
        Offset(
          at.dx.clamp(0, _room.size.width),
          at.dy.clamp(0, _room.size.height),
        ) -
        _from;
    return Offset(by.dx.roundToDouble(), by.dy.roundToDouble());
  }

  /// Where the window is when its title bar was dragged [to] there. It never goes
  /// over the top.
  Rect moved(Offset to) {
    final place = _place.shift(_by(to));
    return place.shift(Offset(0, math.max(0, -place.top)));
  }

  /// Where it is when its lower corner was dragged [to] there, the left one when
  /// it [isLeft].
  Rect resized(Offset to, {required bool isLeft, required Size least}) {
    final by = _by(to);
    final width = math.max(
      least.width,
      _place.width + (isLeft ? -by.dx : by.dx),
    );
    return Rect.fromLTWH(
      isLeft ? _place.right - width : _place.left,
      _place.top,
      width,
      math.max(least.height, _place.height + by.dy),
    );
  }
}
