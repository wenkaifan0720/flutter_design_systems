# Data table: `KeycapDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`KeycapTable`](table.md) for figures people only read.
- [`KeycapListTile`](list-row.md) for items people open one by one.

## How it is made

`KeycapDataTable<R>(…)`

- `required RawDataTableController<R> controller`: The rows and columns, with their sorting, selection and page.
- `required String Function(R, RawDataColumn<R>) cellText`: Returns the text of a cell.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds more content for a row, which an arrow at its start opens below it.
- `bool selectable = true`: Whether rows can be selected.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `String Function(R)? rowLabel`: Returns the name of a row, for a screen reader on its checkbox.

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

Used with it: [`KeycapPagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapDataTable<(String, int)>(
            controller: stock,
            cellText: (item, column) =>
                column.id == 'item' ? item.$1 : '${item.$2}',
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => KeycapPagination(
              page: stock.page + 1,
              pageCount: stock.pageCount,
              onPageChanged: (page) => stock.goToPage(page - 1),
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
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellText: (order, column) => cell(order, column.id),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
