import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A phone's page with the bar of the places at its foot, for an edition whose bar
/// is not in a [RawAdaptiveShell]; it moves as that one does.
///
/// While something is open the bar is away. It slides out at the window's foot, and
/// the page has the whole height at once: it is laid out anew once, and not in
/// every frame. On its way back the bar slides in over the page, which ends at the
/// bar once that stands.
class PageWithBar extends StatefulWidget {
  const PageWithBar({
    super.key,
    required this.shown,
    this.typing = false,
    this.clearsKeyboard = false,
    required this.bar,
    required this.child,
  });

  /// Whether the bar is there.
  final bool shown;

  /// Whether a keyboard is up that the whole of this ends at: the bar goes and
  /// comes back with it, at once.
  final bool typing;

  /// Whether the page ends at the top of a keyboard that is higher than the bar.
  /// The bar stays where it is, under the keyboard.
  final bool clearsKeyboard;

  final Widget bar;
  final Widget child;

  /// How far the bar stands over the page round [context], above the safe area: 0
  /// where the page ends at the bar. A button at the page's foot that adds it to
  /// the safe area keeps its place as the bar goes and comes.
  static double overOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarOver>()?.high ?? 0;

  @override
  State<PageWithBar> createState() => _PageWithBarState();
}

class _PageWithBarState extends State<PageWithBar>
    with SingleTickerProviderStateMixin {
  static const _motion = RawMotion.spring(dampingRatio: 1, stiffness: 700);

  bool get _shown => widget.shown && !widget.typing;

  // How much of the bar has come, from 0 to 1.
  late final _way = AnimationController.unbounded(
    vsync: this,
    value: _shown ? 1 : 0,
  )..addStatusListener(_settled);

  // Whether the page ends at the bar.
  late bool _hasRoom = _shown;

  double _high = 0;

  void _settled(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() => _hasRoom = _shown);
    }
  }

  // Called as the bar is laid out: what stands above it hears of it after that.
  void _measured(double high) {
    if (high == _high) return;
    _high = high;
    if (_hasRoom) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    }, debugLabel: 'PageWithBar.measured');
  }

  @override
  void didUpdateWidget(PageWithBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasShown = oldWidget.shown && !oldWidget.typing;
    if (_shown == wasShown) return;
    if (widget.typing != oldWidget.typing || rawReduceMotionOf(context)) {
      _way.value = _shown ? 1 : 0;
      _hasRoom = _shown;
      return;
    }
    _hasRoom = false;
    _way.animateWith(
      rawSpringSimulation(
        RawMotionPolicy.of(context).springOf(_motion),
        from: _way.value,
        to: _shown ? 1 : 0,
        velocity: _way.velocity,
      ),
    );
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = widget.clearsKeyboard ? media.viewInsets.bottom : 0.0;
    final clear = _hasRoom || widget.typing || keyboard > 0;
    return CustomMultiChildLayout(
      delegate: _BarAtFoot(
        _way,
        hasRoom: _hasRoom,
        keyboard: keyboard,
        onMeasured: _measured,
      ),
      children: [
        LayoutId(
          id: _Slot.page,
          child: MediaQuery(
            data: media.copyWith(
              padding: clear ? media.padding.copyWith(bottom: 0) : null,
              viewPadding: clear ? media.viewPadding.copyWith(bottom: 0) : null,
              viewInsets: widget.clearsKeyboard
                  ? media.viewInsets.copyWith(bottom: 0)
                  : null,
            ),
            child: _BarOver(
              clear ? 0 : math.max(0, _high - media.viewPadding.bottom),
              child: RepaintBoundary(child: widget.child),
            ),
          ),
        ),
        if (_shown || _way.value > 0)
          LayoutId(
            id: _Slot.bar,
            child: MediaQuery(
              // At the foot it has nothing of the status bar, and it is as high as
              // it was while the keyboard comes up over it.
              data: media.copyWith(
                viewInsets: widget.clearsKeyboard
                    ? media.viewInsets.copyWith(bottom: 0)
                    : null,
                padding: media.padding.copyWith(
                  top: 0,
                  bottom: widget.clearsKeyboard
                      ? media.viewPadding.bottom
                      : null,
                ),
                viewPadding: media.viewPadding.copyWith(top: 0),
              ),
              child: IgnorePointer(
                ignoring: !_shown,
                child: ExcludeFocus(
                  excluding: !_shown,
                  child: ExcludeSemantics(
                    excluding: !_shown,
                    child: widget.bar,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// How far the bar stands over the page, above the safe area.
class _BarOver extends InheritedWidget {
  const _BarOver(this.high, {required super.child});

  final double high;

  @override
  bool updateShouldNotify(_BarOver oldWidget) => high != oldWidget.high;
}

enum _Slot { page, bar }

class _BarAtFoot extends MultiChildLayoutDelegate {
  _BarAtFoot(
    this.way, {
    required this.hasRoom,
    required this.keyboard,
    required this.onMeasured,
  }) : super(relayout: way);

  final Animation<double> way;
  final bool hasRoom;
  final double keyboard;
  final ValueChanged<double> onMeasured;

  @override
  void performLayout(Size size) {
    var high = 0.0;
    if (hasChild(_Slot.bar)) {
      high = layoutChild(
        _Slot.bar,
        BoxConstraints(
          minWidth: size.width,
          maxWidth: size.width,
          maxHeight: size.height,
        ),
      ).height;
      onMeasured(high);
      positionChild(_Slot.bar, Offset(0, size.height - high * way.value));
    }
    final foot = math.max(hasRoom ? high : 0.0, keyboard);
    layoutChild(
      _Slot.page,
      BoxConstraints.tight(Size(size.width, math.max(0, size.height - foot))),
    );
    positionChild(_Slot.page, Offset.zero);
  }

  @override
  bool shouldRelayout(_BarAtFoot oldDelegate) =>
      way != oldDelegate.way ||
      hasRoom != oldDelegate.hasRoom ||
      keyboard != oldDelegate.keyboard;
}
