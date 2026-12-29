# Area chart in Hologram

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for a value that rises and falls.
- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for separate amounts.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Track cumulative spending

With the chart focused, Left and Right step from point to point (mirrored right to left), Home and End go to the first and last; Escape lets go.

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

- `labels`: The labels along the foot, one for each value.
- `series`: The series, each a `HologramChartSeries`; with more than one, a legend stands under the plot.
- `semanticLabel`: What it shows, said first by a screen reader.
- `height`: Its height, the labels included.
- `valueFormat`: How its values are written, with their unit; the reader's numbers alone when null.
- `semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `interaction`: What touches and clicks do: `HologramChartInteraction.tapOnly` in a list that scrolls, `HologramChartInteraction.hoverOnly` on a card that opens.
- `emptyLabel`: What the plot says with nothing to show; "No results" in the reader's language when null.
- `onActivePointChanged`: Called when the picked point changes.
- `focusNode`: Its focus, to move it from outside.
- `autofocus`: Whether it takes the focus when it first shows.
- `style`: Overrides, over `HologramThemeData.chartStyle`: the scale's words (`foregroundColor`, `textStyle`).

API: [HologramAreaChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramAreaChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
