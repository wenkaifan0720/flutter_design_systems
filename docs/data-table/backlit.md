# Data table in Backlit

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/backlit.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/backlit.md) for items people open one by one.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Sort the stock list

```dart
import 'package:backlit_ui/backlit_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = BacklitDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      BacklitDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      BacklitDataColumn(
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
          BacklitDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 28),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => BacklitPagination(
              page: stock.page,
              count: stock.pageCount,
              onChanged: stock.goToPage,
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

```dart
import 'package:backlit_ui/backlit_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = BacklitDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      BacklitDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      BacklitDataColumn(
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
      child: BacklitDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: The rows, columns, sorting, page and choice.
- `cellBuilder`: A cell's content.
- `selectable`: Whether rows can be chosen.
- `onActivate`: Called when a row is opened (Enter, or a double tap).
- `flexOf`: A column's share of the width; 1 when null.
- `selectAllLabel`: What a screen reader calls the box that chooses the page.
- `detailBuilder`: Builds what opens below a row.

API: [BacklitDataTable](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the sortable headers and use Enter or Space. Try the row and paging controls in the order the look supplies.
- **Screen readers.** Read the header’s sort state, then follow the first item and its quantity. Compare the announced row state before and after selection.
- **Direction and type.** RTL changes where each column starts. Try sorting at phone width and 200% to check how headers and values fit.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in RTL. A screen reader hears whether a row is open.
