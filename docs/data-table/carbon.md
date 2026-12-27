# Data table in IBM Carbon

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/carbon.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md) for items people open one by one.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Sort the stock list

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = CarbonTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      CarbonDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      CarbonDataColumn(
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
      child: CarbonDataTable<(String, int)>(
        controller: stock,
        cell: (item, column) => column == 'item' ? item.$1 : '${item.$2}',
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: SortStock()),
  ),
);
```

## Parameters

- `controller`: Its rows and columns.
- `cell`: A cell's text for a row and a column's id.
- `selectable`: Whether rows can be chosen.
- `onActivate`: Called when a row is opened (Enter, a double press).
- `emptyText`: What it says with no rows; null: the app's "No results".
- `cellBuilder`: What a cell shows, in place of `cell`'s text, for a row and a column's id.
- `style`: Overrides, over `CarbonThemeData.dataTableStyle`: the overlay on a heading or a row under a pointer, a press or a choice (`RawStyle.overlayColor`), the cells' text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the sort arrow (`RawStyle.iconColor`, `RawStyle.iconSize`), the lines (`RawStyle.side`, else `RawStyle.sideColor`), each cell's padding (`RawStyle.padding`) and its size.

API: [CarbonDataTable](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the sortable headers and use Enter or Space. Try the row and paging controls in the order the look supplies.
- **Screen readers.** Read the header’s sort state, then follow the first item and its quantity. Compare the announced row state before and after selection.
- **Direction and type.** RTL changes where each column starts. Try sorting at phone width and 200% to check how headers and values fit.
