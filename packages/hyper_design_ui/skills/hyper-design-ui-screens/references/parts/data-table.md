# Data table: `HyperDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`HyperTable`](table.md) for figures people only read.
- [`HyperListTile`](list-row.md) for items people open one by one.

## How it is made

`HyperDataTable<R>(…)`

- `required HyperDataTableController<R> controller`: The rows and the columns.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds a cell.
- `bool selectable = true`: Whether rows can be chosen, with a checkbox before each.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or when it is pressed if rows can't be chosen.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what is shown below a row when it is opened with the arrow at its start; null for a row without that.
- `int Function(RawDataColumn<R>)? flexOf`: The share of the width a column gets; null gives each 1.
- `String? selectAllLabel`: The name for a screen reader of the checkbox that chooses all rows of the page; null is "Select all" in the app's language.

Used with it: [`HyperPagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = HyperDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      HyperDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      HyperDataColumn(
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
          HyperDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => HyperPagination(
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
import 'package:hyper_design_ui/hyper_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = HyperDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      HyperDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      HyperDataColumn(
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
      child: HyperDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
