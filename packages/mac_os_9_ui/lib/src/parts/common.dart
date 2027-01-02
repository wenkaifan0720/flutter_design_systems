import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

/// An arrow that points up, as on the little arrows of a number field.
final MacOs9Picture macOs9ArrowUp = MacOs9Picture(const [
  '...I...',
  '..III..',
  '.IIIII.',
  'IIIIIII',
]);

/// An arrow that points down.
final MacOs9Picture macOs9ArrowDown = MacOs9Picture(const [
  'IIIIIII',
  '.IIIII.',
  '..III..',
  '...I...',
]);

/// The same arrows for a finger.
final MacOs9Picture macOs9LargeArrowUp = MacOs9Picture(const [
  '.....I.....',
  '....III....',
  '...IIIII...',
  '..IIIIIII..',
  '.IIIIIIIII.',
  'IIIIIIIIIII',
]);

/// The one that points down.
final MacOs9Picture macOs9LargeArrowDown = MacOs9Picture(const [
  'IIIIIIIIIII',
  '.IIIIIIIII.',
  '..IIIIIII..',
  '...IIIII...',
  '....III....',
  '.....I.....',
]);

/// The height that a control has with a finger, in pixels: that of the area to
/// press, [MacOs9Theme.tapTargets].
const int macOs9TouchHeight = 40;

/// Draws two lines round an area of [w] by [h] pixels at [x], [y], as round
/// what has the focus. Their outer corners are left out.
void macOs9FocusLines(
  MacOs9Canvas canvas,
  int x,
  int y,
  int w,
  int h,
  Color color,
) => canvas
  ..rect(x - 1, y - 2, w + 2, 1, color)
  ..rect(x - 2, y - 1, w + 4, 1, color)
  ..rect(x - 2, y, 2, h, color)
  ..rect(x + w, y, 2, h, color)
  ..rect(x - 2, y + h, w + 4, 1, color)
  ..rect(x - 1, y + h + 1, w + 2, 1, color);

/// The light and dark lines on both sides of a title, over the whole width of
/// [canvas], in a title bar of [height] pixels.
void macOs9Stripes(
  MacOs9Canvas canvas,
  int height, {
  required Color light,
  required Color dark,
}) {
  // A higher bar keeps some room over and under them.
  final pairs = height < 30 ? (height - 10) ~/ 2 : height ~/ 5;
  final from = (height - 2 * pairs) ~/ 2 - (height < 30 ? 1 : 0);
  for (var i = 0; i < pairs; i++) {
    canvas
      ..rect(0, from + 2 * i, canvas.width - 1, 1, light)
      ..rect(1, from + 2 * i + 1, canvas.width - 1, 1, dark);
  }
}

/// The mouse cursor for something that can be pressed: an arrow, unless one of
/// [layers] sets another.
WidgetStateMouseCursor macOs9Cursor(List<MacOs9Style?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          MacOs9StyleOf(layers, states).mouseCursor ?? SystemMouseCursors.basic,
    );

/// The height of a line of text in [style], in pixels.
int macOs9LineOf(BuildContext context, TextStyle style) =>
    MacOs9Grid.of(context)
        .ceil((style.fontSize ?? 12) * (style.height ?? 16 / 12));

/// How many times as large as at first the text in [style] is, for the marks
/// that grow with it.
int macOs9TimesOf(BuildContext context, TextStyle style) => math.max(
  1,
  MacOs9Grid.of(context).round(
    (style.fontSize ?? 12) / (macOs9LetterSizeOf(style.fontFamily) ?? 12),
  ),
);

/// The width of [words] in [style], in pixels, in one line.
int macOs9WidthOf(BuildContext context, String words, TextStyle style) {
  final grid = MacOs9Grid.of(context);
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: style.copyWith(
        fontSize: ((style.fontSize ?? 12) * grid.devicePixelRatio)
            .roundToDouble(),
      ),
    ),
    textDirection: Directionality.of(context),
    maxLines: 1,
  )..layout();
  final width = painter.width / grid.devicePixels;
  painter.dispose();
  return (width - 1e-6).ceil();
}

/// The strong letters in the size of the notes, for a word on something
/// small.
TextStyle macOs9SmallTitle(BuildContext context) {
  final theme = MacOs9Theme.of(context).textTheme;
  final small = theme.caption.fontSize!, unit = MacOs9Grid.of(context).unit;
  final (letters, times) = MacOs9TextTheme.lettersNear(
    macOs9FontFamily,
    small / unit,
  );
  return theme.body.copyWith(
    fontFamily: macOs9RegisteredFamily(
      macOs9FamilyOf(macOs9FontFamily, letters),
    ),
    fontSize: letters * times * unit,
    height: macOs9LetterSizes[macOs9FontFamily]![letters]! / letters,
  );
}

/// The first of [styles] in which [words] are at most [width] pixels wide, or the
/// last one.
TextStyle macOs9Fitting(
  BuildContext context,
  String words,
  List<TextStyle> styles,
  int width,
) => styles.firstWhere(
  (style) => macOs9WidthOf(context, words, style) <= width,
  orElse: () => styles.last,
);

/// The height of a row that is [pixels] high, in pixels: with a finger high
/// enough to press.
int macOs9RowHeight(BuildContext context, int pixels) => math.max(
  pixels,
  MacOs9Grid.of(context).ceil(RawTapTargets.of(context).sizeOn().height),
);

