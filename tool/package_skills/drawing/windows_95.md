## What it stands on

A white field that lies deeper than the grey page, with the edge that lists and text fields have: fill it with
`theme.colors.field` and draw `canvas.edge(Win95Edge.field, theme.colors)` last. The edge takes 2 pixels on each side.

## Colours

- Main shape: `win95SeriesColor(theme.colors, 1)`, teal. Further kinds: `win95SeriesColor(theme.colors, 0)` and 2 to 5.
- One of many of a kind: the same teal. The chosen one, or today, is `theme.colors.progress`, dark blue.
- What is empty: `theme.colors.field`, with nothing in it.
- More or less of one thing: steps between two colours, at most five: `Color.lerp(theme.colors.field, theme.colors.progress, .4)!`.
- Now: `theme.colors.error`, a red line.
- Good, late, low: no colour, a word in a `Win95Tag` says it. Bad, or below zero: `theme.colors.error`.
- Grid: every other pixel of a line in `theme.colors.shadow`, in dark mode `theme.colors.light`. Axis: `theme.colors.fieldText`.
- Text: `theme.colors.text` for numbers, `theme.colors.secondaryText` for a scale.

## Line, ends, corners, fill

A painting is a `Win95Paint`. Its `painter:` gets a `Win95Canvas`, which counts in Windows 95's pixels from the start side: whole
numbers only, and right to left is mirrored by itself. Draw with its `rect`, `outline`, `edge` and `bitmap` alone.

```dart
/// A column in [color] on the line [foot], with light from the top at the start
/// and a black line at its end.
void column(
  Win95Canvas canvas,
  int x,
  int top,
  int width,
  int foot,
  Color color,
) {
  final light = Color.lerp(color, const Color(0xFFFFFFFF), .4)!;
  canvas
    ..rect(x, top, width, foot - top, color)
    ..rect(x, top, width - 1, 1, light)
    ..rect(x, top + 1, 1, foot - top - 1, light)
    ..rect(x + width - 1, top, 1, foot - top, const Color(0xFF000000));
}

/// A line of steps through [points], two pixels thick.
void traced(Win95Canvas canvas, List<(int, int)> points, Color color) {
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

/// A line of the grid, from top to foot.
void dotted(Win95Canvas canvas, Win95Colors c, int x, int foot) {
  for (var y = 4; y < foot; y += 2) {
    canvas.rect(x, y, 1, 1, c.isDark ? c.light : c.shadow);
  }
}
```

- Corners are square, ends are cut straight, and a slope is made of steps.
- Columns are `column`, at least 2 apart, and the axis is a line of 1 under them, drawn after them.
- A grid line is 1 thick, dotted, and lies under everything. Now is a whole line of 2.
- A value on a line is a square of 7: a black outline, with its colour inside.
- Where two kinds have to differ without colour, leave out every fourth pixel of a row, one further in each row.

## Words

- Large number: `theme.textTheme.heading`, which is bold; nothing is larger than that. Label, above it: `theme.textTheme.caption` in
  `theme.colors.secondaryText`.
- A scale, and a column's value above it: `theme.textTheme.caption`, 4 off the drawing. The chosen one's is bold:
  `theme.textTheme.title`.

## Foreign here

- A round end, a rounded corner, a shadow, a gradient, a shape one sees through.
- A line that curves between two values.
- A position that is no whole pixel.
- A green for good, a yellow for late.

## One, whole

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
    final theme = Win95Theme.of(context), type = theme.textTheme;
    final c = theme.colors, grid = Win95Grid.of(context);
    final quiet = type.caption.copyWith(color: c.secondaryText);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: quiet),
          Text(figure, style: type.heading),
          SizedBox(height: grid.size(8)),
          Win95Paint(
            painter: (canvas) {
              int x(double hour) => (canvas.width * (hour - 6) / 16).round();
              final foot = canvas.height - 3;
              void hours((double, double) span, Color color) {
                final from = x(span.$1);
                column(canvas, from, 7, x(span.$2) - from, foot, color);
              }

              canvas.rect(0, 0, canvas.width, canvas.height, c.field);
              for (var hour = 8; hour < 22; hour += 2) {
                dotted(canvas, c, x(hour + 0.0), foot);
              }
              for (final span in taken) {
                hours(span, win95SeriesColor(c, 1));
              }
              hours(chosen, c.progress);
              canvas
                ..rect(2, foot, canvas.width - 4, 1, c.fieldText)
                ..rect(x(now), 2, 2, foot - 2, c.error)
                ..edge(Win95Edge.field, c);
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
