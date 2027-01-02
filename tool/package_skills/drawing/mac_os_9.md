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

## One, whole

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
