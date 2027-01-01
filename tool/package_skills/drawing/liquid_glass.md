## What it stands on

The bare page, white or black: a chart here paints no ground, no frame, no shadow. Below a large figure it stands on
that figure's card, `GlassStat`, whose `padding:` leaves it room at the foot. Nothing is painted on `Glass`.

## Colours

No theme holds them. The page hands out its accent, its ink and, through `toned` below, two greys.

- Main shape: `GlassScope.accentOf(context)`, opaque. How much: from a fifth of its strength to all of it.
- A second kind, and what is taken or still to come: the third grey, `GlassTextTone.tertiary`.
- Empty part: `ink.withValues(alpha: .095)`.
- Chosen: the accent, while the others stand back to .35 of their strength; a cell has a line of 2 in the ink round it.
- Now: a rule in the ink, `DefaultTextStyle.of(context).style.color!`.
- Good, late or low, bad: green, yellow, red, each with a word. The package hands none out: `0xFF34C759`, `0xFFFFCC00`,
  `0xFFFF383C`, in the dark `0xFF30D158`, `0xFFFFD600`, `0xFFFF4245`.
- Grid and axis: the third grey.
- Words: the ink for a name, the second grey, `GlassTextTone.secondary`, for its value and a scale.

## Line, ends, corners, fill

All is flat: one colour, no edge, no shade. What lies on something is cut free of it, and the page shows between.

```dart
/// What [build] makes in the page's type and in the grey of [tone].
Widget toned(
  GlassTextTone tone,
  Widget Function(TextStyle type, Color grey) build,
) => DefaultGlassTextTone(
  tone: tone,
  child: Builder(
    builder: (context) {
      final type = DefaultTextStyle.of(context).style;
      return build(type, type.color ?? type.foreground!.color); // on a sheet
    },
  ),
);

/// Flat shapes, one on the other, each cut free of those under it by [gap]. A
/// width of 0 is the area inside a path, any other a line along it with round
/// ends.
void flat(
  Canvas canvas,
  List<(Path, Color, double)> shapes, {
  double gap = 1.5,
}) {
  canvas.saveLayer(null, Paint());
  for (final (path, color, width) in shapes) {
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        path,
        pen
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = width + 2 * gap,
      )
      ..drawPath(
        path,
        pen
          ..blendMode = BlendMode.src
          ..style = width == 0 ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color,
      );
  }
  canvas.restore();
}
```

- A curve is 2 wide, straight from point to point. An area is opaque and has no line along it. Only a small line without
  axes has both: below it its colour fades from .3 to nothing.
- Grid: .5 wide, a `flat` of its own, painted first. Lines across are whole; upright ones are dashed, 2 on and 2 off, and
  run down past the words.
- Bars take .7 of their step, with corners of 1.67 at the far end alone. A bar cut into parts is 21 high with corners of 3.
  A track is a capsule, 4, 8 or 16 high.
- Now: 2 wide, from 9 above the drawing to its foot. A point is a disc of radius 4.
- A ring is a line of 5.5 on a width of 58, in the ink, with round ends. Open, it goes 270° round from the lower left, and
  a dot of its own width, 2 clear, marks now. Closed, it fills from the top on the ink at .35, with no gap.

## Words

Every word is the page's own type, larger or smaller by a factor.

- Large figure: `GlassStat`, its label above it.
- Name and value on one line above the drawing: the type as it is, the value at the end in the second grey.
- A scale: 11, in the second grey, 6 below the drawing. Values stand at its end.
- In a ring the value stands in the middle, 25 on a width of 58.

## Foreign here

- Glass, blur or a shine on what is read.
- A line round a fill or along an area, a gradient in a bar.
- An axis stronger than the grid.
- A value on a bar or above it.
- Round ends on a chart's bars.

## One, whole

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.label,
    required this.figure,
    required this.semanticLabel,
    required this.taken,
    required this.chosen,
    required this.now,
  });

  final String label, figure, semanticLabel;
  final List<(double, double)> taken; // (8, 10.5) is 8:00 to 10:30
  final (double, double) chosen;
  final double now;

  @override
  Widget build(BuildContext context) {
    final edge = GlassDevice.of(context) == GlassDevice.desktop ? 12.0 : 18.0;
    const high = 30.0;
    // Under the figure: drawing, gaps, scale.
    final room = high + 12 + MediaQuery.textScalerOf(context).scale(15);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          GlassStat(
            label: label,
            value: figure,
            padding: EdgeInsets.all(edge).copyWith(bottom: edge + room),
          ),
          PositionedDirectional(
            start: edge,
            end: edge,
            bottom: edge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                toned(
                  GlassTextTone.tertiary,
                  (_, grey) => Transform.flip(
                    flipX: Directionality.of(context) == TextDirection.rtl,
                    child: CustomPaint(
                      size: const Size.fromHeight(high),
                      painter: _DayPainter(
                        this,
                        GlassScope.accentOf(context),
                        DefaultTextStyle.of(context).style.color!,
                        grey,
                      ),
                    ),
                  ),
                ),
                toned(
                  GlassTextTone.secondary,
                  (type, _) => ScaleWords({
                    for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
                  }, style: type.apply(fontSizeFactor: 11 / type.fontSize!)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.accent, this.ink, this.grey);

  final DayStrip day;
  final Color accent, ink, grey;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    final foot = size.height, round = const Radius.circular(3);
    final track = Path()
      ..addRRect(RRect.fromLTRBR(0, foot - 21, size.width, foot, round));
    Path span((double, double) s) => Path.combine(
      PathOperation.intersect,
      track,
      Path()..addRect(Rect.fromLTRB(x(s.$1), 0, x(s.$2), foot)),
    );
    final now = Path()
      ..moveTo(x(day.now), 1)
      ..lineTo(x(day.now), foot - 1);
    flat(canvas, [
      (track, ink.withValues(alpha: .095), 0),
      for (final hours in day.taken) (span(hours), grey, 0),
      (span(day.chosen), accent, 0),
      (now, ink, 2),
    ]);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day ||
      old.accent != accent ||
      old.ink != ink ||
      old.grey != grey;
}
```
