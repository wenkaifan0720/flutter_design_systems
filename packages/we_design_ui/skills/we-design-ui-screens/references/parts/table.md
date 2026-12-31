# Table: `WeTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`WeDataTable`](data-table.md) for rows people sort.
- [`WeDescriptionList`](description-list.md) for the facts of one item.
- [`WeListTile`](list-row.md) for items with one or two facts.

## How it is made

`WeTable(…)`

- `required List<WeTableColumn> columns`: The columns, in order.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`WeTableColumn(…)`: A column of a `WeTable`.

- `required Widget label`: The heading.
- `bool numeric = false`: Whether it has numbers.
- `double flex = 1`: The share of the space that is left when every column has the width of its longest cell.

Has to be true: `flex > 0`.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        children: [
          WeListGroup(
            children: [
              WeTable(
                semanticLabel: 'Costs',
                columns: const [
                  WeTableColumn(label: Text('Item')),
                  WeTableColumn(label: Text('Cost'), numeric: true),
                ],
                rows: [
                  [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
                  [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
