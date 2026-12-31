# Table: `StreamlineTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`StreamlineDataTable`](data-table.md) for rows people sort.
- [`StreamlineDescriptionList`](description-list.md) for the facts of one item.
- [`StreamlineListTile`](list-row.md) for items with one or two facts.

## How it is made

`StreamlineTable(…)`

- `required List<StreamlineTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, each with a widget for every column, usually a `Text`.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineTableColumn(label, …)`: A column of a `StreamlineTable`.

- `String label`: The heading.
- `int flex = 1`: Its share of the width that the columns don't need.
- `bool numeric = false`: Whether its cells line up at the end, as numbers do.

Has to be true: `flex > 0`.

Used with it: [`StreamlineButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineTable(
            semanticLabel: 'Costs',
            columns: const [
              StreamlineTableColumn('Item'),
              StreamlineTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
