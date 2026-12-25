# Data table in Polariscope

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/polariscope.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/polariscope.md) for items people open one by one.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Sort the stock list

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = PolariscopeDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      PolariscopeDataColumn(
        id: 'item',
        label: 'Item',
        sortKey: (item) => item.$1,
      ),
      PolariscopeDataColumn(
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
          PolariscopeDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => PolariscopePagination(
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
  const PolariscopeApp(
    home: Center(child: SortStock()),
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

API: [PolariscopeDataTable](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the sortable headers and use Enter or Space. Try the row and paging controls in the order the look supplies.
- **Screen readers.** Read the header’s sort state, then follow the first item and its quantity. Compare the announced row state before and after selection.
- **Direction and type.** RTL changes where each column starts. Try sorting at phone width and 200% to check how headers and values fit.
