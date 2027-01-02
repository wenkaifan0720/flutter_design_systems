# Area chart in Hologram

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for separate amounts.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Track cumulative spending

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get values =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          HologramAreaChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [HologramChartSeries('Spent', values)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: TrackSpending()),
  ),
);
```

## Parameters

- `labels`: The labels at the bottom, one for each value.
- `series`: The series.
- `semanticLabel`: The name for a screen reader, such as "Hours of each day".
- `height`: The height, with the labels.
- `valueFormat`: How the values are written; null writes only the number, as in the user's language.
- `semanticSummary`: What a screen reader says about the values; null describes them.
- `interaction`: How it reacts to the pointer and to touch.
- `emptyLabel`: The text when there are no values; null uses "No results" in the user's language.
- `onActivePointChanged`: Called with the highlighted point, or with null when there is none.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Its style, over `HologramThemeData.chartStyle`.

API: [HologramAreaChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. In most design systems an action, "Show data table", opens the values as a table.
- **Zoom.** Where a design system has a [chart overview](../chart-overview/), people can zoom in a chart that you give a range.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. The labels on the axes grow with larger text.
