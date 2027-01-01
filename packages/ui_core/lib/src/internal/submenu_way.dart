/// The pointer on its way from the row of an open submenu into that submenu.
/// Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Holds back the rows that the pointer crosses on its way to an open submenu.
///
/// The way is the triangle from where the pointer left the submenu's row to the
/// two near corners of the submenu. It ends as the pointer leaves the triangle,
/// rests in it or presses; then the row under the pointer has its turn.
class RawSubmenuWay {
  static const Duration _rest = Duration(milliseconds: 100);

  // How far behind the pointer the triangle begins, so that a hand needn't be
  // exact at its start.
  static const double _slack = 2;

  // The row whose submenu is open, and where that is.
  FocusNode? _row;
  Rect? Function()? _submenu;

  // Where the pointer was last.
  Offset? _pointer;

  // Where the pointer left the row; null while it isn't on its way.
  Offset? _from;
  Timer? _resting;

  // What happens when the way ends elsewhere: to the row under the pointer, or,
  // over none, to the submenu's own.
  VoidCallback? _over, _leave;

  /// The submenu of [row] opened at [submenu], in global coordinates, with the
  /// pointer at [pointer].
  void opened(FocusNode row, Rect? Function() submenu, Offset? pointer) {
    if (_row == null) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_moved);
    }
    _stop();
    _row = row;
    _submenu = submenu;
    _pointer = pointer;
  }

  /// The submenu of [row] closed.
  void closed(FocusNode row) {
    if (_row != row) return;
    _stop();
    _row = null;
    _submenu = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_moved);
  }

  /// Whether the pointer, which left [row] for [position], is on its way to the
  /// submenu of [row]. [leave] runs if it ends over no row.
  bool left(FocusNode row, Offset position, VoidCallback leave) {
    _over = null;
    if (row != _row || _from != null) return false;
    _from = _pointer;
    if (!_holds(position)) {
      _from = null;
      return false;
    }
    _leave = leave;
    _wait();
    return true;
  }

  /// Whether the pointer at [position] only crosses [row] on its way. [over] runs
  /// if it ends there.
  bool crosses(FocusNode row, Offset position, VoidCallback over) {
    if (_from == null) return false;
    if (row == _row || !_holds(position)) {
      _stop();
      return false;
    }
    _over = over;
    return true;
  }

  /// Frees what it holds.
  void dispose() {
    if (_row case final row?) closed(row);
  }

  bool _holds(Offset position) {
    final from = _from, submenu = _submenu?.call();
    if (from == null || submenu == null) return false;
    final atEnd = submenu.left >= from.dx;
    if (!atEnd && submenu.right > from.dx) return false;
    final near = atEnd ? submenu.left : submenu.right;
    final start = from.dx + (atEnd ? -_slack : _slack);
    final t = (position.dx - start) / (near - start);
    return t >= 0 &&
        t <= 1 &&
        position.dy >= from.dy + (submenu.top - from.dy) * t &&
        position.dy <= from.dy + (submenu.bottom - from.dy) * t;
  }

  void _moved(PointerEvent event) {
    if (event.kind == PointerDeviceKind.touch ||
        event is! PointerHoverEvent &&
            event is! PointerMoveEvent &&
            event is! PointerDownEvent) {
      return;
    }
    _pointer = event.position;
    if (_from == null) return;
    if (_submenu?.call()?.contains(event.position) ?? false) {
      _stop();
    } else if (event is! PointerDownEvent && _holds(event.position)) {
      _wait();
    } else {
      _end();
    }
  }

  void _wait() {
    _resting?.cancel();
    _resting = Timer(_rest, _end);
  }

  void _end() {
    final next = _over ?? _leave;
    _stop();
    next?.call();
  }

  void _stop() {
    _resting?.cancel();
    _resting = null;
    _from = null;
    _over = null;
    _leave = null;
  }
}
