# Data table

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for items people open one by one.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cupertino.md).

## Sort the stock list

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = AntDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      AntDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      AntDataColumn(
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
          AntDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => AntPagination(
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
  const AntApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = AntDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      AntDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
      AntDataColumn(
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
      child: AntDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: The rows and the columns.
- `cellBuilder`: Builds a cell.
- `selectable`: Whether rows can be selected.
- `onActivate`: Called with a row on Enter, or when it is pressed if rows can't be selected.
- `detailBuilder`: Builds what a row shows below it when it is open; null for a row that can't be opened.
- `flexOf`: The share of the width of a column; the same for all when null.
- `bordered`: Whether there are lines between the columns and a border around the table.
- `size`: The size of the cells.
- `selectAllLabel`: The name of the checkbox for all rows, for a screen reader; "Select all" in the app's language when null.

API: [AntDataTable](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
