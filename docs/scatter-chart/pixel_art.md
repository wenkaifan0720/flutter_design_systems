# Scatter chart in Pixel

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/pixel_art.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/pixel_art.md) for one value of each item.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Compare pets' age and weight

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  PixelScatterSeries('Cats', [
    (1, 3.2),
    (2, 4.1),
    (4, 4.6),
    (6, 5.0),
    (9, 4.4),
    (12, 3.9),
  ]),
  PixelScatterSeries('Dogs', [
    (1, 9),
    (3, 22),
    (5, 28),
    (7, 25),
    (10, 30),
    (13, 18),
  ]),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const PixelScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      valueFormat: PixelChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series (PixelScatterSeries), each a name and a list of (x, y) points.
- `semanticLabel`: What a screen reader calls the chart.
- `valueFormat`: Writes the y values with their unit (" kg").
- `height`: The chart's height, in art pixels.
- `interaction`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `onActivePointChanged`: Called with the point picked, or null.

API: [PixelScatterChart](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.
