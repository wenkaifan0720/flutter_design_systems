# Table in IBM Carbon

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/carbon.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/carbon.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md) for items with one or two facts.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Compare costs

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonTable(
            columns: const [
              CarbonTableColumn('Item'),
              CarbonTableColumn('Cost', numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: Its columns.
- `rows`: Its rows, a cell's text per column.
- `minWidth`: The least width it keeps before it scrolls sideways.
- `cellBuilder`: What the cell at a row and a column (their indexes) shows, in place of its text.
- `size`: Carbon's row height: xs 24, sm 32, md 40, lg 48 (Carbon's default), xl 64.
- `style`: Overrides, over `CarbonThemeData.tableStyle`: the cells' text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the lines (the ruled one under the headings and the light ones between rows: `RawStyle.side`, else `RawStyle.sideColor`), each cell's padding (`RawStyle.padding`) and its size.

API: [CarbonTable](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
