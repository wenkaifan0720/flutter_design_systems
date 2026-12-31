# Data table: `SketchDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`SketchTable`](table.md) for figures people only read.
- [`SketchListTile`](list-row.md) for items people open one by one.

## How it is made

`SketchDataTable<R>(…)`

- `required SketchTableController<R> controller`: The rows and columns, with their sorting, selection and page.
- `required String Function(R, String) cell`: The text of a cell, by its row and the id of its column.
- `bool selectable = true`: Whether rows can be chosen.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or on a press when rows aren't `selectable`.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what shows below a row when it is open; null for a row that can't be opened.
- `String? emptyText`: The text of an empty table; null says "No results" in the user's language.
- `Widget Function(BuildContext, R, String)? cellBuilder`: Builds the content of a cell in place of the text from `cell`.

## Its pieces

`SketchDataColumn<R>(…)`: A column of a `SketchDataTable`.

- `required String id`: The name of the column for the controller, such as in `RawDataTableController.sortBy`.
- `required String label`: The heading.
- `Comparable<Object?> Function(R)? sortKey`: The value of a row to sort by; null for a column that can't be sorted.
- `bool numeric = false`: Whether it holds numbers, for you to align them at the end.
- `int flex = 1`: Its share of the width.

`SketchTableController<R>(…)`: The rows of a `SketchDataTable`, with their sorting, filter, selection and page.

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<SketchDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: What tells a row from the others; null takes the row itself.
- `int? pageSize`: The number of rows on a page; null for all rows on one page.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = SketchTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      SketchDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      SketchDataColumn(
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
      child: SketchDataTable<(String, int)>(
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
import 'package:sketch_ui/sketch_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = SketchTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      SketchDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      SketchDataColumn(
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
      child: SketchDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: cell,
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
