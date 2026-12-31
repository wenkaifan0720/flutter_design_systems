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

## Its pieces

`RawDataColumn<R>(…)`: A column of a `RawDataTable`.

- `required String id`: The name of the column for the controller, such as in `RawDataTableController.sortBy`.
- `required String label`: The heading.
- `Comparable<Object?> Function(R)? sortKey`: The value of a row to sort by; null for a column that can't be sorted.
- `bool numeric = false`: Whether it holds numbers, for you to align them at the end.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.

`RawDataTableController<R>(…)`: Holds the rows of a `RawDataTable`, and how they are filtered, sorted, selected and divided into pages.

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<RawDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: `rowKey` gives a row a key that stays the same when you replace the rows, so that it stays selected; null uses the row itself.
- `int? pageSize`: The number of rows on a page; null for all rows on one page.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.
- `bool cycleToUnsorted = true`: Whether a third press on a heading ends the sorting.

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
