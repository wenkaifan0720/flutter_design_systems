# Scatter chart in Hologram

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for one value of each item.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Compare pets' age and weight

With the chart focused, Left and Right walk a series' points (mirrored right to left), Up and Down move to the next series, Home and End go to the first and last point; Escape lets go.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: HologramScatterChart(
      semanticLabel: 'Age and weight',
      valueFormat: const HologramChartValueFormat(suffix: ' kg'),
      formatX: (years) => '${years.round()} years',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: const [
        HologramScatterSeries('Cats', [
          (1.2, 3.6),
          (2.6, 4.4),
          (4.1, 4.9),
          (6.5, 5.2),
          (9, 4.6),
        ]),
        HologramScatterSeries('Dogs', [
          (0.8, 8.5),
          (2, 21),
          (3.5, 18.4),
          (5.2, 27.3),
          (7.8, 24.1),
          (10.5, 19.6),
        ]),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The series, each a `HologramScatterSeries` of x and y points; with more than one, a legend stands under the plot.
- `semanticLabel`: What it shows, said first by a screen reader.
- `height`: Its height, the labels included.
- `valueFormat`: How its y values are written, with their unit.
- `formatX`: How its x values are written; the reader's numbers when null.
- `semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `interaction`: What touches and clicks do.
- `emptyLabel`: What the plot says with nothing to show.
- `onActivePointChanged`: Called when the picked point changes.
- `focusNode`: Its focus, to move it from outside.
- `autofocus`: Whether it takes the focus when it first shows.
- `style`: Overrides, over `HologramThemeData.chartStyle`: the scale's words (`foregroundColor`, `textStyle`).

API: [HologramScatterChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.
