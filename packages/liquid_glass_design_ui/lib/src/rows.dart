import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPressAction;

import 'hover.dart' show presentsAsDesktop, presentsAsPhone;
import 'reader.dart';
import 'run.dart';

/// The mark of a row under a finger, on glass whose words are in [ink], [share] of it.
Color rowMark(Color ink, [double share = 1]) => ink.withValues(
  alpha: ink.a * (ink.computeLuminance() > .5 ? .14 : .135) * share,
);

/// Rows on glass, as a menu has them: the one under a finger or a pressed mouse is marked, and chosen when that lets go there; on a desktop a
/// mouse that only points marks one too.
///
/// There is one mark for all the [GlassRow]s in [child], and it glides from one to the other. In a [GlassUnfold] the finger that opened the
/// glass can go on into the rows.
///
/// ```dart
/// Glass(
///   shape: const GlassShape.rounded(24),
///   child: GlassRows(
///     child: Column(
///       mainAxisSize: MainAxisSize.min,
///       children: [
///         for (final way in ['Name', 'Date', 'Size'])
///           GlassRow(onTap: () => sortBy(way), child: Padding(padding: const EdgeInsets.all(14), child: Text(way))),
///       ],
///     ),
///   ),
/// )
/// ```
class GlassRows extends StatefulWidget {
  /// Creates it.
  const GlassRows({
    super.key,
    this.color,
    this.radius = 24,
    required this.child,
  });

  /// The mark's colour under a finger; a mouse that only points, on a desktop, gets half as much. Some of the text's colour when null.
  final Color? color;

  /// The largest radius of the mark's corners. Rows up to twice as high get round ends.
  final double radius;

  /// What holds the [GlassRow]s.
  final Widget child;

  @override
  State<GlassRows> createState() => _GlassRowsState();
}

