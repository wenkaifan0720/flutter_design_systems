# Data table in Minimal

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/minimal.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/minimal.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md) for items people open one by one.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Sort the stock list

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SortStock extends StatelessWidget {
  const SortStock({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: MinimalDataTable<(String, int)>(
        rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
        rowKey: (item) => item.$1,
        pageSize: 2,
        columns: [
          MinimalDataColumn('Item', value: (item) => item.$1, sortable: true),
          MinimalDataColumn(
            'Units',
            value: (item) => '${item.$2}',
            sortKey: (item) => item.$2,
            numeric: true,
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

```dart
import 'package:minimal_ui/minimal_ui.dart';

class OpenOrder extends StatelessWidget {
  const OpenOrder({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: MinimalDataTable<(String, int, String)>(
        rows: const [
          ('A-104', 48, 'Two field guides and a tote bag'),
          ('A-105', 12, 'One set of postcards'),
          ('A-106', 30, 'Three notebooks'),
        ],
        rowKey: (order) => order.$1,
        selectable: false,
        columns: [
          MinimalDataColumn(
            'Order',
            value: (order) => order.$1,
            sortable: true,
          ),
          MinimalDataColumn(
            'Total',
            value: (order) => '\$${order.$2}',
            sortKey: (order) => order.$2,
            numeric: true,
          ),
        ],
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `rows`: All rows, in the order they have when nothing is sorted.
- `columns`: The columns.
- `rowKey`: What tells the rows apart when `rows` changes, such as an id; null uses the row itself.
- `pageSize`: How many rows a page has; null shows all rows.
- `query`: The text the rows are filtered by; empty shows all rows.
- `filter`: Whether a row matches `query`; null looks for it in the text of every column.
- `selectable`: Whether rows can be selected.
- `onSelectionChanged`: Called with the selected rows when they change, also because one of them is no longer in `rows`.
- `onRowActivated`: Called with the row on Enter, or on a press when it isn't `selectable`.
- `detailBuilder`: Builds what opens below a row with the arrow at its start; return null for a row that doesn't open.

API: [MinimalDataTable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
