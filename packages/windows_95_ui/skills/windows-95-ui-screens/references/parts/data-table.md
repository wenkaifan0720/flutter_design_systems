# Data table: `Win95Table`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`Win95DataGrid`](data-grid.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [`Win95ListTile`](list-row.md) for items people open one by one.

## How it is made

With the constructors and parameters on the page [Table](table.md): it is the same component.

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  static const pageSize = 2;
  final stock = [('Ink', 12), ('Paper', 4), ('Pens', 8)];
  Set<(String, int)> selected = const {};
  int column = 0, page = 0;
  bool ascending = true;

  void sort(int by) => setState(() {
    ascending = by != column || !ascending;
    column = by;
    stock.sort((a, b) {
      final order = by == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return ascending ? order : -order;
    });
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Win95Table<(String, int)>(
            semanticLabel: 'Stock',
            columns: [
              Win95TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 200,
              ),
              Win95TableColumn(
                label: 'Units',
                textOf: (item) => '${item.$2}',
                numeric: true,
              ),
            ],
            rows: stock.skip(page * pageSize).take(pageSize).toList(),
            selected: selected,
            onSelected: (items) => setState(() => selected = items),
            multiple: true,
            sortColumnIndex: column,
            sortAscending: ascending,
            onSort: sort,
          ),
          Win95Pagination(
            page: page,
            pageCount: (stock.length / pageSize).ceil(),
            onChanged: (next) => setState(() => page = next),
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
import 'package:windows_95_ui/windows_95_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  static const orders = [
    (name: 'A-104', total: 48),
    (name: 'A-105', total: 12),
    (name: 'A-106', total: 30),
  ];
  static const contents = {
    'A-104': ['Two field guides', 'A tote bag'],
    'A-105': ['One set of postcards'],
    'A-106': ['Three notebooks'],
  };

  // What is in an order has no total of its own.
  final rows = Win95TreeController<({String name, int? total})>(
    roots: orders,
    childrenOf: (row) => [
      if (row.total != null)
        for (final name in contents[row.name]!) (name: name, total: null),
    ],
  );
  int column = 0;
  bool ascending = true;

  void sort(int by) => setState(() {
    ascending = by != column || !ascending;
    column = by;
    final sorted = [...orders]
      ..sort((a, b) {
        final order = by == 0
            ? a.name.compareTo(b.name)
            : a.total.compareTo(b.total);
        return ascending ? order : -order;
      });
    rows.roots = sorted;
  });

  @override
  void dispose() {
    rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Win95Table<({String name, int? total})>.tree(
        semanticLabel: 'Orders',
        controller: rows,
        columns: [
          Win95TableColumn(
            label: 'Order',
            textOf: (row) => row.name,
            width: 180,
          ),
          Win95TableColumn(
            label: 'Total',
            textOf: (row) => row.total == null ? '' : '\$${row.total}',
            numeric: true,
          ),
        ],
        sortColumnIndex: column,
        sortAscending: ascending,
        onSort: sort,
      ),
    ),
  );
}
```
