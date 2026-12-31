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

- `columns`: The columns.
- `rows`: The rows, with a text for each column.
- `minWidth`: The least width of the table; where there is less room it scrolls sideways.
- `cellBuilder`: Builds a cell from the indexes of its row and column, in place of its text.
- `size`: The height of a row, from 24 to 64.
- `style`: Its style, over `CarbonThemeData.tableStyle`.

API: [CarbonTable](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
