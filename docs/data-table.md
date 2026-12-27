# Data table

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for items people open one by one.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cupertino.md).

## Sort the stock list

AppliancePagination uses one-based page numbers. The example connects it to the table controller’s zero-based page index.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = RawDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceDataTable<(String, int)>(
            controller: stock,
            cellText: (item, column) =>
                column.id == 'item' ? item.$1 : '${item.$2}',
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => AppliancePagination(
              page: stock.page + 1,
              pageCount: stock.pageCount,
              onChanged: (page) => stock.goToPage(page - 1),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

AppliancePagination uses one-based page numbers. The example connects it to the table controller’s zero-based page index.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: SingleChildScrollView(
      child: ApplianceDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellText: (order, column) => cell(order, column.id),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `controller`: Holds the rows, columns, sorting, selection and current page.
- `cellText`: A cell's text.
- `selectable`: Whether rows are selected (a box at each row's start).
- `onActivate`: Opens a row (Enter, or a press when it does not select).
- `rowLabel`: A row's name for its box, for a screen reader.
- `style`: Its style, over ApplianceThemeData.tableStyle.
- `detailBuilder`: Builds what opens below a row.

API: [ApplianceDataTable](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the sortable headers and use Enter or Space. Try the row and paging controls in the order the look supplies.
- **Screen readers.** Read the header’s sort state, then follow the first item and its quantity. Compare the announced row state before and after selection.
- **Direction and type.** RTL changes where each column starts. Try sorting at phone width and 200% to check how headers and values fit.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in RTL. A screen reader hears whether a row is open.
