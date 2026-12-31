# Table: `ClayTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`ClayDataTable`](data-table.md) for rows people sort.
- [`ClayDescriptionList`](description-list.md) for the facts of one item.
- [`ClayListTile`](list-row.md) for items with one or two facts.

## How it is made

`ClayTable(…)`

- `required List<ClayTableColumn> columns`: The columns, in order.
- `required List<List<String>> rows`: The rows, each with a text for every column.
- `Widget? Function(BuildContext, int, int)? cellBuilder`: Builds the content of a cell in place of its text; null shows the text.
- `double minColumnWidth = 96`: The narrowest a column gets before the table scrolls.

## Its pieces

`ClayTableColumn(label, …)`: A column of a `ClayTable`.

- `String label`: The label.
- `bool numeric = false`: Whether it holds numbers, which are then at the end of the column.
- `int flex = 1`: Its share of the width.

Used with it: [`ClayButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayTable(
            columns: const [
              ClayTableColumn('Item'),
              ClayTableColumn('Cost', numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
