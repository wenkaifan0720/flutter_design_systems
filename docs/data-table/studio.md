# Data table in Studio

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/studio.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/studio.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/studio.md) for items people open one by one.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Sort the stock list

```dart
import 'package:studio_ui/studio_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = StudioTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      StudioDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      StudioDataColumn(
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
      child: StudioDataTable<(String, int)>(
        controller: stock,
        cell: (item, column) => column == 'item' ? item.$1 : '${item.$2}',
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

```dart
import 'package:studio_ui/studio_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = StudioTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      StudioDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      StudioDataColumn(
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
      child: StudioDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: cell,
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: The rows and columns, with their sorting, selection and page.
- `cell`: The text of a cell.
- `selectable`: Whether rows can be selected.
- `onActivate`: Called with a row on Enter, or on a press when rows aren't `selectable`.
- `emptyText`: The text of an empty table; null uses `StudioLocalizations.dataTableEmptyLabel`, "Nothing to show".
- `style`: Its style, over `StudioComponentThemes.dataTable`.
- `detailBuilder`: Builds what a row shows when it is opened, over the whole width; null for a row with nothing more.

API: [StudioDataTable](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
