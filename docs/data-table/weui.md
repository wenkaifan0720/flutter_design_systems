# Data table in WeUI

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/weui.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/weui.md) for items people open one by one.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Sort the stock list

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

void main() => runApp(
  const WeApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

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

void main() => runApp(
  const WeApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: The rows, the columns and the table's view of them.
- `cellBuilder`: What stands in a cell.
- `selectable`: Whether rows can be chosen, with a box before each.
- `onActivate`: Called with a row that is opened: by Enter, or a double tap.
- `flexOf`: A column's share of the width; 1 for each when null.
- `selectAllLabel`: What a screen reader calls the box that chooses the page's rows; the localized "Select all" when null.
- `detailBuilder`: What is inside a row; null for a row with nothing inside. The arrow at the row's start, or the right and left arrow keys, open it below the row. The `controller` knows which rows are open.

API: [WeDataTable](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column stands at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
