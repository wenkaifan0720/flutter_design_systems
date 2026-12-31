# Table in Fluent

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/fluent2.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/fluent2.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md) for items with one or two facts.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Compare costs

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2Table(
            columns: const [
              Fluent2TableColumn('Item', minWidth: 72),
              Fluent2TableColumn('Cost', minWidth: 60, numeric: true),
            ],
            rows: [
              Fluent2TableRow(
                cells: [
                  const Fluent2TableCell('Paper'),
                  Fluent2TableCell(doubleOrder ? '£8' : '£4'),
                ],
              ),
              Fluent2TableRow(
                cells: [
                  const Fluent2TableCell('Ink'),
                  Fluent2TableCell(doubleOrder ? '£14' : '£7'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, in order.
- `rows`: The rows, in order.
- `sortColumn`: The index of the column by which the rows are sorted, marked with an arrow.
- `sortDirection`: The direction of the arrow.
- `onSort`: Called with the index of a `Fluent2TableColumn.sortable` column when its heading is pressed.
- `selected`: The indexes of the selected rows.
- `onSelectionChanged`: Called with the new selection; null disables the check boxes.
- `size`: The height of the rows.
- `selectionAppearance`: The colour of a selected row.
- `semanticLabel`: The name for a screen reader.

API: [Fluent2Table](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Table-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
