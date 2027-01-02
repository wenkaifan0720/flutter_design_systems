# Drawing your own in Mac OS 9

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of mac_os_9_ui.** These already show data: `MacOs9LineChart`, `MacOs9AreaChart`, `MacOs9BarChart`, `MacOs9PieChart`, `MacOs9ScatterChart`, `MacOs9Heatmap`, `MacOs9Sparkline`, `MacOs9Gauge`, `MacOs9Meter`, `MacOs9ProgressBar`, `MacOs9CircularProgressIndicator`, `MacOs9StepProgress`, `MacOs9Stat`, `MacOs9Counter`, `MacOs9SoundBars`, `MacOs9Timeline`, `MacOs9Calendar`, `MacOs9Slider`, `MacOs9RangeSlider`, `MacOs9RulerPicker`, `MacOs9DialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with mac_os_9_ui, and this page says how.

## What it stands on

A `MacOs9List`'s light panel is for rows. A drawing stands on the grey of the page, or in a `MacOs9GroupBox`, which gives it a
name and a line around it.

## Colours

- Main shape: `macOs9SeriesColor(theme.colors, 0)`, which is the accent. Further kinds: `macOs9SeriesColor(theme.colors, 1)` to 5.
- Every shape has a line of one pixel around it in `theme.colors.shades[0]`, black.
- One of many of a kind: `theme.colors.shades[9]`. The chosen one, or today, is `theme.colors.accent.dark`.
- What is empty: `theme.colors.list`.
- More or less of one thing: `theme.colors.accent.light`, `theme.colors.accent.base`, `theme.colors.accent.dark`, `theme.colors.accent.deep`.
- Now: `theme.colors.accent.light` in a black line.
- Good, late, low: no colour, a word in a `MacOs9Tag` says it. Bad, or below zero: `theme.colors.error`.
- Grid: `theme.colors.shades[11]`. Axis: `theme.colors.shades[0]`.
- Text: `theme.colors.text` for numbers, `theme.colors.secondaryText` for a scale.

## Line, ends, corners, fill

A painting is a `MacOs9Paint`. Its `painter:` gets a `MacOs9Canvas`, which counts in Mac OS 9's pixels from the start side: whole
numbers only, and right to left is mirrored by itself. Draw with its `rect`, `outline` and `picture` alone.

```dart
/// A box in [color] with its line around it, which stands on the foot of the
/// painting.
void filled(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int x,
  int width,
  int height,
  Color color,
) {
  final top = canvas.height - height;
  canvas
    ..rect(x, top, width, height, c.shades[0])
    ..rect(x + 1, top + 1, width - 2, height - 1, color);
}

/// A line of steps through [points], two pixels thick.
void traced(MacOs9Canvas canvas, List<(int, int)> points, Color color) {
  for (var i = 1; i < points.length; i++) {
    final (x0, y0) = points[i - 1];
    final (x1, y1) = points[i];
    final steps = math.max(1, math.max((x1 - x0).abs(), (y1 - y0).abs()));
    for (var s = 0; s <= steps; s++) {
      final x = x0 + ((x1 - x0) * s / steps).round();
      canvas.rect(x, y0 + ((y1 - y0) * s / steps).round(), 2, 2, color);
    }
  }
}

/// Now: a line three wide, black outside, from top to foot.
void lit(MacOs9Canvas canvas, MacOs9Colors c, int x) {
  canvas
    ..rect(x - 1, 0, 3, canvas.height, c.shades[0])
    ..rect(x, 1, 1, canvas.height - 2, c.accent.light);
}
```

- Corners are square, ends are cut straight, and a slope is made of steps.
- Bars are `filled`, at least 2 apart, and the axis is a line of 1 under them, drawn last.
- A grid line is 1 thick and lies under everything. A limit is the same line with every other pixel left out.
- A value on a line is a square of 5: black, with its colour inside.
- Where two kinds have to differ without colour, leave out every fourth pixel of a row, one further in each row.

## Words

- Large number: `theme.textTheme.display`. Label, above it: `theme.textTheme.caption` in `theme.colors.secondaryText`.
- A scale, and a bar's value above it: `theme.textTheme.caption`, 4 off the drawing. The chosen one's is `theme.colors.text`.

## Foreign here

- A round end, a rounded corner, a shadow, a gradient, a shape one sees through.
- A line that curves between two values.
- A position that is no whole pixel.
- A green for good, a yellow for late.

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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    final theme = MacOs9Theme.of(context), type = theme.textTheme;
    final c = theme.colors, grid = MacOs9Grid.of(context);
    final quiet = type.caption.copyWith(color: c.secondaryText);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: quiet),
          Text(figure, style: type.display),
          SizedBox(height: grid.size(8)),
          MacOs9Paint(
            painter: (canvas) {
              int x(double hour) => (canvas.width * (hour - 6) / 16).round();
              void hours((double, double) span, Color color) {
                final from = x(span.$1), high = canvas.height - 4;
                filled(canvas, c, from, x(span.$2) - from, high, color);
              }

              for (var hour = 8; hour < 22; hour += 2) {
                canvas.rect(x(hour + 0.0), 0, 1, canvas.height, c.shades[11]);
              }
              for (final span in taken) {
                hours(span, c.shades[9]);
              }
              hours(chosen, c.accent.dark);
              canvas.rect(0, canvas.height - 1, canvas.width, 1, c.shades[0]);
              lit(canvas, c, x(now));
            },
            child: SizedBox(height: grid.size(36)),
          ),
          SizedBox(height: grid.size(4)),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: quiet),
        ],
      ),
    );
  }
}
```
