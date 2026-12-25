# Line chart in Hologram

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/hologram.md) for a few separate amounts.
- [Area chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/area-chart/hologram.md) for an amount that adds up.
- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/hologram.md) for the direction alone, beside a figure.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Compare daily balances

With the chart focused, Left and Right step from point to point (mirrored right to left), Home and End go to the first and last; Escape lets go.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});

  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get values =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          HologramLineChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [HologramChartSeries('Balance', values)],
            semanticLabel: '$period daily balance',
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
    home: Center(child: CompareBalances()),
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

API: [HologramLineChart](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramLineChart-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the period button and activate it. Where the chart accepts focus, try its arrow keys to inspect a point.
- **Screen readers.** Read the period and the chart’s description. The value or summary provided by the look changes with the data.
- **Direction and type.** The surrounding text follows reading direction. Check the plot’s own ordering, labels and legend in RTL and at larger type.
