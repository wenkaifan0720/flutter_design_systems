# Pie or donut chart in Retro Desktop

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/retro_desktop.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/retro_desktop.md) for one part of a whole.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Compare budget shares

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  String get period => alternate ? 'Plan B' : 'Plan A';
  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · budget by category'),
            const SizedBox(height: 12),
            RetroDesktopPieChart(
              semanticLabel: '$period budget by category',
              labels: const ['Supplies', 'Travel', 'Fees'],
              series: [RetroDesktopChartSeries('Budget', amounts)],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show Plan A' : 'Show Plan B'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the budget and plan.
- `labels`: Category names in the same order as the amounts.
- `series`: The budget amounts used to size the slices.
- `height`: Sets the plot height.

API: [RetroDesktopPieChart](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
