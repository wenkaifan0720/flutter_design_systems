# Data table in Material (Flutter)

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/material.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/material.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md) for items people open one by one.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Sort the stock list

```dart
import 'package:material_ui/material_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final source = _StockSource();
  int? sortColumn;
  bool ascending = true;

  void sort(int column, bool up) {
    setState(() {
      sortColumn = column;
      ascending = up;
    });
    source.sort(column, up);
  }

  @override
  void dispose() {
    source.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: PaginatedDataTable(
        rowsPerPage: 2,
        sortColumnIndex: sortColumn,
        sortAscending: ascending,
        columns: [
          DataColumn(label: const Text('Item'), onSort: sort),
          DataColumn(label: const Text('Units'), numeric: true, onSort: sort),
        ],
        source: source,
      ),
    ),
  );
}

class _StockSource extends DataTableSource {
  final rows = [('Ink', 12), ('Paper', 4), ('Pens', 8)];
  final selected = <String>{};

  void sort(int column, bool ascending) {
    rows.sort((a, b) {
      final order = column == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return ascending ? order : -order;
    });
    notifyListeners();
  }

  @override
  DataRow getRow(int index) {
    final (item, units) = rows[index];
    return DataRow.byIndex(
      index: index,
      selected: selected.contains(item),
      onSelectChanged: (on) {
        on == true ? selected.add(item) : selected.remove(item);
        notifyListeners();
      },
      cells: [DataCell(Text(item)), DataCell(Text('$units'))],
    );
  }

  @override
  int get rowCount => rows.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => selected.length;
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: SortStock())),
  ),
);
```

## Open a row

Material’s data table has no rows that open.

## Parameters

- `source`: A DataTableSource that builds the rows of each page and tracks the chosen ones.
- `columns`: The headings, as DataColumn labels; onSort makes a column sortable.
- `rowsPerPage`: The rows on each page.
- `sortColumnIndex`: The column the rows are sorted by.
- `sortAscending`: Whether that sort runs upward.
- `onPageChanged`: Called with the index of the first row on the new page.

API: [PaginatedDataTable](https://pub.dev/documentation/material_ui/latest/material_ui/PaginatedDataTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