/// Moves [child] by [x] and [y] pixels without changing the layout.
Widget macOs9Shift(BuildContext context, int x, int y, Widget child) {
  final unit = MacOs9Grid.of(context).unit;
  return Transform.translate(offset: Offset(x * unit, y * unit), child: child);
}

/// The style of the package's letters of [family] that are drawn for [size] pixels,
/// [times] as large, whatever the user's text size is.
TextStyle macOs9LettersAt(
  BuildContext context,
  String family,
  int size, [
  int times = 1,
]) => MacOs9Theme.of(context).textTheme.caption.copyWith(
  fontFamily: macOs9RegisteredFamily(macOs9FamilyOf(family, size)),
  fontSize: size * times * MacOs9Grid.of(context).unit,
  height: macOs9LetterSizes[family]![size]! / size,
);

/// An icon of 16 pixels, [times] as large, and pale when it is [disabled].
Widget macOs9Icon(
  BuildContext context,
  Widget icon, {
  int times = 1,
  bool disabled = false,
}) {
  final grid = MacOs9Grid.of(context);
  return SizedBox.square(
    dimension: grid.size(16 * times),
    child: MacOs9GridScope(
      grid: times == 1 ? grid : grid.enlarged(times),
      child: disabled ? Opacity(opacity: .5, child: icon) : icon,
    ),
  );
}

/// The room over and under a [line] of text in a control, [top] and [bottom]
/// pixels with a mouse. With a finger the control is higher, with the text in
/// its middle.
(int, int) macOs9RoomAbout(
  BuildContext context,
  int line,
  int top,
  int bottom,
) {
  if (!MacOs9Theme.isTouched(context) ||
      top + line + bottom >= macOs9TouchHeight) {
    return (top, bottom);
  }
  final above = (macOs9TouchHeight - line) ~/ 2;
  return (above, macOs9TouchHeight - line - above);
}

/// A label: [child] in [style] and [color].
///
/// A [Text] or a [RichText] is placed in a [MacOs9DeviceBox]; any other widget
/// only gets the style and the colour.
Widget macOs9Label(
  Widget child, {
  required TextStyle style,
  required Color color,
  int? maxLines = 1,
  TextAlign? textAlign,
  AlignmentGeometry alignment = AlignmentDirectional.topStart,
}) {
  final words = DefaultTextStyle.merge(
    style: style.copyWith(color: color),
    maxLines: maxLines,
    textAlign: textAlign,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    child: child,
  );
  return child is Text || child is RichText
      ? MacOs9DeviceBox(
          alignment: alignment,
          style: style.copyWith(color: color),
          child: words,
        )
      : Align(
          alignment: alignment,
          widthFactor: 1,
          heightFactor: 1,
          child: words,
        );
}

/// A padding in whole pixels; [start] and [end] follow the text direction.
Widget macOs9Padding(
  BuildContext context,
  Widget child, {
  int start = 0,
  int top = 0,
  int end = 0,
  int bottom = 0,
}) {
  final unit = MacOs9Grid.of(context).unit;
  return Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      start * unit,
      top * unit,
      end * unit,
      bottom * unit,
    ),
    child: child,
  );
}

/// The line round a checkbox, a radio button and a switch: black, which couldn't
/// be seen on dark grey, and so a light one there.
Color macOs9BoxLine(MacOs9Colors c) =>
    c.isDark ? Color.lerp(c.face, c.text, .5)! : c.shades[0];

/// Marks a menu bar, or a menu with what it belongs to. While the focus is in the
/// menu, the list or the tree that had it before still looks as if it had it.
class MacOs9MenuFocus extends StatelessWidget {
  /// Marks [child], which is a menu or a menu bar.
  const MacOs9MenuFocus({super.key, required this.child}) : _isMenu = true;

  /// Marks [child], which a menu belongs to and which isn't one.
  const MacOs9MenuFocus.page({super.key, required this.child})
    : _isMenu = false;

  /// The menu, or the page below it.
  final Widget child;

  final bool _isMenu;

  /// Whether the focus is in a menu or a menu bar.
  static bool get isInMenu =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<MacOs9MenuFocus>()
          ?._isMenu ??
      false;

  @override
  Widget build(BuildContext context) => child;
}

/// A circle of [size] pixels, [line] pixels thick.
void macOs9Ring(
  MacOs9Canvas canvas,
  int x,
  int y,
  int size,
  Color color,
  int line,
) {
  for (var row = 0; row < size; row++) {
    final wide = macOs9DiscRow(size, row);
    final inside = row < line || row >= size - line
        ? 0
        : macOs9DiscRow(size - 2 * line, row - line);
    final from = x + (size - wide) ~/ 2, side = (wide - inside) ~/ 2;
    if (inside == 0) {
      canvas.rect(from, y + row, wide, 1, color);
    } else {
      canvas
        ..rect(from, y + row, side, 1, color)
        ..rect(from + wide - side, y + row, side, 1, color);
    }
  }
}

// How wide [row] of a disc of [size] pixels is.
/// The width of [row] in a disc of [size] pixels.
int macOs9DiscRow(int size, int row) {
  final up = (2 * row + 1 - size) / size;
  final wide = size * math.sqrt(1 - up * up);
  return size - 2 * ((size - wide) / 2).round();
}

/// A full circle of [size] pixels.
void macOs9Disc(MacOs9Canvas canvas, int x, int y, int size, Color color) {
  for (var row = 0; row < size; row++) {
    final wide = macOs9DiscRow(size, row);
    canvas.rect(x + (size - wide) ~/ 2, y + row, wide, 1, color);
  }
}
