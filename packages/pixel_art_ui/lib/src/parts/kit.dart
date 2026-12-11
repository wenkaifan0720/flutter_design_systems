import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The pointer over a part that presses: a hand, an arrow when it is off.
MouseCursor pixelClickCursor(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? SystemMouseCursors.basic
    : SystemMouseCursors.click;

/// A box whose corners step in by [corner] on the sides that are [left] and
/// [right] ends: a key that is one of a row joined edge to edge keeps its
/// stepped corners only where the row ends, so the row is one symmetric
/// shape.
PixelShape pixelSegmentShape(
  int width,
  int height,
  List<int> corner, {
  bool left = true,
  bool right = true,
}) {
  final h = height < 0 ? 0 : height, w = width < 0 ? 0 : width;
  final a = List<int>.filled(h, 0), b = List<int>.filled(h, w);
  final half = (h + 1) ~/ 2;
  for (var i = 0; i < corner.length && i < half; i++) {
    final c = corner[i];
    if (left) a[i] = a[h - 1 - i] = c;
    if (right) b[i] = b[h - 1 - i] = w - c;
  }
  return PixelShape(w, h, a, b);
}

/// Pixel's materials on shapes of a part's own.
extension PixelKit on PixelCanvas {
  /// A raised key whose face is [face] (the canvas's height less the band),
  /// as [PixelMaterials.key] draws a box: on its band, lit from the top
  /// start, sunk when pressed, half sunk when latched.
  void keyShape(
    PixelShape face,
    PixelRamp ramp, {
    required PixelColors colors,
    required PixelEffects effects,
    PixelKeyState state = PixelKeyState.rest,
    Color? edge,
    int? front,
    int x = 0,
    int y = 0,
  }) {
    final band = front ?? effects.band;
    if (state == PixelKeyState.disabled) {
      shape(face, colors.well.face, dx: x, dy: y + band);
      ditherShape(face, colors.background, 6, dx: x, dy: y + band);
      runs(face.outline(), colors.textFaint, dx: x, dy: y + band);
      return;
    }
    final line = edge ?? ramp.edge;
    final sink = switch (state) {
      PixelKeyState.pressed => band,
      PixelKeyState.latched => band ~/ 2,
      _ => 0,
    };
    if (band > 0 && sink < band) {
      shape(face, ramp.band, dx: x, dy: y + band);
      runs(face.outline(), line, dx: x, dy: y + band);
    }
    final fill = switch (state) {
      PixelKeyState.hover => Color.lerp(ramp.face, ramp.light, 0.5)!,
      PixelKeyState.pressed || PixelKeyState.latched => ramp.shade,
      _ => ramp.face,
    };
    shape(face, fill, dx: x, dy: y + sink);
    if (effects.bevels) {
      final (light, shade) = face.erode().bevel(rtl: rtl);
      if (state == PixelKeyState.pressed || state == PixelKeyState.latched) {
        runs(light, ramp.band, dx: x, dy: y + sink);
      } else {
        runs(light, ramp.light, dx: x, dy: y + sink);
        runs(shade, ramp.shade, dx: x, dy: y + sink);
      }
    }
    runs(face.outline(), line, dx: x, dy: y + sink);
  }

  /// A rule down the box: every [step]th art pixel of [h] from [y] at [x].
  void dotsDown(int x, int y, int h, Color color, {int step = 2}) {
    for (var i = 0; i < h; i += step) {
      rect(x, y + i, 1, 1, color);
    }
  }
}

/// How far a key's face has sunk in [state], in art pixels.
int pixelSink(PixelKeyState state, int band) => switch (state) {
  PixelKeyState.pressed => band,
  PixelKeyState.latched => band ~/ 2,
  _ => 0,
};

/// The glyph [icon] in [color].
Widget pixelTinted(Widget icon, Color color) => IconTheme.merge(
  data: IconThemeData(color: color),
  child: icon,
);

/// What is wrong, under a part: the error glyph and [message] in the danger
/// colour.
Widget pixelErrorLine(BuildContext context, String message) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PixelIcon(PixelIcons.error, color: c.danger.face),
      const PixelGapX(2),
      Expanded(
        child: pixelLabel(
          Text(message),
          style: theme.textTheme.caption,
          color: c.dangerText,
          maxLines: null,
        ),
      ),
    ],
  );
}

/// [children] side by side, each [flexes]' share of the width in whole
/// art pixels; what is left over goes to the last.
class PixelFlexRow extends StatelessWidget {
  /// A row of [children] sharing the width by [flexes].
  const PixelFlexRow({
    super.key,
    required this.flexes,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  }) : assert(flexes.length == children.length);

  /// Each child's share.
  final List<int> flexes;

  /// The cells.
  final List<Widget> children;

  /// How the cells sit across the row.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = grid.floor(constraints.maxWidth);
        final shares = flexes.fold<int>(0, (sum, flex) => sum + flex);
        var left = room;
        return Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            for (final (i, child) in children.indexed)
              SizedBox(
                width: grid.art(() {
                  final cells = i == children.length - 1
                      ? left
                      : room * flexes[i] ~/ shares;
                  left -= cells;
                  return cells;
                }()),
                child: child,
              ),
          ],
        );
      },
    );
  }
}
