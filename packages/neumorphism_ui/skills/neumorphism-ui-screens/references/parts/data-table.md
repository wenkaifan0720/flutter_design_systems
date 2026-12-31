# Data table: `NeumorphicDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`NeumorphicTable`](table.md) for figures people only read.
- [`NeumorphicListTile`](list-row.md) for items people open one by one.

## How it is made

`NeumorphicDataTable<R>(…)`

- `required RawDataTableController<R> controller`: The rows and columns, with their sorting, selection and page.
- `required String Function(R, RawDataColumn<R>) cell`: The text of a cell.
- `Widget Function(BuildContext, R, RawDataColumn<R>)? cellBuilder`: A widget for a cell, in place of the text from `cell`.
- `bool selectable = true`: Whether rows can be selected, with a checkbox in each.
- `ValueChanged<R>? onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `Widget? Function(BuildContext, R)? detailBuilder`: What shows below a row when it is open; null for a row that can't be opened.
- `String? semanticLabel`: The name for a screen reader.

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicDataTable<(String, int)>(
        controller: stock,
        semanticLabel: 'Stock',
        cell: (item, column) => column.id == 'item' ? item.$1 : '${item.$2}',
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: (order, column) => cell(order, column.id),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
