import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'common.dart';
import 'repeat.dart';

// How large the two buttons are, and whether they stand side by side.
({bool beside, double width, int times}) _sizeOf(BuildContext context) {
  final grid = WinXpGrid.of(context);
  // With a finger they stand side by side, large enough each.
  final touch = RawTapTargets.of(context).sizeOn();
  final beside = touch.height > grid.size(21);
  final words = WinXpTheme.of(context).textTheme.body;
  final times = winXpTimesOf(context, words);
  return (
    beside: beside,
    width: beside ? touch.width : grid.size(15 * times),
    times: times,
  );
}

/// A field with two small buttons at its end, to change what is in it.
class WinXpSpin extends StatelessWidget {
  /// [field] with its buttons, two [WinXpSpinFace]s that can be pressed.
  const WinXpSpin({
    super.key,
    required this.field,
    required this.decrement,
    required this.increment,
    required this.onPressed,
  });

  /// The field. It leaves [widthOf] free at its end.
  final Widget field;

  /// The lower button.
  final Widget decrement;

  /// The upper button.
  final Widget increment;

  /// Called when the mouse presses one of them, to bring the keyboard to the
  /// field. A finger doesn't, or it would open the phone's keyboard.
  final VoidCallback? onPressed;

  /// The width of the buttons.
  static double widthOf(BuildContext context) {
    final size = _sizeOf(context);
    return size.beside ? 2 * size.width : size.width;
  }

  Widget _pressed(Widget button) => TextFieldTapRegion(
    child: Listener(
      onPointerDown: (event) {
        if (event.kind == PointerDeviceKind.mouse) onPressed?.call();
      },
      child: button,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final unit = WinXpGrid.of(context).unit, edge = 2 * unit;
    final size = _sizeOf(context);
    final Color face = WinXpTheme.of(context).colors.face;
    return Stack(
      children: [
        field,
        PositionedDirectional(
          top: edge,
          bottom: edge,
          end: edge,
          width: widthOf(context),
          child: size.beside
              ? Row(
                  children: [
                    Expanded(child: _pressed(decrement)),
                    Expanded(child: _pressed(increment)),
                  ],
                )
              : Column(
                  children: [
                    Expanded(child: _pressed(increment)),
                    // The line between them reaches the edge and the text.
                    SizedBox(
                      height: unit,
                      width: double.infinity,
                      child: WinXpPaint(
                        painter: (canvas) =>
                            canvas.rect(-1, 0, canvas.width + 2, 1, face),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    Expanded(child: _pressed(decrement)),
                  ],
                ),
        ),
      ],
    );
  }
}

/// How one of the buttons of a [WinXpSpin] looks.
class WinXpSpinFace extends StatelessWidget {
  /// The upper button with [isIncrement].
  const WinXpSpinFace({
    super.key,
    required this.isIncrement,
    this.states = const {},
  });

  /// Whether its arrow points up.
  final bool isIncrement;

  /// The states it shows.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    return WinXpArrowFace(
      arrow: isIncrement ? WinXpArrow.up : WinXpArrow.down,
      times: _sizeOf(context).times,
      states: states,
    );
  }
}

/// A button of a [WinXpSpin] that calls [onStep] as it is pressed, and again and
/// again while it is held.
class WinXpSpinButton extends StatelessWidget {
  /// The upper button with [isIncrement].
  const WinXpSpinButton({
    super.key,
    required this.isIncrement,
    required this.onStep,
    this.mouseCursor,
  });

  /// Whether its arrow points up.
  final bool isIncrement;

  /// Changes the value by one step; null disables the button.
  final VoidCallback? onStep;

  /// The mouse cursor over it.
  final MouseCursor? mouseCursor;

  @override
  Widget build(BuildContext context) => WinXpRepeat(
    onStep: onStep,
    first: const Duration(milliseconds: 600),
    next: const Duration(milliseconds: 100),
    mouseCursor: mouseCursor,
    builder: (context, states) =>
        WinXpSpinFace(isIncrement: isIncrement, states: states),
  );
}
