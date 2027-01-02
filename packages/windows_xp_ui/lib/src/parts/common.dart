import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';

/// The dots round what has the focus, on [ground]: what the system drew there
/// for the eye to find, each channel turned over against the windows' face.
Color winXpDotOn(Color ground) {
  int turned(double channel, int by) => (channel * 255).round() ^ by;
  return Color.fromARGB(
    255,
    turned(ground.r, 0xEC),
    turned(ground.g, 0xE9),
    turned(ground.b, 0xD8),
  );
}

/// Builds a control with whether it shows the dots of the focus: it has the
/// focus, and the keyboard has been used. A click gives the focus without them.
class WinXpFocusDots extends StatefulWidget {
  /// Builds a control that is [focused], or isn't.
  const WinXpFocusDots({
    super.key,
    required this.focused,
    required this.builder,
  });

  /// Whether the control has the focus.
  final bool focused;

  /// Builds the control.
  final Widget Function(BuildContext context, bool dots) builder;

  @override
  State<WinXpFocusDots> createState() => _WinXpFocusDotsState();
}

class _WinXpFocusDotsState extends State<WinXpFocusDots> {
  late final RawFocusShown _shown = RawFocusShown(_changed);
  bool _building = false;

  @override
  void initState() {
    super.initState();
    _tell();
  }

  @override
  void didUpdateWidget(WinXpFocusDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focused != widget.focused) _tell();
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  void _tell() {
    _building = true;
    _shown.onFocusChange(widget.focused);
    _building = false;
  }

  void _changed(bool _) {
    if (!_building && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _shown.value);
}

/// Marks a menu bar, or a menu with what it belongs to. While the focus is in the
/// menu, the list or the tree that had it before still looks as if it had it.
class WinXpMenuFocus extends StatelessWidget {
  /// Marks [child], which is a menu or a menu bar.
  const WinXpMenuFocus({super.key, required this.child}) : _isMenu = true;

  /// Marks [child], which a menu belongs to and which isn't one.
  const WinXpMenuFocus.page({super.key, required this.child}) : _isMenu = false;

  /// The menu, or the page below it.
  final Widget child;

  final bool _isMenu;

  /// Whether the focus is in a menu or a menu bar.
  static bool get isInMenu =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<WinXpMenuFocus>()
          ?._isMenu ??
      false;

  @override
  Widget build(BuildContext context) => child;
}

/// Tells a button whether the menu that it opens is open.
class WinXpOpened extends InheritedWidget {
  /// The buttons in [child] belong to a menu that [isOpen], or isn't.
  const WinXpOpened({super.key, required this.isOpen, required super.child});

  /// Whether the menu is open.
  final bool isOpen;

  /// Whether the menu of the button at [context] is open; false without one.
  static bool of(BuildContext context) => maybeOf(context) ?? false;

  /// As [of], but null without a menu.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WinXpOpened>()?.isOpen;

