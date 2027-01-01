import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawHaptics;

/// An iPhone's scroll indicator, while a list moves and for a second after it: 3 points wide, 3 from the side and 3 inside the room the bars leave
/// (MediaQuery's padding), black at 35 % on a light page and white at 49 % on a dark one; it fades in about a sixth of a second.
///
/// A finger that rests on it takes it, and the list goes with the finger as far as the indicator does: through a long list in one pull.
class ScrollIndicator extends RawScrollbar {
  /// Round [child], the list of [controller].
  const ScrollIndicator({
    super.key,
    required bool dark,
    super.controller,
    required super.child,
  }) : super(
         thickness: thin,
         radius: const Radius.circular(thin / 2),
         crossAxisMargin: 3,
         mainAxisMargin: 3,
         // Flutter's would go with a finger at once, where that scrolls the page.
         interactive: false,
         timeToFade: const Duration(milliseconds: 1000),
         fadeDuration: const Duration(milliseconds: 160),
         thumbColor: dark ? const Color(0x7DFFFFFF) : const Color(0x59000000),
       );

  /// How wide it is, and how wide while a finger has it.
  static const thin = 3.0, wide = 8.0;

  @override
  RawScrollbarState<ScrollIndicator> createState() => _ScrollIndicatorState();
}

// Measured on iOS 27.2: a finger rests .25 s on it, then it is 8 wide in .1 s, and 3 again in .2 s once let go. The list stops where it was let go.
class _ScrollIndicatorState extends RawScrollbarState<ScrollIndicator> {
  static const _rest = Duration(milliseconds: 250);

  late final _wide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
    reverseDuration: const Duration(milliseconds: 200),
  )..addListener(_widen);
  late final _eased = CurvedAnimation(
    parent: _wide,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  Offset? _last; // where the finger that has it is, as far as the list goes

  void _widen() {
    final width =
        ScrollIndicator.thin +
        (ScrollIndicator.wide - ScrollIndicator.thin) * _eased.value;
    scrollbarPainter.updateThickness(width, Radius.circular(width / 2));
  }

  @override
  void updateScrollbarPainter() {
    super.updateScrollbarPainter();
    _widen();
  }

  ScrollPosition? get _position => switch (widget.controller) {
    final list?
        when list.positions.length == 1 &&
            list.position.hasContentDimensions &&
            list.position.maxScrollExtent > list.position.minScrollExtent =>
      list.position,
    _ => null,
  };

  // Whether a finger comes down on it, up to 24 points from its middle.
  bool _takes(PointerDownEvent event) {
    final box = context.findRenderObject();
    if (_last != null || box is! RenderBox || _position == null) return false;
    final x = box.globalToLocal(event.position).dx;
    if (x > 48 && x < box.size.width - 48) return false;
    scrollbarPainter.ignorePointer = false;
    final over = isPointerOverThumb(event.position, PointerDeviceKind.touch);
    scrollbarPainter.ignorePointer = true;
    return over;
  }

  void _take(LongPressStartDetails details) {
    if (_position == null) return;
    handleThumbPress();
    handleThumbPressStart(_last = details.localPosition);
    _wide.forward();
    RawHaptics.of(context).longPress?.call();
  }

  // Not past the list's ends, where a pull would refresh it.
  void _pull(LongPressMoveUpdateDetails details) {
    final position = _position, last = _last;
    if (position == null || last == null) return;
    final points = scrollbarPainter.getTrackToScroll(1);
    if (points <= 0) return;
    final up = axisDirectionIsReversed(position.axisDirection);
    final back = (position.minScrollExtent - position.pixels) / points,
        on = (position.maxScrollExtent - position.pixels) / points;
    handleThumbPressUpdate(
      _last = Offset(
        last.dx,
        details.localPosition.dy.clamp(
          last.dy + (up ? -on : back).clamp(double.negativeInfinity, 0),
          last.dy + (up ? -back : on).clamp(0, double.infinity),
        ),
      ),
    );
  }

  void _letGo() {
    final last = _last;
    if (last == null) return;
    _last = null;
    if (_position != null) handleThumbPressEnd(last, Velocity.zero);
    _wide.reverse();
  }

  @override
  void dispose() {
    _eased.dispose();
    _wide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerCancel: (_) => _letGo(),
    child: RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        _Rest: GestureRecognizerFactoryWithHandlers<_Rest>(
          () => _Rest(_takes),
          (rest) => rest
            ..onLongPressStart = _take
            ..onLongPressMoveUpdate = _pull
            ..onLongPressEnd = (_) => _letGo(),
        ),
      },
      child: super.build(context),
    ),
  );
}

class _Rest extends LongPressGestureRecognizer {
  _Rest(this.takes)
    : super(
        duration: _ScrollIndicatorState._rest,
        supportedDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      );

  final bool Function(PointerDownEvent event) takes;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      takes(event) && super.isPointerAllowed(event);
}
