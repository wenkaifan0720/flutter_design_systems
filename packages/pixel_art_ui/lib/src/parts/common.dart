import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// How a button is drawn in [states]. [latched] is for a toggle that is on.
PixelKeyState pixelKeyState(Set<WidgetState> states, {bool latched = false}) {
  if (states.contains(WidgetState.disabled)) return PixelKeyState.disabled;
  if (states.contains(WidgetState.pressed)) return PixelKeyState.pressed;
  if (latched || states.contains(WidgetState.selected)) {
    return PixelKeyState.latched;
  }
  if (states.contains(WidgetState.hovered)) return PixelKeyState.hover;
  return PixelKeyState.rest;
}

/// How much of a menu or a window shows while [travel] opens it from 0 to 1, in
/// [count] steps.
///
/// The travel slows down toward its end. The last step doesn't wait for that: it
/// comes as soon after the one before it as that one did.
double pixelOpening(int count, double travel) =>
    travel >= .9 ? 1 : PixelSteps(count).transform(travel.clamp(0.0, 1.0));

/// The mouse cursor for something that can be pressed: a hand, or an arrow when
/// it is disabled, unless one of [layers] sets another.
WidgetStateMouseCursor pixelPressCursor(List<PixelStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) => PixelStyleOf(layers, states).cursor(
        states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
    );

/// A padding of [start], [top], [end] and [bottom] art pixels, as left, top,
/// right and bottom for [direction].
PixelInsets pixelInsetsFor(
  TextDirection direction,
  int start,
  int top,
  int end,
  int bottom,
) => direction == TextDirection.rtl
    ? (left: end, top: top, right: start, bottom: bottom)
    : (left: start, top: top, right: end, bottom: bottom);

/// The padding [room], changed by the theme's [PixelThemeData.density].
PixelInsets pixelRoom(PixelThemeData theme, PixelInsets room) {
  final x = theme.density.horizontal.round();
  final y = theme.density.vertical.round();
  if (x == 0 && y == 0) return room;
  return (
    left: math.max(0, room.left + x),
    top: math.max(0, room.top + y),
    right: math.max(0, room.right + x),
    bottom: math.max(0, room.bottom + y),
  );
}

/// The smallest height of a control, [art] art pixels, changed by the theme's
/// [PixelThemeData.density].
int pixelLeast(PixelThemeData theme, int art) =>
    math.max(0, art + 2 * theme.density.vertical.round());

/// The height of a button's surface in art pixels, with a label in [style], or
/// in the theme's label style when null.
int pixelKeyFace(
  BuildContext context,
  PixelThemeData theme, [
  TextStyle? style,
]) => pixelLeast(
  theme,
  math.max(18, pixelLineArt(context, style ?? theme.textTheme.label) + 6),
);

/// A label: [child] in [style] and [color], on one line unless [maxLines] says
/// otherwise.
///
/// A [Text] or a [RichText] is placed in a [PixelDeviceBox]; any other widget
/// only gets the style and the colour.
Widget pixelLabel(
  Widget child, {
  required TextStyle style,
  required Color color,
  int? maxLines = 1,
  AlignmentGeometry alignment = AlignmentDirectional.centerStart,
}) {
  final words = DefaultTextStyle.merge(
    style: style.copyWith(color: color),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    child: child,
  );
  return child is Text || child is RichText
      ? PixelDeviceBox(alignment: alignment, style: style, child: words)
      : Align(
          alignment: alignment,
          widthFactor: 1,
          heightFactor: 1,
          child: words,
        );
}

/// Places [child] in the middle of the first line of a text in [style] beside
/// it, such as an icon beside a label that wraps.
Widget pixelFirstLine(BuildContext context, TextStyle style, Widget child) {
  final height = PixelGrid.of(context).art(pixelLineArt(context, style));
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: Align(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// A space of [n] art pixels between things in a row.
class PixelGapX extends StatelessWidget {
  /// A space of [n] art pixels.
  const PixelGapX(this.n, {super.key});

  /// The width in art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: PixelGrid.of(context).art(n));
}

/// A space of [n] art pixels between things in a column.
class PixelGapY extends StatelessWidget {
  /// A space of [n] art pixels.
  const PixelGapY(this.n, {super.key});

  /// The height in art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: PixelGrid.of(context).art(n));
}

/// The letters of [initials] that an avatar [disc] art pixels wide shows, and
/// their width.
///
/// Avatars of the same size all show two letters or all show one. [count] is
/// for the number after a group of avatars.
(String, double) pixelAvatarLetters(
  PixelGrid grid,
  int disc,
  String initials,
  TextStyle style, {
  bool count = false,
}) {
  double widthOf(String s) {
    final painter = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  if (initials.isEmpty) return ('', 0);
  final width = widthOf(initials);
  final widest = count || initials.characters.length < 2
      ? width
      : math.max(width, widthOf('MM'));
  // At the letters' height the disc's stepped edge stands 2 pixels in.
  if (grid.ceil(widest) + 4 <= disc) return (initials, width);
  final first = initials.characters.first;
  return (first, widthOf(first));
}

/// The width in art pixels of an avatar of [size], and of the number after a
/// group of them.
///
/// Up to 20 it grows with the text in [style].
int pixelAvatarDisc(PixelGrid grid, int size, TextStyle style) {
  final type = grid.ceil(style.fontSize ?? 20);
  final disc = math.max(size, (math.min(size, 20) * type / 10).round());
  return disc.isOdd == size.isOdd ? disc : disc + 1;
}

/// The height of a line in [style], in whole art pixels.
int pixelLineArt(BuildContext context, TextStyle style) {
  final line = TextPainter(
    text: TextSpan(text: 'X', style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final height = PixelGrid.of(context).ceilExtent(line.height);
  line.dispose();
  return PixelGrid.of(context).floor(height);
}

/// Gives the components in [child] a colour that fits the coloured background
/// behind them, such as that of a selected row. Not exported.
class PixelOnFill extends InheritedWidget {
  /// Gives [ink] to the components in [child].
  const PixelOnFill({super.key, required this.ink, required super.child});

  /// The colour of the text on that background.
  final Color ink;

  /// The colour for the background behind [context]; null when there is none.
  static Color? inkOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PixelOnFill>()?.ink;

  @override
  bool updateShouldNotify(PixelOnFill old) => ink != old.ink;
}
