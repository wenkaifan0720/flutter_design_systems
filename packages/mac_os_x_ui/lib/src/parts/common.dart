import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// How much larger than with a mouse a control with text in [style] is drawn:
/// one and a half times with a finger, and with larger text as much as that is
/// larger.
double macOsXScaleOf(BuildContext context, TextStyle style) => math.max(
  MacOsXTheme.isTouched(context) ? 1.5 : 1,
  macOsXLineOf(context, style) / 16,
);

/// The height of a line of text in [style].
double macOsXLineOf(BuildContext context, TextStyle style) {
  final size = style.fontSize ?? 13;
  return MediaQuery.textScalerOf(context).scale(size) *
      (style.height ?? 16 / 13);
}

/// The mouse cursor for something that can be pressed: an arrow, unless one of
/// [layers] sets another.
WidgetStateMouseCursor macOsXCursor(List<MacOsXStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          RawStyleOf(layers, states).mouseCursor ?? SystemMouseCursors.basic,
    );

/// Centres [child] on whole logical pixels, so that a sign is as sharp at two
/// device pixels for each as at one.
class MacOsXMiddle extends Align {
  /// A box as large as [child], or larger if it has to be.
  const MacOsXMiddle({super.key, super.child})
    : super(widthFactor: 1, heightFactor: 1);

  @override
  RenderPositionedBox createRenderObject(BuildContext context) => _RenderMiddle(
    widthFactor: widthFactor,
    heightFactor: heightFactor,
    textDirection: Directionality.maybeOf(context),
  );
}

class _RenderMiddle extends RenderPositionedBox {
  _RenderMiddle({super.widthFactor, super.heightFactor, super.textDirection});

  @override
  void alignChild() {
    super.alignChild();
    final data = child!.parentData! as BoxParentData;
    final Offset(:dx, :dy) = data.offset;
    data.offset = Offset((dx + .5).floorToDouble(), (dy + .5).floorToDouble());
  }
}

/// A label: [child] in [style] and [color].
Widget macOsXLabel(
  Widget child, {
  required TextStyle style,
  required Color color,
  int? maxLines = 1,
  TextAlign? textAlign,
}) => DefaultTextStyle.merge(
  style: style.copyWith(color: color),
  maxLines: maxLines,
  textAlign: textAlign,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
  child: child,
);

/// [color], half see-through when [disabled].
Color macOsXInk(Color color, {required bool disabled}) =>
    disabled ? color.withValues(alpha: color.a / 2) : color;

/// Draws the light line round what floats over a dark page, where a shadow can't
/// be seen.
void macOsXEdge(MacOsXCanvas canvas) {
  const color = Color(0x29FFFFFF);
  final Size(:width, :height) = canvas.size;
  canvas
    ..rect(0, 0, width, 1, color)
    ..rect(0, height - 1, width, 1, color)
    ..rect(0, 1, 1, height - 2, color)
    ..rect(width - 1, 1, 1, height - 2, color);
}

/// The width of [words] in [style], in one line, rounded up.
double macOsXWidthOf(BuildContext context, String words, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width.ceilToDouble();
}

/// [style] with letters so small that [words] are no wider than [width], but not
/// much smaller than half.
TextStyle macOsXFitting(
  BuildContext context,
  String words,
  TextStyle style,
  double width,
) {
  final own = macOsXWidthOf(context, words, style);
  if (own <= width) return style;
  return style.copyWith(fontSize: style.fontSize! * math.max(.55, width / own));
}

/// The light at the edge of words that are cut into a bar: below them, and on a
/// dark page a shadow above them.
List<Shadow> macOsXCut(MacOsXColors c) => [
  c.isDark
      ? const Shadow(color: Color(0x99000000), offset: Offset(0, -1))
      : const Shadow(color: Color(0x99FFFFFF), offset: Offset(0, 1)),
];

/// A small triangle with its tip at [x], [y] and its [width] wide side [height]
/// below it; a negative height points down.
Path macOsXTriangle(double x, double y, double width, double height) => Path()
  ..moveTo(x, y)
  ..lineTo(x + width / 2, y + height)
  ..lineTo(x - width / 2, y + height)
  ..close();

/// A triangle with its tip at [x], [y] that points to the left, [length] long and
/// [width] wide.
Path macOsXTriangleSideways(double x, double y, double length, double width) =>
    Path()
      ..moveTo(x, y)
      ..lineTo(x + length, y - width / 2)
      ..lineTo(x + length, y + width / 2)
      ..close();

/// The outline of a line through [points], [width] wide, with straight ends.
Path macOsXStroke(List<Offset> points, double width) {
  Offset side(Offset from, Offset to) {
    final along = to - from;
    return Offset(-along.dy, along.dx) * (width / 2 / along.distance);
  }

  // Where two edges meet, at each side.
  Offset corner(int i) {
    if (i == 0) return side(points[0], points[1]);
    if (i == points.length - 1) return side(points[i - 1], points[i]);
    final a = side(points[i - 1], points[i]);
    final b = side(points[i], points[i + 1]);
    final sum = a + b;
    return sum * (width * width / 2 / sum.distanceSquared);
  }

  return Path()..addPolygon([
    for (var i = 0; i < points.length; i++) points[i] + corner(i),
    for (var i = points.length - 1; i >= 0; i--) points[i] - corner(i),
  ], true);
}
