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

- `series`: The series.
- `semanticLabel`: The name for a screen reader.
- `height`: The height, with the labels.
- `valueFormat`: How the y values are written.
- `formatX`: The text for an x value; null writes the number as in the user's language.
- `semanticSummary`: What a screen reader says about the values; null describes them.
- `interaction`: How it reacts to the pointer and to touch.
- `emptyLabel`: The text when there are no values; null uses "No results" in the user's language.
- `onActivePointChanged`: Called with the highlighted point, or with null when there is none.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Its style, over `HologramThemeData.chartStyle`.

API: [HologramScatterChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right step through the points in order of age; Up and Down move to the other series at the nearest age.
- **Screen readers.** The chart reads a summary, then the picked point, such as "2.6, Cats: 4.4". "Show data table" opens the points as a table.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the axis labels grow and the plot keeps its points.
