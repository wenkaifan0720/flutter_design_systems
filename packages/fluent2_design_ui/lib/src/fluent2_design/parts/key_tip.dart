import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawMenuBar;

import '../theme.dart';
import 'windows.dart';

/// The names of a menu bar, or the rows of a menu in it.
///
/// Their letters hide while a menu is open from one of them: it takes the
/// letters then.
class Fluent2KeyTipLevel extends StatefulWidget {
  /// A level around [child].
  const Fluent2KeyTipLevel({required this.child, super.key});

  /// The names or the rows.
  final Widget child;

  @override
  State<Fluent2KeyTipLevel> createState() => _Fluent2KeyTipLevelState();
}

class _Fluent2KeyTipLevelState extends State<Fluent2KeyTipLevel> {
  _Level? _outer;
  int _menus = 0;

  // A menu opens from here while widgets build.
  void _count(int by) {
    _menus += by;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final outer = context.getInheritedWidgetOfExactType<_Level>();
    if (outer?.state == _outer?.state) return;
    _outer?.state._count(-1);
    _outer = outer?..state._count(1);
  }

  @override
  void dispose() {
    _outer?.state._count(-1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Level(
    state: this,
    depth: (_outer?.depth ?? -1) + 1,
    isCovered: _menus > 0,
    child: widget.child,
  );
}

class _Level extends InheritedWidget {
  const _Level({
    required this.state,
    required this.depth,
    required this.isCovered,
    required super.child,
  });

  final _Fluent2KeyTipLevelState state;

  // 0 for the bar, 1 for its menus, 2 for theirs.
  final int depth;
  final bool isCovered;

  @override
  bool updateShouldNotify(_Level old) =>
      isCovered != old.isCovered || depth != old.depth;
}

/// Shows the letter that chooses [child] with the keyboard, as WinUI's KeyTip:
/// under a name in the bar, beside a row of a menu.
class Fluent2KeyTip extends StatefulWidget {
  /// The [letter] of [child], while its menu bar shows them.
  const Fluent2KeyTip(this.letter, {required this.child, super.key});

  /// The letter; null for none.
  final String? letter;

  /// The name or the row.
  final Widget child;

  @override
  State<Fluent2KeyTip> createState() => _Fluent2KeyTipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('letter', letter, defaultValue: null));
  }
}

class _Fluent2KeyTipState extends State<Fluent2KeyTip> {
  final OverlayPortalController _tip = OverlayPortalController();
  bool _shown = false;
  int _depth = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Fluent2KeyTip old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final level = context.dependOnInheritedWidgetOfExactType<_Level>();
    _depth = level?.depth ?? 0;
    final shown =
        widget.letter != null &&
        level?.isCovered != true &&
        RawMenuBar.showsAccessKeysOf(context);
    if (shown == _shown) return;
    _shown = shown;
    // An overlay can't open while widgets build.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _tip.isShowing != _shown) _tip.toggle();
    });
  }

  @override
  Widget build(BuildContext context) => OverlayPortal.overlayChildLayoutBuilder(
    controller: _tip,
    overlayChildBuilder: (_, info) => Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _KeyTipLayout(
              MatrixUtils.transformRect(
                info.childPaintTransform,
                Offset.zero & info.childSize,
              ),
              depth: _depth,
              direction: Directionality.of(context),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Fluent2WinMetrics.keyTipBorder),
              child: ColoredBox(
                color: Fluent2WinMetrics.keyTipFill,
                child: Padding(
                  padding: const EdgeInsets.all(
                    Fluent2WinMetrics.keyTipPadding,
                  ),
                  child: Text(
                    widget.letter?.toUpperCase() ?? '',
                    style: context.fluent2Theme.caption1.c(
                      Fluent2WinMetrics.keyTipInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    child: widget.child,
  );
}

// Where WinUI puts it (KeytipAutomaticPlacementAlgorithm.cpp): at an edge of
// its control, in the middle of that side, whole in the window, and where it
// covers no other control: under a name, before a row, after one of a submenu,
// whose menu is before it.
class _KeyTipLayout extends SingleChildLayoutDelegate {
  const _KeyTipLayout(
    this.target, {
    required this.depth,
    required this.direction,
  });

  final Rect target;
  final int depth;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    double within(double at, double room) =>
        at.clamp(0, room < 0 ? 0 : room).toDouble();
    final room = Size(size.width - child.width, size.height - child.height);
    final double x, y;
    if (depth == 0) {
      x = target.center.dx - child.width / 2;
      y = target.bottom;
    } else {
      final left = target.left - child.width, right = target.right;
      final toLeft = (depth == 1) == (direction == TextDirection.ltr);
      x = toLeft
          ? (left < 0 ? right : left)
          : (right > room.width ? left : right);
      y = target.center.dy - child.height / 2;
    }
    return Offset(within(x, room.width), within(y, room.height));
  }

  @override
  bool shouldRelayout(_KeyTipLayout old) =>
      old.target != target || old.depth != depth || old.direction != direction;
}
