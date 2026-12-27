# Data table in Claymorphism

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/clay.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/clay.md) for items people open one by one.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Sort the stock list

```dart
import 'package:clay_ui/clay_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = ClayTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      ClayDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      ClayDataColumn(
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
      child: ClayDataTable<(String, int)>(
        controller: stock,
        cell: (item, column) => column == 'item' ? item.$1 : '${item.$2}',
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: SortStock()),
  ),
);
```

## Parameters

- `controller`: The rows and their state.
- `cell`: A cell's text: the row and the column's id.
- `selectable`: Whether rows can be chosen.
- `onActivate`: A row opened (Enter, or a double tap).
- `emptyText`: What it says when no row matches.
- `style`: This table's own style, over ClayThemeData.dataTableStyle: `backgroundColor` the card, a chosen row's dent under `selected`.

API: [ClayDataTable](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the sortable headers and use Enter or Space. Try the row and paging controls in the order the look supplies.
- **Screen readers.** Read the header’s sort state, then follow the first item and its quantity. Compare the announced row state before and after selection.
- **Direction and type.** RTL changes where each column starts. Try sorting at phone width and 200% to check how headers and values fit.
