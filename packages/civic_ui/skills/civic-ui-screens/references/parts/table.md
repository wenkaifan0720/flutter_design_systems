# Table: `CivicTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`CivicSummaryList`](description-list.md) for the facts of one item.
- [`CivicListRow`](list-row.md) for items with one or two facts.

## How it is made

`CivicTable<R>(…)`

- `required RawDataTableController<R> controller`: The rows and the columns, and how they are sorted, selected and split into pages.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds a cell.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds more about a row, shown below it when the row is opened; null for a row without more.
- `Widget? caption`: The title above the table.
- `bool selectable = false`: Whether rows can be selected.
- `ValueChanged<R>? onActivate`: Called when a row is pressed.

Used with it: [`CivicButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  final orders = RawDataTableController<(String, int)>(
    rows: const [('Paper', 4), ('Ink', 7)],
    columns: const [
      RawDataColumn(id: 'item', label: 'Item'),
      RawDataColumn(id: 'cost', label: 'Cost', numeric: true),
    ],
  );
  @override
  void dispose() {
    orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CivicTable<(String, int)>(
            controller: orders,
            cellBuilder: (context, item, column) => Text(
              column.id == 'item'
                  ? item.$1
                  : '£${item.$2 * (doubleOrder ? 2 : 1)}',
            ),
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
