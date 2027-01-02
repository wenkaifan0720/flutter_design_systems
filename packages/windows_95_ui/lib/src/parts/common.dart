import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';

/// The arrow of a combobox.
final Win95Bitmap win95ArrowDown = Win95Bitmap(const [
  '#######',
  '.#####.',
  '..###..',
  '...#...',
]);

final Win95Bitmap _largeArrowDown = Win95Bitmap(const [
  '#########',
  '.#######.',
  '..#####..',
  '...###...',
  '....#....',
]);

/// The arrow of a row that opens another list.
final Win95Bitmap win95ArrowBeside = Win95Bitmap(const [
  '#...',
  '##..',
  '###.',
  '####',
  '###.',
  '##..',
  '#...',
]);

/// Whether marks are drawn in their larger form, for a finger. Beside the
/// smallest letters, which are enlarged for some text sizes, they aren't: they are
/// enlarged with them.
bool win95HasLargeMarks(BuildContext context) =>
    Win95Theme.isTouched(context) &&
    win95LetterSizeOf(Win95Theme.of(context).textTheme.body.fontFamily) !=
        win95FontSize;

/// The arrow of a field that opens a list, larger with a finger.
Win95Bitmap win95ArrowFor(BuildContext context) =>
    win95HasLargeMarks(context) ? _largeArrowDown : win95ArrowDown;

/// How wide the button with that arrow is, beside text in [style].
int win95ArrowWidth(BuildContext context, TextStyle style) =>
    (win95HasLargeMarks(context) ? 28 : 16) * win95TimesOf(context, style);

/// The mark of a checkbox, and of a command that is switched on.
final Win95Bitmap win95Tick = Win95Bitmap(const [
  '......#',
  '.....##',
  '#...###',
  '##.###.',
  '#####..',
  '.###...',
  '..#....',
]);

/// Marks a menu bar, or a menu with what it belongs to. While the focus is in the
/// menu, the rows that had it before still look as if they had it.
class Win95MenuFocus extends StatelessWidget {
  /// Marks [child], which is a menu or a menu bar.
  const Win95MenuFocus({super.key, required this.child}) : _isMenu = true;

  /// Marks [child], which a menu belongs to and which isn't one.
  const Win95MenuFocus.page({super.key, required this.child}) : _isMenu = false;

  /// The menu, or the page below it.
  final Widget child;

  final bool _isMenu;

  /// Whether the focus is in a menu or a menu bar.
  static bool get isInMenu =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<Win95MenuFocus>()
          ?._isMenu ??
      false;

  @override
  Widget build(BuildContext context) => child;
}

/// Tells a button whether the menu that it opens is open.
class Win95Opened extends InheritedWidget {
  /// The buttons in [child] belong to a menu that [isOpen], or isn't.
  const Win95Opened({super.key, required this.isOpen, required super.child});

  /// Whether the menu is open.
  final bool isOpen;

  /// Whether the menu of the button at [context] is open; false without one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95Opened>()?.isOpen ??
      false;

  @override
  bool updateShouldNotify(Win95Opened oldWidget) => isOpen != oldWidget.isOpen;
}

/// The colours of some lines, which aren't the same ones in light and dark mode.
extension Win95Lines on Win95Colors {
  /// Between the dots of [face] in a pattern, as on a scroll bar.
  Color get pattern => isDark ? Color.lerp(face, light, .28)! : light;

  /// Below a sign that is switched off, as if it were cut in.
  Color get cut => isDark ? shadow : light;

  /// Round the default button.
  Color get frame => isDark ? Color.lerp(face, text, .8)! : darkShadow;

  /// Round a list that is open over the page.
  Color get listFrame => isDark ? light : darkShadow;

  /// The columns of a chart.
  Color get column => const Color(0xFF008080);

  /// The tick of some work that is done.
  Color get done => isDark ? const Color(0xFF5FD35F) : const Color(0xFF008000);

  /// The upper edge of a message of one's own.
  Color get bubbleLight =>
      isDark ? const Color(0xFF5A96E0) : const Color(0xFF8080FF);

