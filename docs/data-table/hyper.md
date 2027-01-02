# Data table in HyperOS

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/hyper.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hyper.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md) for items people open one by one.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Sort the stock list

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

void main() => runApp(
  const HyperApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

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

void main() => runApp(
  const HyperApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: The rows and the columns.
- `cellBuilder`: Builds a cell.
- `selectable`: Whether rows can be chosen, with a checkbox before each.
- `onActivate`: Called with a row on Enter, or when it is pressed if rows can't be chosen.
- `flexOf`: The share of the width a column gets; null gives each 1.
- `selectAllLabel`: The name for a screen reader of the checkbox that chooses all rows of the page; null is "Select all" in the app's language.
- `detailBuilder`: Builds what is shown below a row when it is opened with the arrow at its start; null for a row without that.
- `style`: Its style, over `HyperThemeData.dataTableStyle`: the background of the rows, their smallest height, the text and the space in the cells, and the mouse cursor.

API: [HyperDataTable](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
