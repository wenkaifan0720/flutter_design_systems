import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';

/// A key's state from a part's widget states.
PixelKeyState pixelKeyState(Set<WidgetState> states, {bool latched = false}) {
  if (states.contains(WidgetState.disabled)) return PixelKeyState.disabled;
  if (states.contains(WidgetState.pressed)) return PixelKeyState.pressed;
  if (latched || states.contains(WidgetState.selected)) {
    return PixelKeyState.latched;
  }
  if (states.contains(WidgetState.hovered)) return PixelKeyState.hover;
  return PixelKeyState.rest;
}

/// A pressable part's cursor: the click hand, the arrow when off, unless a
/// layer of [layers] gives its own for the states.
WidgetStateMouseCursor pixelPressCursor(List<PixelStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) => PixelStyleOf(layers, states).cursor(
        states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
    );

/// [steps] (start, top, end, bottom, in art pixels) as left, top, right and
/// bottom for [direction].
PixelInsets pixelInsetsFor(
  TextDirection direction,
  int start,
  int top,
  int end,
  int bottom,
) => direction == TextDirection.rtl
    ? (left: end, top: top, right: start, bottom: bottom)
    : (left: start, top: top, right: end, bottom: bottom);

/// A part's words: [child] set in [style] and [color] in device pixels, on
/// one line unless [maxLines] says otherwise.
///
/// Only words (a [Text] or a [RichText]) go in a [PixelDeviceBox]. Any other
/// child (a dialog's form: radios, a button) is laid out as it is, with
/// [style] and [color] for the words it has: measured in device pixels, its
/// gaps would shrink and its parts' own labels would show at a fraction of
/// their size.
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

/// [child] level with the first line of words in [style] beside it: at
/// least one line tall, [child] centred in it, so a glyph or a box next to
/// words that wrap stays with their first line.
Widget pixelFirstLine(BuildContext context, TextStyle style, Widget child) {
  final height = PixelGrid.of(context).art(pixelLineArt(context, style));
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: Align(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// A gap of [n] art pixels across.
class PixelGapX extends StatelessWidget {
  /// [n] art pixels.
  const PixelGapX(this.n, {super.key});

  /// The art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: PixelGrid.of(context).art(n));
}

/// A gap of [n] art pixels down.
class PixelGapY extends StatelessWidget {
  /// [n] art pixels.
  const PixelGapY(this.n, {super.key});

  /// The art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: PixelGrid.of(context).art(n));
}

/// The wash under chosen things that are not keys (a calendar's span, a
/// wheel's band): the theme's selection colour, taken toward the background
/// until the text on it reads at 4.5:1 at least.
Color pixelSelectionWash(PixelColors colors) {
  double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  for (var t = 0.0; t < 1; t += 0.1) {
    final wash = Color.lerp(colors.selection, colors.background, t)!;
    if (contrast(colors.text, wash) >= 4.5) return wash;
  }
  return colors.background;
}

/// The height of one line of [style], in whole art pixels.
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

/// The ink a part's fill sets for what stands on it: a chosen row's fill
/// gives its own words' colour, so a flat key at rest on it (a glyph alone,
/// no plate) reads on the fill as the words do. Not exported.
class PixelOnFill extends InheritedWidget {
  /// Gives [ink] to the flat keys in [child].
  const PixelOnFill({super.key, required this.ink, required super.child});

  /// The words' colour on the fill.
  final Color ink;

  /// The ink of the fill [context] stands on, or null on none.
  static Color? inkOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PixelOnFill>()?.ink;

  @override
  bool updateShouldNotify(PixelOnFill old) => ink != old.ink;
}
