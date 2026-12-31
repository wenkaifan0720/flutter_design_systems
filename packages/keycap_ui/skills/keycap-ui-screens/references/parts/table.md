# Table: `KeycapTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`KeycapDataTable`](data-table.md) for rows people sort.
- [`KeycapDescriptionList`](description-list.md) for the facts of one item.
- [`KeycapListTile`](list-row.md) for items with one or two facts.

## How it is made

`KeycapTable(…)`

- `required List<KeycapTableColumn> columns`: The columns, in order.
- `required List<List<Widget>> rows`: The rows, each with a widget for every column.

## Its pieces

`KeycapTableColumn(label, …)`: A column of a `KeycapTable`.

- `Widget label`: The label above the column.
- `bool numeric = false`: Whether it holds numbers, which are then at the end of the column.
- `int flex = 1`: Its share of the width.

Used with it: [`KeycapButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapTable(
            columns: const [
              KeycapTableColumn(Text('Item')),
              KeycapTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              [Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
