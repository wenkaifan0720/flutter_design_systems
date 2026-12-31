# Table: `LacquerTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`LacquerDataTable`](data-table.md) for rows people sort.
- [`LacquerDescriptionList`](description-list.md) for the facts of one item.
- [`LacquerListTile`](list-row.md) for items with one or two facts.

## How it is made

`LacquerTable(…)`

- `required List<LacquerTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `double minColumnWidth = 96`: The least width of a column, below which the table scrolls.

## Its pieces

`LacquerTableColumn(label, …)`: A column of a `LacquerTable`.

- `Widget label`: The heading.
- `bool numeric = false`: Whether it holds numbers, which are aligned at the end.
- `int flex = 1`: Its share of the width.

Used with it: [`LacquerButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerTable(
            columns: const [
              LacquerTableColumn(Text('Item')),
              LacquerTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              [Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
