# Data table: `LacquerDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`LacquerTable`](table.md) for figures people only read.
- [`LacquerListTile`](list-row.md) for items people open one by one.

## How it is made

`LacquerDataTable<R>(…)`

- `required LacquerTableController<R> controller`: The rows and columns, with their sorting, selection and page.
- `required Widget Function(BuildContext, R, String) cellBuilder`: Builds a cell.
- `bool selectable = true`: Whether rows can be selected.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what a row shows below it when it is opened; null for a row that can't be opened.
- `Widget? empty`: Shown when there is no row; "No results" in the app's language when null.

## Its pieces

`LacquerDataColumn<R>(…)`: A column of a `LacquerDataTable`.

- `required String id`: The name of the column for the controller, such as in `RawDataTableController.sortBy`.
- `required String label`: The heading.
- `Comparable<Object?> Function(R)? sortKey`: The value of a row to sort by; null for a column that can't be sorted.
- `bool numeric = false`: Whether it holds numbers, for you to align them at the end.
- `int flex = 1`: Its share of the width of the table.

`LacquerTableController<R>(…)`: The rows of a `LacquerDataTable`, with their sorting, filter, page and selection.

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<LacquerDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: What tells a row from the others; null takes the row itself.
- `int? pageSize`: The number of rows on a page; null for all rows on one page.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = LacquerTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      LacquerDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      LacquerDataColumn(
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
      child: LacquerDataTable<(String, int)>(
        controller: stock,
        cellBuilder: (_, item, column) =>
            Text(column == 'item' ? item.$1 : '${item.$2}'),
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = LacquerTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      LacquerDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      LacquerDataColumn(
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
      child: LacquerDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
