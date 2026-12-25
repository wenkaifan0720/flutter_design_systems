# Table in Material (Flutter)

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md) for items with one or two facts.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Compare costs

```dart
import 'package:material_ui/material_ui.dart';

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
          DataTable(
            columns: const [
              DataColumn(label: Text('Item')),
              DataColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              DataRow(
                cells: [
                  const DataCell(Text('Paper')),
                  DataCell(Text(doubleOrder ? '£8' : '£4')),
                ],
              ),
              DataRow(
                cells: [
                  const DataCell(Text('Ink')),
                  DataCell(Text(doubleOrder ? '£14' : '£7')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: CompareCosts())),
  ),
);
```

## Parameters

- `columns`: The headings, as DataColumn labels; numeric columns align to the end.
- `rows`: The rows, as DataRow cells in column order.
- `sortColumnIndex`: The column the rows are sorted by.
- `sortAscending`: Whether that sort runs upward.
- `showCheckboxColumn`: Whether selectable rows show check boxes.

API: [DataTable](https://pub.dev/documentation/material_ui/latest/material_ui/DataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
