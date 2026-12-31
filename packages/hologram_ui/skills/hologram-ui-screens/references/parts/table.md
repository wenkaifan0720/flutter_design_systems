# Table: `HologramTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`HologramDataTable`](data-table.md) for rows people sort.
- [`HologramDescriptionList`](description-list.md) for the facts of one item.
- [`HologramListRow`](list-row.md) for items with one or two facts.

## How it is made

`HologramTable(…)`

- `required List<HologramTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `bool striped = false`: Whether every second row has a faint surface.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HologramTableColumn(label, …)`: A column of a `HologramTable`.

- `String label`: The name in the header.
- `int flex = 1`: How much of the width it takes, compared with the other columns.
- `bool numeric = false`: Whether it holds numbers, which are at the end of the column with digits of equal width.

Used with it: [`HologramButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramTable(
            semanticLabel: 'Costs',
            columns: const [
              HologramTableColumn('Item'),
              HologramTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