class _GlassRowsState extends State<GlassRows>
    with SingleTickerProviderStateMixin {
  // How long a finger rests, or how far it moves, before its row is marked: a quick tap marks none.
  static const _rest = Duration(milliseconds: 150), _moved = 10.0;

  late final _mark = _Mark(this);
  final _rows = <_GlassRowState>{};
  OpenedRows? _opened;
  String? _label;
  ScrollPosition? _list;
  bool _inside = false; // whether that list is on the glass that opened
  _GlassRowState? _keyed; // the row the keyboard is on
  Timer? _wait, _opens;
  _GlassRowState?
  _resting; // the one under the finger that opens if it stays there
  RowsCovered? _covered;
  int? _pointer;
  Offset _from = Offset.zero, _at = Offset.zero;
  bool _marks = false;
  _GlassRowState? _on; // the row it pressed, until it moves on

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.dependOnInheritedWidgetOfExactType<RowsScope>(),
        opened = scope?.opened;
    _label = scope?.label;
    final covered = context.dependOnInheritedWidgetOfExactType<RowsCovered>();
    _covered = covered?.covered ?? false ? covered : null;
    if (opened != _opened) {
      _opened?._all.remove(this);
      _opened = opened?.._all.add(this);
    }
    final around = Scrollable.maybeOf(context), list = around?.position;
    _inside =
        around != null &&
        opened != null &&
        around.context.getInheritedWidgetOfExactType<RowsScope>()?.opened ==
            opened;
    if (!identical(list, _list)) {
      _list?.removeListener(_scrolled);
      _list = list?..addListener(_scrolled);
    }
  }

  @override
  void dispose() {
    _opened?._all.remove(this);
    _list?.removeListener(_scrolled);
    _wait?.cancel();
    _opens?.cancel();
    _mark.dispose();
    super.dispose();
  }

  // The row at a place on the screen that can be chosen. Those scrolled out of sight go on beyond the glass, and none of them can.
  _GlassRowState? _rowAt(Offset at) {
    if (_inside) {
      final sight = _list!.context.notificationContext?.findRenderObject();
      if (sight is RenderBox &&
          sight.hasSize &&
          !(Offset.zero & sight.size).contains(sight.globalToLocal(at))) {
        return null;
      }
    }
    for (final row in _rows) {
      final box = row.context.findRenderObject();
      if (row.widget.onTap != null &&
          box is RenderBox &&
          box.hasSize &&
          (Offset.zero & box.size).contains(box.globalToLocal(at))) {
        return row;
      }
    }
    return null;
  }

  // The row a press is on. As a menu opens its rows still move, and one that was pressed may go on under a finger that rests: it stays the one.
  _GlassRowState? _under(Offset at) {
    final on = _on;
    return on != null && _rows.contains(on) && on.widget.onTap != null
        ? on
        : _rowAt(at);
  }

  // A finger is at [at], or a mouse that is pressed.
  void _slide(Offset at) {
    _point(at, 1);
    final row = _under(at);
    if (row == _resting) return;
    _opens?.cancel();
    _resting = row;
    if (row?.widget.onRest == null) return;
    _opens = Timer(_rest, () {
      if (mounted && row == _resting) row!.widget.onRest?.call();
    });
  }

  void _unmark() {
    _opens?.cancel();
    _on = _resting = null;
    _mark.hide();
  }

  // Whether [at] is on them.
  bool _holds(Offset at) {
    final box = context.findRenderObject();
    return box is RenderBox &&
        box.hasSize &&
        (Offset.zero & box.size).contains(box.globalToLocal(at));
  }

  void _point(Offset at, double share) {
    final row = _under(at);
    if (row == null) return _mark.hide();
    final box = row.context.findRenderObject()! as RenderBox;
    _mark.show(
      box.localToGlobal(Offset.zero, ancestor: context.findRenderObject()) &
          box.size,
      share,
      still: Moves.of(context) == Moves.none,
    );
  }

  // Whether there are more rows than fit: a finger that moves then scrolls them, and the one that opened them chooses none, as in Apple's.
  bool get _scrolls =>
      _inside && _list!.hasContentDimensions && _list!.maxScrollExtent > 0;

  // The keyboard is on [row], or has left it.
  void _focused(_GlassRowState row, bool on) {
    _keyed = on ? row : null;
    final box = row.context.findRenderObject();
    if (on && box is RenderBox && box.hasSize) {
      _mark.show(
        box.localToGlobal(Offset.zero, ancestor: context.findRenderObject()) &
            box.size,
        1,
        still: Moves.of(context) == Moves.none,
      );
    } else if (!on && _pointer == null) {
      _mark.hide();
    }
  }

  void _choose(Offset at) {
    _opens?.cancel();
    _resting = null;
    final row = _under(at);
    _on = null;
    row == null ? _mark.hide() : _mark.clear();
    if (!(row?.widget.waits?.call() ?? false)) row?.widget.onTap?.call();
  }

  void _down(PointerDownEvent event) {
    if (_pointer != null || event.buttons != kPrimaryButton) return;
    _pointer = event.pointer;
    _from = _at = event.position;
    _on = _rowAt(_at);
    _marks = event.kind == PointerDeviceKind.mouse && !presentsAsPhone(context);
    if (_marks) return _slide(_at);
    _wait = Timer(_rest, () {
      _marks = true;
      _slide(_at);
    });
  }

  // The rows may be gone while the finger is still there.
  void _move(PointerMoveEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    _at = event.position;
    final moved = (_at - _from).distance;
    if (moved >
        (event.kind == PointerDeviceKind.mouse
            ? kPrecisePointerHitSlop
            : _moved)) {
      _on = null;
    }
    if (!_marks && moved > _moved) {
      // At the end of the rows no list takes the finger, and still it chooses none.
      if (_scrolls) return _leave();
      _marks = true;
      _wait?.cancel();
    }
    if (!_marks) return;
    _covered == null ? _slide(_at) : _opened?.point(_at);
  }

  void _up(PointerUpEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    _wait?.cancel();
    _pointer = null;
    _covered == null
        ? _choose(event.position)
        : _opened?.choose(event.position);
  }

  // A list that scrolls has taken the finger, or follows the keyboard, whose row keeps its mark.
  void _scrolled() {
    if (_pointer != null || _keyed == null) _leave();
  }

  // Something else has taken the finger.
  void _leave() {
    if (!mounted) return;
    _wait?.cancel();
    _pointer = null;
    _unmark();
  }

  @override
  Widget build(BuildContext context) {
    final ink =
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (_) {
        _scrolled();
        return false;
      },
      child: MouseRegion(
        opaque: false,
        onExit: (_) => _pointer == null ? _mark.hide() : null,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: (event) {
            if (!mounted || event.pointer != _pointer) return;
            _covered == null ? _leave() : _opened?.leave();
          },
          // Only what really hovers, on a desktop: on the web a finger that has lifted is said to hover where it lifted. On an iPad, as on an
          // iPhone, a row lights only under a press.
          onPointerHover: (event) =>
              event.kind == PointerDeviceKind.touch ||
                  !presentsAsDesktop(context)
              ? null
              : _point(event.position, .5),
          child: CustomPaint(
            painter: _MarkPainter(
              _mark,
              widget.color ?? rowMark(ink),
              widget.radius,
            ),
            // On glass that has opened, they are a menu.
            child: _RowsIn(
              rows: this,
              child: _opened == null
                  ? widget.child
                  : Semantics(
                      container: true,
                      explicitChildNodes: true,
                      role: SemanticsRole.menu,
                      label: _label,
                      child: widget.child,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RowsIn extends InheritedWidget {
  const _RowsIn({required this.rows, required super.child});

  final _GlassRowsState rows;

  @override
  bool updateShouldNotify(_RowsIn old) => rows != old.rows;
}

/// One of the rows of [GlassRows]. The mark is as large as it is. The arrows reach it, and Enter or Space chooses it; in a [GlassUnfold] it is
/// a menu's item.
///
/// ```dart
/// GlassRow(onTap: () => sortBy('Name'), child: const Padding(padding: EdgeInsets.all(14), child: Text('Name')))
/// ```
class GlassRow extends StatefulWidget {
  /// Creates it.
  const GlassRow({super.key, required this.onTap, required this.child})
    : checked = null,
      onRest = null,
      open = false,
      waits = null;

  /// The same, with what only this package's own parts set.
  @internal
  const GlassRow.internal({
    super.key,
    required this.onTap,
    required this.checked,
    this.onRest,
    this.open = false,
    this.waits,
    required this.child,
  });

  /// Called when it is chosen. A row without it is neither marked nor chosen.
  final VoidCallback? onTap;

  /// Whether it is on, for a menu's row that toggles; [child] says so to a screen reader. A browser passes it on only for a row with a role
  /// of its own.
  @internal
  final bool? checked;

  /// Called once a finger that is down has been on it for .15 s: for a row whose submenu opens beside it.
  @internal
  final VoidCallback? onRest;

  /// Whether that submenu is open. The finger that lifts on the row leaves it so.
  @internal
  final bool open;

  /// Whether a finger or a mouse doesn't choose it yet. A key and a screen reader always do.
  @internal
  final ValueGetter<bool>? waits;

  /// What is on it.
  final Widget child;

  @override
  State<GlassRow> createState() => _GlassRowState();
}

class _GlassRowState extends State<GlassRow> {
  _GlassRowsState? _in;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rows = context.dependOnInheritedWidgetOfExactType<_RowsIn>()?.rows;
    assert(rows != null, 'A GlassRow lies in GlassRows.');
    if (rows == _in) return;
    _in?._rows.remove(this);
    _in = rows?.._rows.add(this);
  }

  @override
  void dispose() {
    _in?._rows.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tap = widget.onTap,
        menu = context.dependOnInheritedWidgetOfExactType<RowsScope>() != null;
    return MergeSemantics(
      child: Semantics(
        button: !menu || knowsFlagsAlone && widget.checked == null,
        role: !menu
            ? null
            : widget.checked == null
            ? SemanticsRole.menuItem
            : SemanticsRole.menuItemCheckbox,
        enabled: tap != null,
        onTap: tap,
        child: FocusableActionDetector(
          enabled: tap != null,
          mouseCursor: tap == null
              ? MouseCursor.defer
              : SystemMouseCursors.click,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: RawPressAction<ActivateIntent>(() => tap?.call()),
          },
          onFocusChange: (on) => _in?._focused(this, on),
          child: widget.child,
        ),
      ),
    );
  }
}

/// The rows on glass that has opened, for the finger that opened it.
class OpenedRows {
  final _all = <_GlassRowsState>{};

  /// Whether there are none.
  bool get isEmpty => _all.isEmpty;

  /// That finger is at [at] on the screen. Rows whose submenu is open take none of it.
  void point(Offset at) {
    for (final rows in _all) {
      if (rows._covered != null) {
        rows._unmark();
      } else if (!rows._scrolls) {
        rows._slide(at);
      }
    }
  }

  /// It lets go there: on a row, which is chosen, or on rows whose submenu is open, which puts that away. On the row the submenu came out of, or
  /// beside them all, nothing happens.
  void choose(Offset at) {
    final free = [
          for (final rows in _all)
            if (rows._covered == null) rows,
        ],
        under = free.any((rows) => rows._holds(at))
            ? null
            : _all.where((rows) => rows._holds(at)).lastOrNull,
        shut = under?._rowAt(at)?.widget.open ?? false
            ? null
            : under?._covered?.shut;
    for (final rows in _all) {
      if (rows._covered != null) rows._unmark();
    }
    for (final rows in free) {
      if (!rows._scrolls) rows._choose(at);
    }
    shut?.call();
  }

  /// Something else has taken it.
  void leave() {
    for (final rows in _all) {
      rows._leave();
    }
  }
}

/// Tells rows whether they take no finger for now.
class RowsCovered extends InheritedWidget {
  /// Creates it.
  const RowsCovered({
    super.key,
    required this.covered,
    required this.shut,
    required super.child,
  });

  /// Whether a submenu of theirs is open, or they are on their way out.
  final bool covered;

  /// Puts that submenu away; null where there is none.
  final VoidCallback? shut;

  @override
  bool updateShouldNotify(RowsCovered old) =>
      covered != old.covered || shut != old.shut;
}

/// Tells rows which glass they lie on.
class RowsScope extends InheritedWidget {
  /// Creates it.
  const RowsScope({
    super.key,
    required this.opened,
    this.label,
    required super.child,
  });

  /// The rows on it.
  final OpenedRows opened;

  /// What a screen reader calls the menu that the rows make.
  final String? label;

  @override
  bool updateShouldNotify(RowsScope old) =>
      opened != old.opened || label != old.label;
}

class _Mark extends ChangeNotifier {
  _Mark(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  // Per second: how fast it glides, without swinging, and how fast it comes and goes.
  static const _glide = 52.0, _fade = 13.0;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Rect _rect = Rect.zero, _to = Rect.zero, _speed = Rect.zero;
  double _share = 0, _goal = 0;

  void show(Rect at, double share, {required bool still}) {
    if (at == _to && share == _goal && (_share > 0 || _ticker.isActive)) return;
    if (_share < .02 || still) {
      _rect = at;
      _speed = Rect.zero;
    }
    _to = at;
    _goal = share;
    _start();
  }

  void hide() {
    if (_goal == 0) return;
    _goal = 0;
    _start();
  }

  /// Gone at once.
  void clear() {
    _share = _goal = 0;
    _ticker.stop();
    notifyListeners();
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6, e = math.exp(-_glide * dt);
    _last = now;
    (double, double) step(double x, double v, double to) {
      final d = x - to, k = v + _glide * d;
      return (to + (d + k * dt) * e, (v - _glide * k * dt) * e);
    }

    final (l, vl) = step(_rect.left, _speed.left, _to.left);
    final (t, vt) = step(_rect.top, _speed.top, _to.top);
    final (r, vr) = step(_rect.right, _speed.right, _to.right);
    final (b, vb) = step(_rect.bottom, _speed.bottom, _to.bottom);
    _rect = Rect.fromLTRB(l, t, r, b);
    _speed = Rect.fromLTRB(vl, vt, vr, vb);
    _share = _goal + (_share - _goal) * math.exp(-_fade * dt);
    final far = [
      l - _to.left,
      t - _to.top,
      r - _to.right,
      b - _to.bottom,
    ].any((d) => d.abs() > .05);
    if (!far && (_share - _goal).abs() < .004) {
      _rect = _to;
      _speed = Rect.zero;
      _share = _goal;
      _ticker.stop();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.mark, this.color, this.radius) : super(repaint: mark);

  final _Mark mark;
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (mark._share == 0) return;
    final r = math.min(radius, mark._rect.shortestSide / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(mark._rect, Radius.circular(r)),
      Paint()..color = color.withValues(alpha: color.a * mark._share),
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      mark != old.mark || color != old.color || radius != old.radius;
}
