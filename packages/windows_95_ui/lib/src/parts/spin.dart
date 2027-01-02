import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'common.dart';
import 'repeat.dart';

final Win95Bitmap _up = Win95Bitmap(const ['.#.', '###']);
final Win95Bitmap _down = Win95Bitmap(const ['###', '.#.']);

// For a finger.
final Win95Bitmap _largeUp = Win95Bitmap(const [
  '...#...',
  '..###..',
  '.#####.',
  '#######',
]);

// How large the two buttons are, and whether they stand side by side.
({bool beside, double width, double height, int times}) _sizeOf(
  BuildContext context,
) {
  final grid = Win95Grid.of(context);
  // With a finger they stand side by side, large enough each.
  final touch = RawTapTargets.of(context).sizeOn();
  final beside = touch.height > grid.size(21);
  final words = Win95Theme.of(context).textTheme.body;
  final times = win95TimesOf(context, words);
  return (
    beside: beside,
    width: beside ? touch.width : grid.size(15 * times),
    // Two in the field, with a pixel between them.
    height: grid.size((win95LineOf(context, words) + 3) ~/ 2),
    times: times,
  );
}

/// A field with two small buttons at its end, to change what is in it.
class Win95Spin extends StatelessWidget {
  /// [field] with its buttons, two [Win95SpinFace]s that can be pressed.
  const Win95Spin({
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
    final edge = Win95Grid.of(context).size(2);
    final size = _sizeOf(context);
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
                    SizedBox(height: size.height, child: _pressed(increment)),
                    const Spacer(),
                    SizedBox(height: size.height, child: _pressed(decrement)),
                  ],
                ),
        ),
      ],
    );
  }
}

/// How one of the buttons of a [Win95Spin] looks.
class Win95SpinFace extends StatelessWidget {
  /// The upper button with [isIncrement].
  const Win95SpinFace({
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
    final size = _sizeOf(context);
    return Win95ArrowFace(
      arrow: size.beside
          ? (isIncrement ? _largeUp : win95ArrowDown)
          : (isIncrement ? _up : _down),
      times: size.times,
      at: size.beside || size.times > 1 ? null : 3,
      sinks: true,
      states: states,
    );
  }
}

/// A button of a [Win95Spin] that calls [onStep] as it is pressed, and again and
/// again while it is held.
class Win95SpinButton extends StatelessWidget {
  /// The upper button with [isIncrement].
  const Win95SpinButton({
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
  Widget build(BuildContext context) => Win95Repeat(
    onStep: onStep,
    first: const Duration(milliseconds: 600),
    next: const Duration(milliseconds: 100),
    mouseCursor: mouseCursor,
    builder: (context, states) =>
        Win95SpinFace(isIncrement: isIncrement, states: states),
  );
}
