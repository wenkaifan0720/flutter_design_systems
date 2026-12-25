# Table in Minimal

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/minimal.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/minimal.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md) for items with one or two facts.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Compare costs

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalTable(
            columns: const [
              MinimalColumn('Item'),
              MinimalColumn('Cost', numeric: true),
            ],
            rows: [
              MinimalTableRow([
                const MinimalCell('Paper'),
                MinimalCell(doubleOrder ? '£8' : '£4'),
              ]),
              MinimalTableRow([
                const MinimalCell('Ink'),
                MinimalCell(doubleOrder ? '£14' : '£7'),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, start to end.
- `rows`: The rows, top to bottom.
- `onRowPressed`: Receives the row the reader activates.
- `sortColumn`: The column the rows are sorted by, for the header's indicator.
- `sortAscending`: Whether the sorted column runs up.
- `onSort`: Receives the chosen column and sort direction.
- `emptyLabel`: The quiet line a table with no rows prints under its header.
- `minWidth`: Sets the minimum table width before horizontal scrolling.

API: [MinimalTable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
