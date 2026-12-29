# Bar chart in Hologram

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for many values over time.
- [Pie or donut chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/pie-chart/hologram.md) for the parts of a whole.
- [Heatmap](https://wenkaifan0720.github.io/flutter_design_systems/docs/heatmap/hologram.md) for amounts in rows and columns.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Compare monthly orders

With the chart focused, Left and Right step from bar to bar (mirrored right to left; Up and Down when the bars lie as rows), Home and End go to the first and last; Escape lets go.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});

  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get values =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 12),
          HologramBarChart(
            height: 160,
            labels: months,
            series: [HologramChartSeries('Orders', values)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: CompareQuarters()),
  ),
);
```

## Parameters

- `labels`: The labels along the foot, one for each value.
- `series`: The series, each a `HologramChartSeries`; with more than one, a legend stands under the plot.
- `semanticLabel`: What it shows, said first by a screen reader.
- `horizontal`: Whether the bars lie as rows, the values running across from the reading start: for long names, or many of them.
- `height`: Its height, the labels included.
- `valueFormat`: How its values are written, with their unit; the reader's numbers alone when null.
- `semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `interaction`: What touches and clicks do: `HologramChartInteraction.tapOnly` in a list that scrolls, `HologramChartInteraction.hoverOnly` on a card that opens.
- `emptyLabel`: What the plot says with nothing to show; "No results" in the reader's language when null.
- `onActivePointChanged`: Called when the picked point changes.
- `focusNode`: Its focus, to move it from outside.
- `autofocus`: Whether it takes the focus when it first shows.
- `style`: Overrides, over `HologramThemeData.chartStyle`: the scale's words (`foregroundColor`, `textStyle`).

API: [HologramBarChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramBarChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Left and Right go from point to point, Up and Down from one series to the other, and Home and End to the first and the last point. Escape lets the point go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the point that is picked. "Show data table" opens the values as a table.
- **Direction and type.** In right-to-left text the values run from the right, and Left and Right follow them. At 200% text the labels on the axes grow.