  @override
  bool updateShouldNotify(WinXpOpened oldWidget) => isOpen != oldWidget.isOpen;
}

/// How wide the button that opens a list is, beside text in [style].
int winXpArrowWidth(BuildContext context, TextStyle style) =>
    (WinXpTheme.isTouched(context) ? 28 : 15) * winXpTimesOf(context, style);

/// How wide [words] are in [style], in pixels.
int winXpWidthOf(BuildContext context, String words, TextStyle style) {
  final grid = WinXpGrid.of(context);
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

/// How far the line that letters stand on is from the top of a line in [style],
/// in pixels.
int winXpBaselineOf(BuildContext context, TextStyle style) {
  final grid = WinXpGrid.of(context);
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

/// The height of a row that is [pixels] high, in pixels: with a finger high
/// enough to press.
int winXpRowHeight(BuildContext context, int pixels) => math.max(
  pixels,
  WinXpGrid.of(context).ceil(RawTapTargets.of(context).sizeOn().height),
);

/// The mouse cursor for something that can be pressed: an arrow, unless one of
/// [layers] sets another.
WidgetStateMouseCursor winXpCursor(List<WinXpStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          WinXpStyleOf(layers, states).mouseCursor ?? SystemMouseCursors.basic,
    );

/// The height of a line of text in [style], in pixels.
int winXpLineOf(BuildContext context, TextStyle style) =>
    WinXpGrid.of(context)
        .ceil((style.fontSize ?? 11) * (style.height ?? 13 / 11));

/// How many times as large as at first the text in [style] is, for the marks
/// that grow with it.
int winXpTimesOf(BuildContext context, TextStyle style) => math.max(
  1,
  WinXpGrid.of(
    context,
  ).round((style.fontSize ?? 11) / (winXpLetterSizeOf(style.fontFamily) ?? 11)),
);

/// An icon of [size] pixels, [times] as large, and grey when it is [disabled].
/// Without a [size] it has its own, at most 24. An icon of one colour is drawn in
/// [color], a picture keeps its own.
Widget winXpIcon(
  BuildContext context,
  Widget icon, {
  int times = 1,
  int? size = 16,
  bool disabled = false,
  Color? color,
}) {
  final c = WinXpTheme.of(context).colors;
  final grid = WinXpGrid.of(context);
  if (color != null && !disabled) {
    icon = IconTheme.merge(
      data: IconThemeData(color: color),
      child: icon,
    );
  }
  final most = grid.size((size ?? 24) * times);
  return ConstrainedBox(
    constraints: size == null
        ? BoxConstraints(maxWidth: most, maxHeight: most)
        : BoxConstraints.tightFor(width: most, height: most),
    child: WinXpGridScope(
      grid: times == 1 ? grid : grid.enlarged(times),
      child: disabled
          ? ColorFiltered(
              colorFilter: c.isDark
                  ? _grey(c.face, c.disabledText)
                  : _grey(c.disabledText, c.face),
              child: icon,
            )
          : icon,
    ),
  );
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
/// A [Text], a [RichText] or a [WinXpAccessText] is placed in a
/// [WinXpDeviceBox]; any other widget only gets the style and the colour.
Widget winXpLabel(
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
          child is WinXpAccessText ||
          child is WinXpAccessWords
      ? WinXpDeviceBox(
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
Widget winXpBeside(
  BuildContext context,
  Widget icon,
  Widget words,
  TextStyle style, {
  int gap = 6,
}) => Row(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    winXpPadding(
      context,
      WinXpAlign(height: winXpLineOf(context, style), child: icon),
      end: gap * winXpTimesOf(context, style),
    ),
    Flexible(child: words),
  ],
);

/// The room over and under a [line] of text in a control, [top] and [bottom]
/// pixels with a mouse. With a finger it is enough to press the control, with the
/// text in its middle.
(int, int) winXpRoomAbout(BuildContext context, int line, int top, int bottom) {
  final touch = WinXpGrid.of(context)
      .ceil(RawTapTargets.of(context).sizeOn().height);
  if (top + line + bottom >= touch) return (top, bottom);
  final above = (touch - line) ~/ 2;
  return (above, touch - line - above);
}

/// Moves [child] by [x] and [y] pixels without changing the layout.
Widget winXpShift(BuildContext context, int x, int y, Widget child) {
  final unit = WinXpGrid.of(context).unit;
  return Transform.translate(offset: Offset(x * unit, y * unit), child: child);
}

/// What stands out on [color]: each of its parts the other way round.
Color winXpOpposite(Color color) => Color.from(
  alpha: 1,
  red: 1 - color.r,
  green: 1 - color.g,
  blue: 1 - color.b,
);

/// A padding in whole pixels; [start] and [end] follow the text direction.
Widget winXpPadding(
  BuildContext context,
  Widget child, {
  int start = 0,
  int top = 0,
  int end = 0,
  int bottom = 0,
}) {
  final unit = WinXpGrid.of(context).unit;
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
