# Data table in Windows 95

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/windows_95.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/windows_95.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/windows_95.md) for items people open one by one.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Sort the stock list

`Win95Table.tree` has rows that open. Both sort with a press on a column's name.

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

void main() => runApp(
  const Win95App(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

`Win95Table.tree` has rows that open. Both sort with a press on a column's name.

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

void main() => runApp(
  const Win95App(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `columns`: The columns, from the start to the end.
- `rows`: The rows, from top to bottom; none in a tree, which has them in its `controller`.
- `selected`: The chosen rows, outside a tree.
- `onSelected`: Called with the chosen rows; null when none can be chosen, except in a tree.
- `multiple`: Whether several can be chosen, with Ctrl or Shift and a click.
- `onActivate`: Called for a row with a double click or Enter.
- `sortColumnIndex`: The index of the column that the rows are sorted by, which has an arrow after its name; null for none.
- `sortAscending`: Whether they go up in that column.
- `onSort`: Called with the index of a column whose name is pressed, to sort the rows by it, or the other way round when they are sorted by it already; null when the names can't be pressed.
- `iconOf`: An icon before the first text of a row, 16 pixels wide and high; null for none.
- `isBold`: Whether a row has bold letters, such as the one in work; null for none.
- `isChecked`: Whether the checkbox at the start of a row is checked; null when the rows have none.
- `onChecked`: Called with the new value of a row's checkbox, by a press on it or Space.
- `flatCheckboxes`: Whether the checkboxes have one line round them in place of a sunk edge, which is quieter in a long list.
- `semanticLabel`: The name for a screen reader.
- `controller`: The tree; null in a table without one.

API: [Win95Table](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Table-class.html)

## Parameters of Win95TableColumn

- `label`: The name at its top.
- `textOf`: The text of a row in this column.
- `width`: The width at first, in pixels; larger text makes it as much wider.
- `numeric`: Whether it has numbers, which stand at the end of the column.

API: [Win95TableColumn](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TableColumn-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
