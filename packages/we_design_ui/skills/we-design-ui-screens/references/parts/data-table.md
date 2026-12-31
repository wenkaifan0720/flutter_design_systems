# Data table: `WeDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`WeTable`](table.md) for figures people only read.
- [`WeListTile`](list-row.md) for items people open one by one.

## How it is made

`WeDataTable<R>(…)`

- `required WeDataTableController<R> controller`: The rows and columns, and what is sorted, shown and selected.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds a cell.
- `bool selectable = true`: Whether rows can be selected, with a checkbox in each.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds more about a row, which an arrow opens below it; null for a row without more.
- `int Function(RawDataColumn<R>)? flexOf`: The share of the width that a column gets; 1 for each when null.
- `String? selectAllLabel`: The name of the checkbox in the header for a screen reader; "Select all" in the app's language when null.

Used with it: [`WeListGroup`](grouped-list.md), [`WePagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = WeDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      WeDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      WeDataColumn(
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
          WeListGroup(
            children: [
              WeDataTable<(String, int)>(
                controller: stock,
                cellBuilder: (context, item, column) =>
                    Text(column.id == 'item' ? item.$1 : '${item.$2}'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => WePagination(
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
import 'package:we_design_ui/we_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = WeDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      WeDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
      WeDataColumn(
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
      child: WeListGroup(
        children: [
          WeDataTable<(String, int, String)>(
            controller: orders,
            selectable: false,
            cellBuilder: (context, order, column) =>
                Text(cell(order, column.id)),
            detailBuilder: (context, order) => Text(order.$3),
          ),
        ],
      ),
    ),
  );
}
```
