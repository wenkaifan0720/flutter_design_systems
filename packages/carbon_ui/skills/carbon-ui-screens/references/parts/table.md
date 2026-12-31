# Table: `CarbonTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`CarbonDataTable`](data-table.md) for rows people sort.
- [`CarbonDescriptionList`](description-list.md) for the facts of one item.
- [`CarbonListTile`](list-row.md) for items with one or two facts.

## How it is made

`CarbonTable(…)`

- `required List<CarbonTableColumn> columns`: The columns.
- `required List<List<String>> rows`: The rows, with a text for each column.
- `double minWidth = 320`: The least width of the table; where there is less room it scrolls sideways.
- `Widget Function(BuildContext, int, int)? cellBuilder`: Builds a cell from the indexes of its row and column, in place of its text.
- `CarbonTableSize size = CarbonTableSize.lg`: The height of a row, from 24 to 64.

## Its pieces

`CarbonTableColumn(label, …)`: A column of a `CarbonTable`.

- `String label`: Its label.
- `int flex = 1`: Its share of the width.
- `bool numeric = false`: Whether it holds numbers: they stand at the end.

`CarbonTableSize`: `xs`, `sm`, `md`, `lg`, `xl`

Used with it: [`CarbonButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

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
```
