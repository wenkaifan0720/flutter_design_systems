# Data table in Hologram

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hologram.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md) for items people open one by one.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Sort the stock list

A sortable header is a key: Enter or Space sorts by it. The rows are one Tab stop: Up and Down move between them, Home and End go to the first and last.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  // Two rows a page: the table sets its page keys under the rows.
  final stock = HologramDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      HologramDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      HologramDataColumn(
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
      child: HologramDataTable<(String, int)>(
        controller: stock,
        cellBuilder: (context, item, column) =>
            Text(column.id == 'item' ? item.$1 : '${item.$2}'),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

A sortable header is a key: Enter or Space sorts by it. The rows are one Tab stop: Up and Down move between them, Home and End go to the first and last.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = HologramDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      HologramDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      HologramDataColumn(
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
      child: HologramDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: The model, a `HologramDataTableController`: rows, columns, sort, filter, page and selection. The caller makes it, keeps it and disposes it.
- `cellBuilder`: Builds the cell for a row and a column.
- `selectable`: Whether a press and Space select rows, each with a tick at its start.
- `onActivate`: Called with a row on its Enter, or on its press when the table does not select.
- `sortedHint`: What a screen reader hears after a sorted header's name.
- `style`: Overrides, over `HologramThemeData.dataTableStyle`, for each state: the rows' and the rules' light (`sideColor`), the cells' words (`foregroundColor`, `textStyle`), the corners (`borderRadius`) and the cells' padding (`padding`).
- `detailBuilder`: Builds what opens below a row.

API: [HologramDataTable](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column stands at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
