# Data table: `BrutalDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`BrutalTable`](table.md) for figures people only read.
- [`BrutalListTile`](list-row.md) for items people open one by one.

## How it is made

`BrutalDataTable<R>(…)`

- `required BrutalTableController<R> controller`: The rows, the columns and what is shown of them.
- `required String Function(R, String) cell`: The text of a cell, for a row and the id of a column.
- `Widget Function(BuildContext, R, String)? cellBuilder`: Builds the content of a cell, instead of the text of `cell`.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what a row shows when it is open; null for a row that can't open.
- `bool selectable = true`: Whether rows can be selected with a tap or Space.
- `ValueChanged<R>? onActivate`: Called for a row on Enter, or on a tap when rows can't be selected.
- `String? emptyText`: The text when there are no rows; null uses "No results" in the user's language.

## Its pieces

`BrutalDataColumn<R>(…)`: A column of a `BrutalDataTable`.

- `required String id`: The name of the column for the controller, such as in `RawDataTableController.sortBy`.
- `required String label`: The heading.
- `Comparable<Object?> Function(R)? sortKey`: The value of a row to sort by; null for a column that can't be sorted.
- `bool numeric = false`: Whether it holds numbers, for you to align them at the end.
- `int flex = 1`: Its share of the width of the table.

`BrutalTableController<R>(…)`: The rows of a `BrutalDataTable`, with the filter (`query`), the sorting, the selection and the page.

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<BrutalDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: What tells a row from the others; null takes the row itself.
- `int? pageSize`: The number of rows on a page; null for all rows on one page.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = BrutalTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      BrutalDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      BrutalDataColumn(
        id: 'units',
        label: 'Units',
        numeric: true,
        sortKey: (item) => item.$2,
      ),
    ],
  );
  @override
  void dispose() {
    stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: BrutalDataTable<(String, int)>(
        controller: stock,
        cell: (item, column) => column == 'item' ? item.$1 : '${item.$2}',
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = BrutalTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      BrutalDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      BrutalDataColumn(
        id: 'total',
        label: 'Total',
        numeric: true,
        sortKey: (order) => order.$2,
      ),
    ],
  );

  String cell((String, int, String) order, String column) =>
      column == 'order' ? order.$1 : '\$${order.$2}';

  @override
  void dispose() {
    orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: BrutalDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: cell,
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
