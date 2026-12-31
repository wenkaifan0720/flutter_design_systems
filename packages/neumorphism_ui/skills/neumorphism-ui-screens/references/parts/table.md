# Table: `NeumorphicTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`NeumorphicDataTable`](data-table.md) for rows people sort.
- [`NeumorphicDescriptionList`](description-list.md) for the facts of one item.
- [`NeumorphicListTile`](list-row.md) for items with one or two facts.

## How it is made

`NeumorphicTable(…)`

- `required List<NeumorphicTableColumn> columns`: The columns, in order.
- `required List<NeumorphicTableRow> rows`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `double stackBelow = 520`: The width below which each row becomes a card, with the label of the column beside each value.

## Its pieces

`NeumorphicTableColumn(…)`: A column of a `NeumorphicTable`.

- `required Widget label`: The label above the column.
- `bool numeric = false`: Whether it holds numbers, which are then at the end of the column.
- `int flex = 1`: Its share of the width.

Has to be true: `flex > 0`.

`NeumorphicTableRow(cells, …)`: A row of a `NeumorphicTable`, with a cell for each column.

- `List<Object> cells`: The content of each cell: a widget, or anything else as text.
- `VoidCallback? onPressed`: Called when it is pressed; null for a row that can't be pressed.
- `bool selected = false`: Whether it is selected.
- `String? semanticLabel`: What a screen reader reads for the row; null reads its cells.

Used with it: [`NeumorphicButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicTable(
            columns: const [
              NeumorphicTableColumn(label: Text('Item')),
              NeumorphicTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              NeumorphicTableRow(['Paper', doubleOrder ? '£8' : '£4']),
              NeumorphicTableRow(['Ink', doubleOrder ? '£14' : '£7']),
            ],
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