  /// The dots in the place of something that is loading.
  Color get placeholder =>
      isDark ? const Color(0xFF6A6A6E) : const Color(0xFFA0A0A0);

  /// Between the rows of a tree.
  Color get treeLine => isDark ? light : shadow;

  /// Behind the days of a range, with a finger.
  Color get rangeField =>
      isDark ? const Color(0xFF1F3F66) : const Color(0xFFB9C6EE);

  /// Round a checkbox, to be seen on a dark [field]; null leaves its edge.
  Color? get boxFrame => isDark ? Color.lerp(face, text, .42) : null;
}

/// Draws a button that stays pressed, over the whole [canvas].
void win95StaysPressed(Win95Canvas canvas, Win95Colors c) {
  final w = canvas.width, h = canvas.height;
  canvas
    ..chequer(2, 2, w - 4, h - 4, c.face, c.pattern)
    ..edge(Win95Edge.pressed, c)
    ..rect(w - 2, 1, 1, h - 3, c.face)
    ..rect(1, h - 2, w - 2, 1, c.face);
}

/// How large a checkbox is, in pixels: larger with a finger.
int win95TickBoxSize(BuildContext context) =>
    win95HasLargeMarks(context) ? 17 : 13;

final Win95Bitmap _largeTick = Win95Bitmap(const [
  '........#',
  '.......##',
  '##.....##',
  '##....##.',
  '###..##..',
  '.####....',
  '..###....',
  '...#.....',
]);

/// Draws a checkbox of [size] pixels at [at], sunk or [flat] with one line round
/// it.
void win95TickBox(
  Win95Canvas canvas,
  Win95Colors c, {
  (int, int) at = (0, 0),
  required int size,
  int times = 1,
  required bool checked,
  bool mixed = false,
  bool flat = false,
  Color? surface,
  Color? tick,
}) {
  final (x, y) = at;
  if (times > 1) {
    final wide = size * times;
    final isLeft = canvas.textDirection == TextDirection.ltr;
    return win95TickBox(
      Win95Canvas(
        canvas.canvas,
        canvas.origin +
            Offset(
              canvas.grid.size(isLeft ? x : canvas.width - x - wide),
              canvas.grid.size(y),
            ),
        canvas.grid.enlarged(times),
        width: size,
        height: size,
        textDirection: canvas.textDirection,
      ),
      c,
      size: size,
      checked: checked,
      mixed: mixed,
      flat: flat,
      surface: surface,
      tick: tick,
    );
  }
  canvas.rect(x, y, size, size, surface ?? c.field);
  if (mixed) {
    // Between on and off: every second pixel is white.
    for (var j = 2; j < size - 2; j++) {
      for (var i = 2; i < size - 2; i++) {
        canvas.rect(x + i, y + j, 1, 1, (i + j).isOdd ? c.light : c.face);
      }
    }
  }
  flat
      ? canvas.outline(x, y, size, size, c.boxFrame ?? c.shadow)
      : canvas.edge(Win95Edge.field, c, area: (x: x, y: y, w: size, h: size));
  final frame = flat ? null : c.boxFrame;
  if (frame != null) canvas.outline(x, y, size, size, frame);
  if (!checked) return;
  final (mark, inset) = size > 13 ? (_largeTick, 4) : (win95Tick, 3);
  canvas.bitmap(mark, x + inset, y + inset, tick ?? c.fieldText);
}

