# Table: `BrutalTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`BrutalDataTable`](data-table.md) for rows people sort.
- [`BrutalDescriptionList`](description-list.md) for the facts of one item.
- [`BrutalListTile`](list-row.md) for items with one or two facts.

## How it is made

`BrutalTable(…)`

- `required List<BrutalTableColumn> columns`: The columns.
- `required List<List<String>> rows`: The rows, with a text for each column.
- `double minColumnWidth = 112`: The least width of a column.

## Its pieces

`BrutalTableColumn(label, …)`: A column of a `BrutalTable`.

- `String label`: The heading.
- `bool numeric = false`: Whether the cells are numbers, which stand at the end in digits of the same width.
- `double flex = 1`: Its share of the width of the table.

Used with it: [`BrutalButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalTable(
            columns: const [
              BrutalTableColumn('Item'),
              BrutalTableColumn('Cost', numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
