# Data table in Retro Desktop

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/retro_desktop.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/retro_desktop.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) for items people open one by one.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Sort the stock list

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = RawDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    pageSize: 2,
    rowKey: (item) => item.$1,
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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopDataTable<(String, int)>(
          controller: stock,
          cellText: (item, column) =>
              column.id == 'item' ? item.$1 : '${item.$2}',
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopDataTable<(String, int, String)>(
          controller: orders,
          selectable: false,
          cellText: (order, column) => cell(order, column.id),
          detailBuilder: (context, order) => Text(order.$3),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: Holds the rows, the columns, the sorting, the page and what is selected.
- `cellText`: Returns the text of a cell.
- `selectable`: Whether each row has a checkbox.
- `onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `selectAllLabel`: The name of the checkbox for all rows of the page, for a screen reader; null takes one in the app's language.
- `selectLabel`: The name of a row's checkbox for a screen reader; null takes one in the app's language.
- `detailBuilder`: Builds what a row shows below it when it is opened; null for a row that can't be opened.

API: [RetroDesktopDataTable](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