/// How wide [words] are in [style], in pixels.
int win95WidthOf(BuildContext context, String words, TextStyle style) {
  final grid = Win95Grid.of(context);
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: style.copyWith(
        fontSize: ((style.fontSize ?? 11) * grid.devicePixelRatio)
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

/// The letters of one width, for code, as large as text in [style] looks.
TextStyle win95Mono(BuildContext context, TextStyle style) {
  final unit = Win95Grid.of(context).unit;
  final drawn = win95LetterSizeOf(style.fontFamily) ?? win95FontSize;
  // The smallest letters of text are smaller for their height than these.
  final size = style.fontSize! / unit * (drawn == win95FontSize ? 13 / 11 : 1);
  var best = (win95MonoLetterSizes.keys.first, 1);
  for (final letters in win95MonoLetterSizes.keys) {
    final times = math.max(1, (size / letters).round());
    if ((letters * times - size).abs() < (best.$1 * best.$2 - size).abs()) {
      best = (letters, times);
    }
  }
  final (letters, times) = best;
  return style.copyWith(
    fontFamily: win95RegisteredFamily(win95MonoFamilyOf(letters)),
    fontSize: letters * times * unit,
    height: win95MonoLetterSizes[letters]! / letters,
  );
}

/// Draws a white field that lies in the surface round it, over the whole
/// [canvas], as round a list.
void win95ListFrame(Win95Canvas canvas, Win95Colors c, {Color? ground}) =>
    canvas
      ..rect(0, 0, canvas.width, canvas.height, ground ?? c.field)
      ..edge(Win95Edge.field, c);

/// How far the line that letters stand on is from the top of a line in [style],
/// in pixels.
int win95BaselineOf(BuildContext context, TextStyle style) {
  final grid = Win95Grid.of(context);
  final painter = TextPainter(
    text: TextSpan(
      text: 'x',
      style: style.copyWith(
        fontSize: ((style.fontSize ?? 11) * grid.devicePixelRatio)
            .roundToDouble(),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  painter.dispose();
  return (base / grid.devicePixels).round();
}

/// [style] in the largest letters, as many times as large as its own are.
TextStyle win95Largest(BuildContext context, TextStyle style) =>
    win95LettersOf(context, style, win95LetterSizes.keys.last);

/// [style] in the letters drawn for a size of [letters], one of
/// [win95LetterSizes], as many times as large as its own are.
TextStyle win95LettersOf(BuildContext context, TextStyle style, int letters) =>
    win95LetterSizeOf(style.fontFamily) == null
    ? style
    : style.copyWith(
        fontFamily: win95RegisteredFamily(win95FamilyOf(letters)),
        fontSize:
            letters * win95TimesOf(context, style) * Win95Grid.of(context).unit,
        height: win95LetterSizes[letters]! / letters,
      );

/// [style], or the largest letters below its own in which [words] are at most
/// [width] pixels wide.
TextStyle win95Fitting(
  BuildContext context,
  String words,
  TextStyle style,
  int width,
) {
  if (win95LetterSizeOf(style.fontFamily) == null) return style;
  final grid = Win95Grid.of(context), unit = grid.unit;
  final own = style.fontSize!;
  final others = [
    for (final MapEntry(key: letters, value: line) in win95LetterSizes.entries)
      for (var times = 1; letters * times * unit < own; times++)
        style.copyWith(
          fontFamily: win95RegisteredFamily(win95FamilyOf(letters)),
          fontSize: letters * times * unit,
          height: line / letters,
        ),
    // With large pixels, letters in smaller ones, before a word is cut.
    for (
      var pixel = grid.devicePixels - 1;
      pixel >= grid.devicePixelRatio;
      pixel--
    )
      style.copyWith(
        fontFamily: win95RegisteredFamily(win95FontFamily),
        fontSize: win95FontSize * pixel / grid.devicePixelRatio,
        height: win95Line / win95FontSize,
      ),
  ]..sort((a, b) => b.fontSize!.compareTo(a.fontSize!));
  return [style, ...others].firstWhere(
    (style) => win95WidthOf(context, words, style) <= width,
    orElse: () => others.lastOrNull ?? style,
  );
}

/// The height of a row that is [pixels] high, in pixels: with a finger high
/// enough to press.
int win95RowHeight(BuildContext context, int pixels) => math.max(
  pixels,
  Win95Grid.of(context).ceil(RawTapTargets.of(context).sizeOn().height),
);

/// The mouse cursor for something that can be pressed: an arrow, unless one of
/// [layers] sets another.
WidgetStateMouseCursor win95Cursor(List<Win95Style?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          Win95StyleOf(layers, states).mouseCursor ?? SystemMouseCursors.basic,
    );

/// The height of a line of text in [style], in pixels.
int win95LineOf(BuildContext context, TextStyle style) =>
    Win95Grid.of(context)
        .ceil((style.fontSize ?? 11) * (style.height ?? 13 / 11));

/// How many times as large as at first the text in [style] is, for the marks
/// that grow with it.
int win95TimesOf(BuildContext context, TextStyle style) => math.max(
  1,
  Win95Grid.of(
    context,
  ).round((style.fontSize ?? 11) / (win95LetterSizeOf(style.fontFamily) ?? 11)),
);

/// An icon of 16 pixels, [times] as large, and grey when it is [disabled]. One of
/// a single color is drawn in [color].
Widget win95Icon(
  BuildContext context,
  Widget icon, {
  int times = 1,
  bool disabled = false,
  Color? color,
}) {
  final c = Win95Theme.of(context).colors;
  final grid = Win95Grid.of(context);
  return SizedBox.square(
    dimension: grid.size(16 * times),
    child: Win95GridScope(
      grid: times == 1 ? grid : grid.enlarged(times),
      child: disabled
          ? ColorFiltered(
              colorFilter: c.isDark
                  ? _grey(c.face, c.disabledText)
                  : _grey(c.shadow, c.face),
              child: icon,
            )
          : Win95IconColor(color: color, child: icon),
    ),
  );
}

/// The color of the icons in [child] that have none of their own, such as that of
/// the text in a highlighted row.
class Win95IconColor extends InheritedWidget {
  /// Draws the icons in [child] in [color].
  const Win95IconColor({super.key, required this.color, required super.child});

  /// The color; null for that of text.
  final Color? color;

  /// The color for [context].
  static Color of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95IconColor>()?.color ??
      Win95Theme.of(context).colors.text;

  @override
  bool updateShouldNotify(Win95IconColor oldWidget) => color != oldWidget.color;
}

// From [dark] for black to [light] for white.
ColorFilter _grey(Color dark, Color light) {
  List<double> line(double from, double to) => [
    for (final part in const [0.3, 0.59, 0.11]) part * (to - from),
    0,
    from * 255,
  ];
  return ColorFilter.matrix([
    ...line(dark.r, light.r),
    ...line(dark.g, light.g),
    ...line(dark.b, light.b),
    0, 0, 0, 1, 0, //
  ]);
}

/// A label: [child] in [style] and [color].
///
/// A [Text], a [RichText] or a [Win95AccessText] is placed in a
/// [Win95DeviceBox]; any other widget only gets the style and the colour.
Widget win95Label(
  BuildContext context,
  Widget child, {
  required TextStyle style,
  required Color color,
  int? maxLines = 1,
  TextAlign? textAlign,
  AlignmentGeometry alignment = AlignmentDirectional.centerStart,
}) {
  final words = DefaultTextStyle.merge(
    style: style.copyWith(color: color),
    maxLines: maxLines,
    textAlign: textAlign,
    // Beside an icon, two lines are no wider than the longer one.
    textWidthBasis: textAlign == TextAlign.center
        ? TextWidthBasis.longestLine
        : null,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    child: child,
  );
  return child is Text ||
          child is RichText ||
          child is Win95AccessText ||
          child is Win95AccessWords
      ? Win95DeviceBox(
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

/// [icon] before [words] in [style], in the middle of their first line, which
/// stays as high as it is.
Widget win95Beside(
  BuildContext context,
  Widget icon,
  Widget words,
  TextStyle style, {
  int gap = 6,
}) => Row(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    win95Padding(
      context,
      Win95Align(height: win95LineOf(context, style), child: icon),
      end: gap * win95TimesOf(context, style),
    ),
    Flexible(child: words),
  ],
);

/// The room over and under a [line] of text in a control, [top] and [bottom]
/// pixels with a mouse. With a finger it is enough to press the control, with the
/// text in its middle.
(int, int) win95RoomAbout(BuildContext context, int line, int top, int bottom) {
  final touch = Win95Grid.of(context)
      .ceil(RawTapTargets.of(context).sizeOn().height);
  if (top + line + bottom >= touch) return (top, bottom);
  final above = (touch - line) ~/ 2;
  return (above, touch - line - above);
}

/// Moves [child] by [x] and [y] pixels without changing the layout.
Widget win95Shift(BuildContext context, int x, int y, Widget child) {
  final unit = Win95Grid.of(context).unit;
  return Transform.translate(offset: Offset(x * unit, y * unit), child: child);
}

/// What stands out on [color]: its red, green and blue the other way round.
Color win95Opposite(Color color) => Color.from(
  alpha: 1,
  red: 1 - color.r,
  green: 1 - color.g,
  blue: 1 - color.b,
);

/// A padding in whole pixels; [start] and [end] follow the text direction.
Widget win95Padding(
  BuildContext context,
  Widget child, {
  int start = 0,
  int top = 0,
  int end = 0,
  int bottom = 0,
}) {
  final unit = Win95Grid.of(context).unit;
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

/// How wide [row] of a disc of [size] pixels is.
int win95DiscWidth(int size, int row) {
  final up = (2 * row + 1 - size) / size;
  final wide = size * math.sqrt(1 - up * up);
  return size - 2 * ((size - wide) / 2).round();
}

/// Fills a circle of [size] pixels at [x], [y].
void win95Disc(Win95Canvas canvas, int x, int y, int size, Color color) {
  for (var row = 0; row < size; row++) {
    final wide = win95DiscWidth(size, row);
    canvas.rect(x + (size - wide) ~/ 2, y + row, wide, 1, color);
  }
}

/// Draws the edge of a disc of [size] pixels, one pixel wide and lit from the
/// corner at the top: [light] on that side and [dark] on the other.
void win95Ring(
  Win95Canvas canvas,
  int x,
  int y,
  int size,
  Color light,
  Color dark,
) {
  int inset(int row) => (size - win95DiscWidth(size, row)) ~/ 2;
  for (var row = 0; row < size; row++) {
    final beyond = 2 * row < size ? row - 1 : row + 1;
    final end = beyond < 0 || beyond >= size
        ? (size + 1) ~/ 2
        : math.max(inset(row) + 1, inset(beyond));
    for (var i = inset(row); i < end; i++) {
      for (final at in {i, size - 1 - i}) {
        canvas.rect(x + at, y + row, 1, 1, at + row < size - 1 ? light : dark);
      }
    }
  }
}

final Win95Bitmap _sortedUp = Win95Bitmap(const [
  '...#...',
  '..###..',
  '.#####.',
  '#######',
]);

/// The arrow after the name of the column that a table is sorted by.
Widget win95SortArrow(
  BuildContext context, {
  required bool ascending,
  required int times,
}) {
  final ink = Win95Theme.of(context).colors.text;
  return win95Padding(
    context,
    Win95Paint(
      size: (7 * times, 4 * times),
      painter: (canvas) => canvas.bitmap(
        ascending ? _sortedUp : win95ArrowDown,
        0,
        0,
        ink,
        times: times,
      ),
    ),
    start: 6,
  );
}

/// Draws the box before something that opens: a plus while it is closed, and a
/// minus while it [isOpen].
void win95PlusBox(
  Win95Canvas canvas,
  Win95Colors c, {
  required (int, int) at,
  required bool isOpen,
  int times = 1,
  Color? ink,
}) {
  void box(int left, int above, int w, int h, Color color) => canvas.rect(
    at.$1 + left * times,
    at.$2 + above * times,
    w * times,
    h * times,
    color,
  );
  box(0, 0, 9, 9, c.treeLine);
  box(1, 1, 7, 7, c.field);
  box(2, 4, 5, 1, ink ?? c.fieldText);
  if (!isOpen) box(4, 2, 1, 5, ink ?? c.fieldText);
}

/// Draws the dots of the focus round an area of a field, in two colors in turn,
/// so that they show on every other one.
void win95FocusDots(
  Win95Canvas canvas,
  Win95Colors c,
  int x,
  int y,
  int w,
  int h,
) => canvas.dots(x, y, w, h, c.fieldText, c.field);
