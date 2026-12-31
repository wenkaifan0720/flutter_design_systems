# Table: `NothingTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`NothingDataTable`](data-table.md) for rows people sort.
- [`NothingDescriptionList`](description-list.md) for the facts of one item.
- [`NothingListTile`](list-row.md) for items with one or two facts.

## How it is made

`NothingTable(…)`

- `required List<NothingTableColumn> columns`: The columns in their order.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `bool striped = false`: Whether every second row has a grey background, in place of lines.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`NothingTableColumn(…)`: A column of a `NothingTable`.

- `required Widget label`: The title.
- `bool numeric = false`: Whether it has numbers, which are aligned at the end.
- `double flex = 1`: Its share of the width that is left when each column has what its text needs.

Has to be true: `flex > 0`.

Used with it: [`NothingButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingTable(
            semanticLabel: 'Costs',
            columns: const [
              NothingTableColumn(label: Text('Item')),
              NothingTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: NothingButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
