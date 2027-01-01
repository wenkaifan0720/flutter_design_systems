# Data table: `CarbonDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`CarbonDataGrid`](data-grid.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [`CarbonTable`](table.md) for figures people only read.
- [`CarbonListTile`](list-row.md) for items people open one by one.

## How it is made

`CarbonDataTable<R>(…)`

- `required CarbonTableController<R> controller`: Keeps the rows, the columns and what is selected.
- `required String Function(R, String) cell`: The text of a row in the column with the given id.
- `bool selectable = true`: Whether rows can be selected.
- `ValueChanged<R>? onActivate`: Called with the row on Enter, or on a press when it isn't `selectable`.
- `String? emptyText`: Shown when there are no rows; "No results" in the reader's language when null.
- `Widget Function(BuildContext, R, String)? cellBuilder`: Builds a cell in place of the text of `cell`.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row with the arrow at its start; return null for a row that doesn't open.

## Its pieces

`CarbonDataColumn<R>(…)`: A column of a `CarbonDataTable`.

- `required String id`: The name of the column for the controller, such as in `RawDataTableController.sortBy`.
- `required String label`: The heading.
- `Comparable<Object?> Function(R)? sortKey`: The value of a row to sort by; null for a column that can't be sorted.
- `bool numeric = false`: Whether it holds numbers, for you to align them at the end.
- `int flex = 1`: Its share of the width.

Used with it: [`CarbonTableController`](tables-and-forms.md).

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = CarbonTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      CarbonDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      CarbonDataColumn(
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
      child: CarbonDataTable<(String, int)>(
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
import 'package:carbon_ui/carbon_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = CarbonTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      CarbonDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      CarbonDataColumn(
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
      child: CarbonDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: cell,
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
