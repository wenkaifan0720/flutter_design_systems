# Drawing your own in Liquid Glass

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of liquid_glass_design_ui.** These already show data: `GlassLineChart`, `GlassBarChart`, `GlassPieChart`, `GlassScatterChart`, `GlassHeatmap`, `GlassSparkline`, `GlassGauge`, `GlassMeter`, `GlassProgressBar`, `GlassSpinner`, `GlassStepProgress`, `GlassStat`, `GlassCounter`, `GlassSoundBars`, `GlassTimeline`, `GlassCalendar`, `GlassSlider`, `GlassRangeSlider`, `GlassRulerPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with liquid_glass_design_ui, and this page says how.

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

## In every drawing

- Every line, mark and fill stands for a figure of the app. What stands for nothing goes.
- One function turns a value into a place, and all that is painted uses it.
- Words are `Text` widgets above, below or beside the painting, or in the empty middle of a ring. None lies on a line or
  a fill, and no line runs through one. In a ring they stand in a `FittedBox` with `BoxFit.scaleDown`, .7 of the hole
  wide and high, and no hand goes out from the middle. Paint only a word that moves with its mark.
- Days, or whatever comes in a row, take equal steps over the whole width: a bar in the middle of its step, its word
  below it, all of these words on one line. Gaps in points are those between the bars of one group.
- A ring for a day or a timer is closed and starts at the top. All of it is drawn first, as the empty part, then what
  counts on it. Now, and other points, lie on the band. A full turn is `addOval`, for a band twice, with
  `PathFillType.evenOdd`: `arcTo` draws nothing then.
- A hole in any other shape is a second outline in its path, with `PathFillType.evenOdd` too, or a clip with
  `ClipOp.difference` from `dart:ui`. Cut out with `Path.combine`, it comes back filled in a browser.
- The words of a scale are `ScaleWords`, here below. Those down the side of a drawing come first, unless this page says
  that they stand at its end.
- From right to left the drawing is mirrored, and its words are not.
- A screen reader gets one sentence for the whole: `Semantics(label: …, excludeSemantics: true, child: …)`.
- The width comes from the parent, all of it with `size: const Size.fromHeight(…)`: a `CustomPaint` without a size is 0
  wide in a column. The figures come from the constructor, the colours from the theme, and `shouldRepaint` compares
  them all.

```dart
import 'dart:math' as math;

/// The words of a scale, each centred on its place: 0 at the start of the
/// drawing, 1 at its end. Where two would come closer than 8, every second one
/// stands, or every third. [down] the side of a drawing, 0 is at the top, and
/// the words at both ends stand half out of it, so leave them room:
///
///     SizedBox(
///       height: 160,
///       child: Row(
///         spacing: 8,
///         children: [
///           ScaleWords({0: '21', 1: '9'}, style: style, down: true),
///           Expanded(child: drawing),
///         ],
///       ),
///     )
class ScaleWords extends StatelessWidget {
  const ScaleWords(
    this.words, {
    super.key,
    required this.style,
    this.down = false,
  });

  final Map<double, String> words;
  final TextStyle style;
  final bool down;

  @override
  Widget build(BuildContext context) {
    final places = words.keys.toList()..sort();
    final set = DefaultTextStyle.of(context).style.merge(style);
    Size sizeOf(double place) {
      final painter = TextPainter(
        text: TextSpan(text: words[place], style: set),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final sizes = {for (final place in places) place: sizeOf(place)};
    double along(double place) =>
        down ? sizes[place]!.height : sizes[place]!.width;
    final across = [
      for (final size in sizes.values) down ? size.width : size.height,
    ].fold(0.0, math.max);
    return SizedBox(
      width: down ? across : null,
      height: down ? null : across,
      child: LayoutBuilder(
        builder: (context, box) {
          final length = down ? box.maxHeight : box.maxWidth;
          double from(double place) {
            final start = place * length - along(place) / 2;
            return down
                ? start
                : math.max(0, math.min(start, length - along(place)));
          }

          var step = 1;
          bool touches(int i) =>
              from(places[i - step]) + along(places[i - step]) + 8 >
              from(places[i]);
          while ([
            for (var i = step; i < places.length; i += step) i,
          ].any(touches)) {
            step++;
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < places.length; i += step)
                PositionedDirectional(
                  start: down ? null : from(places[i]),
                  end: down ? 0 : null,
                  top: down ? from(places[i]) : 0,
                  child: Text(words[places[i]]!, style: style, maxLines: 1),
                ),
            ],
          );
        },
      ),
    );
  }
}
```

## One, whole

A day from 6 to 22: the hours taken, the ones chosen, and now. All the code on this page is one file, its imports first.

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
