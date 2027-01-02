# Data table in Mac OS 9

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/mac_os_9.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/mac_os_9.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/mac_os_9.md) for items people open one by one.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Sort the stock list

`MacOs9Table.tree` has rows that open. Both sort with a press on a header.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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

  void sort(int by, bool up) => setState(() {
    column = by;
    ascending = up;
    stock.sort((a, b) {
      final order = by == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return up ? order : -order;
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
          MacOs9Table<(String, int)>(
            semanticLabel: 'Stock',
            columns: [
              MacOs9TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 200,
              ),
              MacOs9TableColumn(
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
          MacOs9Pagination(
            page: page,
            pageCount: (stock.length / pageSize).ceil(),
            onChanged: (next) => setState(() => page = next),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

`MacOs9Table.tree` has rows that open. Both sort with a press on a header.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
  final rows = MacOs9TreeController<({String name, int? total})>(
    roots: orders,
    childrenOf: (row) => [
      if (row.total != null)
        for (final name in contents[row.name]!) (name: name, total: null),
    ],
  );
  int column = 0;
  bool ascending = true;

  void sort(int by, bool up) => setState(() {
    column = by;
    ascending = up;
    final sorted = [...orders]
      ..sort((a, b) {
        final order = by == 0
            ? a.name.compareTo(b.name)
            : a.total.compareTo(b.total);
        return up ? order : -order;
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
      child: MacOs9Table<({String name, int? total})>.tree(
        semanticLabel: 'Orders',
        controller: rows,
        columns: [
          MacOs9TableColumn(
            label: 'Order',
            textOf: (row) => row.name,
            width: 240,
          ),
          MacOs9TableColumn(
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

void main() => runApp(
  const MacOs9App(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `columns`: The columns, from the start to the end.
- `rows`: The rows, from top to bottom; null in a tree.
- `selected`: The chosen rows, outside a tree.
- `onSelected`: Called with the chosen rows, also when the only one is pressed once more; null when none can be chosen, except in a tree.
- `multiple`: Whether several can be chosen, with Shift or Command and a click; outside a Mac it is Ctrl.
- `onActivate`: Called for a row with a double click or Enter.
- `sortColumnIndex`: The index of the column that the rows are sorted by; null for none.
- `sortAscending`: Whether they go up in that column.
- `onSort`: Called to sort the rows by another column or the other way round; null when the head can't be pressed.
- `iconOf`: An icon before the first text of a row, 16 pixels wide and high; null for none.
- `isChecked`: Whether the checkbox at the start of a row is checked; null when the rows have none.
- `onChecked`: Called with the new value of a row's checkbox, by a press on it or Space.
- `hasFrame`: Whether there is a line round it.
- `semanticLabel`: The name for a screen reader.
- `controller`: The tree; null in a table without one.

API: [MacOs9Table](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Table-class.html)

## Parameters of MacOs9TableColumn

- `label`: The name at its top.
- `textOf`: The text of a row in this column.
- `width`: The width at first, in pixels; larger text makes it as much wider.
- `numeric`: Whether it has numbers, which stand at the end of the column.

API: [MacOs9TableColumn](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TableColumn-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
