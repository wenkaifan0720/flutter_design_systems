# Data table in Liquid Glass

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/liquid_glass.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for items people open one by one.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Sort the stock list

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = [('Ink', 12), ('Paper', 4), ('Pens', 8)];
  int? column;
  bool ascending = true;
  String? chosen;

  void sort(int index, bool up) => setState(() {
    column = index;
    ascending = up;
    stock.sort((a, b) {
      final order = index == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return up ? order : -order;
    });
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620, maxHeight: 220),
    child: GlassTable(
      sortColumnIndex: column,
      sortAscending: ascending,
      columns: [
        GlassTableColumn(label: const Text('Item'), onSort: sort),
        GlassTableColumn(label: const Text('Units'), onSort: sort),
      ],
      rows: [
        for (final (item, units) in stock)
          GlassTableRow(
            key: ValueKey(item),
            selected: chosen == item,
            onSelectChanged: (on) => setState(() => chosen = on ? item : null),
            cells: [Text(item), Text('$units')],
          ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SortStock()),
  ),
);
```

## Open a row

On an iPhone the arrow stands at the end of the row. Your code keeps which rows are open, with `expanded` and `onExpansionChanged`.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});

  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = [
    ('A-104', 48, 'Two field guides and a tote bag'),
    ('A-105', 12, 'One set of postcards'),
    ('A-106', 30, 'Three notebooks'),
  ];
  final open = <String>{};
  int? column;
  bool ascending = true;

  void sort(int index, bool up) => setState(() {
    column = index;
    ascending = up;
    orders.sort((a, b) {
      final order = index == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return up ? order : -order;
    });
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620, maxHeight: 220),
    child: GlassTable(
      sortColumnIndex: column,
      sortAscending: ascending,
      columns: [
        GlassTableColumn(label: const Text('Order'), onSort: sort),
        GlassTableColumn(label: const Text('Total'), onSort: sort),
      ],
      rows: [
        for (final (id, total, items) in orders)
          GlassTableRow(
            key: ValueKey(id),
            cells: [Text(id), Text('\$$total')],
            detail: Text(items),
            expanded: open.contains(id),
            onExpansionChanged: (opens) =>
                setState(() => opens ? open.add(id) : open.remove(id)),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Parameters

- `columns`: The columns, left to right (right to left on a right-to-left page).
- `rows`: The rows, in the order they show.
- `sortColumnIndex`: The column the rows are sorted by, which shows a chevron; none when null.
- `sortAscending`: Whether the rows go up (the chevron points up) or down.
- `enabled`: Whether titles and rows take taps.
- `background`: Whether it paints its page, white or black, under the rows.
- `GlassTableColumn`: A column: its title and what a tap on the title sorts.
- `GlassTableRow`: A row: its cells, whether it is chosen, what choosing it does, and the `detail` that opens below it.

API: [GlassTable](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the sortable headers and use Enter or Space. Try the row and paging controls in the order the look supplies.
- **Screen readers.** Read the header’s sort state, then follow the first item and its quantity. Compare the announced row state before and after selection.
- **Direction and type.** RTL changes where each column starts. Try sorting at phone width and 200% to check how headers and values fit.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in RTL. A screen reader hears whether a row is open.
