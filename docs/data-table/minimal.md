# Data table in Minimal

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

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

- `rows`: Every row, unsorted.
- `columns`: The columns, in order.
- `rowKey`: Tells rows apart when rows is replaced (the row itself unstated).
- `pageSize`: Limits the number of rows on each page.
- `query`: Supplies the text used to filter rows.
- `filter`: Decides whether a row matches the current query.
- `selectable`: Whether rows can be selected.
- `onSelectionChanged`: Called with the selected rows as the selection changes.
- `onRowActivated`: A row's Enter, or its press when the table does not select.
- `detailBuilder`: Builds what opens below a row.

API: [MinimalDataTable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column stands at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
