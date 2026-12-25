# Table: `FrostedTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`FrostedDataTable`](data-table.md) for rows people sort.
- [`FrostedDescriptionList`](description-list.md) for the facts of one item.
- [`FrostedListTile`](list-row.md) for items with one or two facts.

## How it is made

`FrostedTable(…)`

- `required List<FrostedTableColumn> columns`: Defines the headings, column widths and alignment.
- `required List<List<Object>> rows`: The rows in reading order.
- `double minColumnWidth = 96`: The minimum column width before records switch to a stacked layout.
- `String? semanticsLabel`: Names the table for a screen reader.

## Its pieces

`FrostedTableColumn(label, …)`

- `Widget label`: The column's head.
- `bool numeric = false`: Whether its cells are figures, set to the end.
- `double flex = 1`: Its share of the width.

Used with it: [`FrostedButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 700),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FrostedTable(
            columns: const [
              FrostedTableColumn(Text('Item')),
              FrostedTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
