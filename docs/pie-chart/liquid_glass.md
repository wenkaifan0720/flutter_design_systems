# Pie or donut chart in Liquid Glass

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [Bar chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/bar-chart/liquid_glass.md) for more parts, or parts of nearly the same size.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/liquid_glass.md) for one part of a whole.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Compare budget shares

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: GlassPieChart(
              slices: [
                GlassPieSlice(label: 'Supplies', value: amounts[0]),
                GlassPieSlice(label: 'Travel', value: amounts[1]),
                GlassPieSlice(label: 'Fees', value: amounts[2]),
              ],
              semanticLabel: '$period budget by category',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CompareBudgets()),
  ),
);
```

## Parameters

- `slices`: The slices, in order.
- `semanticLabel`: What the chart shows ("Spending"), said first by a screen reader.
- `innerRadius`: The hole's radius as a share of the pie's: 0, a pie.
- `angularInset`: How far each slice's sides stand in from its neighbours', in points.
- `cornerRadius`: The radius of the slices' corners, in points.
- `centerBuilder`: What shows in the middle (the hole of a donut), as Apple's sample charts put the picked slice's name there; null: nothing.
- `onSelected`: Called with the slice picked, or null when the pick goes.
- `valueFormat`: How the values are written for a screen reader; null: as the user's language writes numbers.
- `GlassPieSlice`: A slice of a `GlassPieChart`: its name, its value and, if it has one, its own colour.

API: [GlassPieChart](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassPieChart-class.html)

## Shared behaviour

- **Keyboard and focus.** The chart is one Tab stop. Right and Down go to the next slice, Left and Up to the one before, and Home and End to the first and the last. Escape lets the slice go.
- **Screen readers.** Give the chart a name. It is read with a summary of its data, then with the slice that is picked, such as "40%, Rent: 1,200".
- **Direction and type.** In right-to-left text Left and Right change places. The words in the legend grow with the text.
