import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

// The start of a pop-up button, up to its arrows.
final MacOs9Picture _start = MacOs9Picture(const [
  '..200000',
  '.0ffffff',
  '2fdddddd',
  '0fdddddd',
  '0fdddddd',
  '2fdddddd',
  '.0aaaaaa',
  '..200000',
]);
final MacOs9Picture _startOff = MacOs9Picture(const [
  '..888888',
  '.8dddddd',
  '8ddddddd',
  '8ddddddd',
  '8ddddddd',
  '8ddddddd',
  '.8dddddd',
  '..888888',
]);
// The end with its arrows: one column of it fills the room.
final MacOs9Picture _end = MacOs9Picture(const [
  '00000002..',
  'dddddddb0.',
  'adfffffda2',
  'adfdddda70',
  'adfdddda70',
  'addaaaa772',
  'ab7777770.',
  '00000002..',
]);
final MacOs9Picture _endPressed = MacOs9Picture(const [
  '00000002..',
  '444444440.',
  '5555555682',
  '5666666780',
  '5666666780',
  '5777777882',
  '888888880.',
  '00000002..',
]);
final MacOs9Picture _endOff = MacOs9Picture(const [
  '88888888..',
  'addddddd8.',
  'adddddddd8',
  'adddddddd8',
  'adddddddd8',
  'adddddddd8',
  'addddddd8.',
  '88888888..',
]);
// The button beside a field, which is round on both sides.
final MacOs9Picture _alone = MacOs9Picture(const [
  '..000000..',
  '.0dddddb0.',
  '0dfffffda0',
  '0dfdddda70',
  '0dfdddda70',
  '0ddaaaa770',
  'a07777770.',
  '..000000..',
]);
final MacOs9Picture _alonePressed = MacOs9Picture(const [
  '..000000..',
  '.04444440.',
  '0455555680',
  '0566666780',
  '0566666780',
  '0677777880',
  '.08888880.',
  '..000000..',
]);
final MacOs9Picture _aloneOff = MacOs9Picture(const [
  '..888888..',
  '.8dddddd8.',
  '8dddddddd8',
  '8dddddddd8',
  '8dddddddd8',
  '8dddddddd8',
  '.8dddddd8.',
  '..888888..',
]);

/// How wide the room of the two arrows is, in pixels, beside text in [style].
int macOs9ArrowsWidth(BuildContext context, TextStyle style) =>
    MacOs9Theme.isTouched(context)
    ? 34
    : 15 + 7 * macOs9TimesOf(context, style);

/// Draws a pop-up button over the whole of [canvas], with its arrows in the last
/// [arrows] pixels. They are dark with [isOpen].
void macOs9PopUpFace(
  MacOs9Canvas canvas,
  MacOs9ThemeData theme, {
  required int arrows,
  required bool isOpen,
  required bool disabled,
  Color? color,
  int times = 1,
  bool touched = false,
}) {
  final c = theme.colors;
  final h = canvas.height, at = canvas.width - arrows;
  canvas.stretch(
    disabled ? _startOff : _start,
    0,
    0,
    at,
    h,
    c,
    column: 4,
    row: 3,
  );
  if (color != null) canvas.rect(2, 2, at - 2, h - 4, color);
  canvas.stretch(
    disabled
        ? _endOff
        : isOpen
        ? _endPressed
        : _end,
    at,
    0,
    arrows,
    h,
    c,
    column: 4,
    row: 3,
  );
  _arrows(canvas, theme, at, arrows, isOpen, disabled, times, touched);
}

// Draws the two arrows in the middle of [w] pixels at [x].
void _arrows(
  MacOs9Canvas canvas,
  MacOs9ThemeData theme,
  int x,
  int w,
  bool pressed,
  bool disabled,
  int times,
  bool touched,
) {
  final c = theme.colors;
  final up = touched ? macOs9LargeArrowUp : macOs9ArrowUp;
  final down = touched ? macOs9LargeArrowDown : macOs9ArrowDown;
  final high = up.height * times, gap = 2 * times;
  final left = x + (w - up.width * times) ~/ 2;
  final top = (canvas.height - 2 * high - gap) ~/ 2;
  final color = disabled
      ? c.shades[8]
      : pressed
      ? c.onPressed
      : c.text;
  canvas
    ..picture(up, left, top, c, color: color, times: times)
    ..picture(down, left, top + high + gap, c, color: color, times: times);
}

/// The button with two arrows beside a field, which opens its menu.
class MacOs9ArrowsFace extends StatelessWidget {
  /// A button beside a field with text in [style].
  const MacOs9ArrowsFace({
    super.key,
    required this.style,
    required this.isOpen,
    required this.enabled,
  });

  /// The style of the text in the field.
  final TextStyle style;

  /// Whether the menu is open.
  final bool isOpen;

  /// Whether it can be pressed.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final enabled = this.enabled && MacOs9WindowScope.isActiveOf(context);
    final touched = MacOs9Theme.isTouched(context);
    final times = macOs9TimesOf(context, style);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.stretch(
          !enabled
              ? _aloneOff
              : isOpen
              ? _alonePressed
              : _alone,
          0,
          0,
          w,
          h,
          theme.colors,
          column: 4,
          row: 3,
        );
        _arrows(canvas, theme, 0, w, isOpen, !enabled, times, touched);
      },
      child: SizedBox(
        width: grid.size(macOs9ArrowsWidth(context, style)),
        height: grid.size(touched ? macOs9TouchHeight - 2 : 10 + 10 * times),
      ),
    );
  }
}
