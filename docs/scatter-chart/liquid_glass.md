# Scatter chart in Liquid Glass

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md) for one value over time.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/liquid_glass.md) for one value of each item.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Compare pets' age and weight

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  GlassChartSeries(
    label: 'Cats',
    x: [1, 2, 4, 6, 9, 12],
    values: [3.2, 4.1, 4.6, 5.0, 4.4, 3.9],
  ),
  GlassChartSeries(
    label: 'Dogs',
    x: [1, 3, 5, 7, 10, 13],
    values: [9, 22, 28, 25, 30, 18],
  ),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 240),
    child: GlassScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ComparePets()),
  ),
);
```

## Parameters

- `series`: The points: each series' `GlassChartSeries.x` and values.
- `semanticLabel`: What the chart shows ("Height and stride"), said first by a screen reader.
- `includesZero`: Whether both scales reach 0.
- `valueFormat`: How the values are written; null: as the user's language writes numbers.
- `formatX`: How the numbers of x are written; null: as the user's language writes them.
- `onSelected`: Called with the point picked (its series and its place in it), or null when the pick goes.
- `calloutBuilder`: What the callout over a picked point shows; null: a `GlassChartCallout` of its x and value.

API: [GlassScatterChart](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassScatterChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point in the order of the lower axis, and Up and Down to the nearest point of the other series. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked, such as "2.6, Cats: 4.4". In most design systems your app can offer the values as a table, with `onShowTable`.
- **Direction and type.** In right-to-left text the values run from the right. The labels on the axes grow with larger text.
