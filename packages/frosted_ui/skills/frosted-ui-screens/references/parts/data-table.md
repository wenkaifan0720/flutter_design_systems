# Data table: `FrostedDataTable`

Use a data table when readers need to work with the records they are comparing. Sorting a numeric column should order its values by size.

## How it is made

`FrostedDataTable<R>(…)`

- `required RawDataTableController<R> controller`: Holds the records, columns, sort order, selection and current page.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds a cell from its row and column.
- `bool selectable = true`: Allows readers to select rows.
- `ValueChanged<R>? onActivate`: Runs when the reader opens a row or node.
- `String? semanticLabel`: The label exposed to a screen reader.

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedDataTable<(String, int)>(
        controller: stock,
        cellBuilder: (context, item, column) =>
            Text(column.id == 'item' ? item.$1 : '${item.$2}'),
      ),
    ),
  );
}
```
