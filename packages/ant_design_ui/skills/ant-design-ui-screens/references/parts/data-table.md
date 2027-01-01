# Data table: `AntDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`AntDataGrid`](data-grid.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [`AntTable`](table.md) for figures people only read.
- [`AntListItem`](list-row.md) for items people open one by one.

## How it is made

`AntDataTable<R>(…)`

- `required AntDataTableController<R> controller`: The rows and the columns.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds a cell.
- `bool selectable = true`: Whether rows can be selected.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what a row shows below it when it is open; null for a row that can't be opened.
- `int Function(RawDataColumn<R>)? flexOf`: The share of the width of a column; the same for all when null.
- `AntSize? size`: The size of the cells.
- `bool bordered = false`: Whether there are lines between the columns and a border around the table.
- `String? selectAllLabel`: The name of the checkbox for all rows, for a screen reader; "Select all" in the app's language when null.

## Its pieces

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntPagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = AntDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      AntDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      AntDataColumn(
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => AntPagination(
              page: stock.page,
              pageCount: stock.pageCount,
              onChanged: stock.goToPage,
            ),
          ),
        ],
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = AntDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      AntDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
      AntDataColumn(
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
      child: AntDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
