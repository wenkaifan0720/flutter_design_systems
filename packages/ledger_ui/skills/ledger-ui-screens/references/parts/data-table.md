# Data table: `LedgerDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`LedgerRegister`](table.md) for figures people only read.
- [`LedgerRow`](list-row.md) for items people open one by one.

## How it is made

`LedgerDataTable<R>(…)`

- `required RawDataTableController<R> controller`: Holds the rows, the columns, the order and the selection.
- `required String Function(R, RawDataColumn<R>) cellText`: The text of a cell.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row; null for a row that doesn't open.
- `bool selectable = true`: Whether rows can be selected; pressing a row then selects it.
- `ValueChanged<R>? onActivate`: Called when a row is pressed, or on Enter if rows can be selected.

Used with it: [`LedgerPagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = RawDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      RawDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      RawDataColumn(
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
          LedgerDataTable<(String, int)>(
            controller: stock,
            cellText: (item, column) =>
                column.id == 'item' ? item.$1 : '${item.$2}',
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => LedgerPagination(
              page: stock.page + 1,
              pageCount: stock.pageCount,
              onChanged: (page) => stock.goToPage(page - 1),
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
import 'package:ledger_ui/ledger_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = RawDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      RawDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
      RawDataColumn(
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
      child: LedgerDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellText: (order, column) => cell(order, column.id),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
