import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'looks.dart';

/// Which of the small buttons in a field it is.
enum WinXpArrow {
  /// The one that opens a list.
  open,

  /// The upper one of a number field.
  up,

  /// The lower one of a number field.
  down,
}

/// A small button inside a field, with an arrow. It fills its box.
class WinXpArrowFace extends StatelessWidget {
  /// A button with [arrow] on it.
  const WinXpArrowFace({
    super.key,
    required this.arrow,
    this.times = 1,
    this.states = const {},
  });

  /// Which one it is.
  final WinXpArrow arrow;

  /// How many times as large the arrow is, beside larger text.
  final int times;

  /// The states it shows.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final WinXpColors c = WinXpTheme.of(context).colors;
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final ink = disabled ? c.disabledLine : c.arrow;
    final (
      WinXpSurface face,
      WinXpSurface sign,
      int w,
      int h,
    ) = switch (arrow) {
      WinXpArrow.open => (
        winXpArrowLook(
          c,
          hovered: hovered,
          pressed: pressed,
          disabled: disabled,
        ),
        winXpArrowSign(ink),
        9,
        6,
      ),
      WinXpArrow.up || WinXpArrow.down => (
        winXpStepLook(
          c,
          up: arrow == WinXpArrow.up,
          hovered: hovered,
          pressed: pressed,
          disabled: disabled,
        ),
        winXpStepSign(ink, up: arrow == WinXpArrow.up),
        7,
        4,
      ),
    };
    return WinXpPaint(
      painter: (canvas) {
        canvas
          ..surface(face)
          ..surface(
            sign,
            times: times,
            area: (
              x: (canvas.width - w * times) ~/ 2,
              // Between two rows it is the lower one.
              y: (canvas.height - h * times + 1) ~/ 2,
              w: w,
              h: h,
            ),
          );
      },
      child: const SizedBox.expand(),
    );
  }
}
