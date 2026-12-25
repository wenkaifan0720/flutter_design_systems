# Table in Hologram

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hologram.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hologram.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md) for items with one or two facts.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Compare costs

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramTable(
            semanticLabel: 'Costs',
            columns: const [
              HologramTableColumn('Item'),
              HologramTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, each a `HologramTableColumn`: its name, its share of the width and whether its cells are figures.
- `rows`: The rows: a cell for each column.
- `striped`: Whether every second row stands on a faint plane of light.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `HologramThemeData.tableStyle`: the rules' light (`sideColor`), the cells' words (`foregroundColor`, `textStyle`) and their padding (`padding`).

API: [HologramTable](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
