# Data table in Liquid Glass

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [Data grid](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/liquid_glass.md) for thousands of rows, or for cells to copy into a spreadsheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/liquid_glass.md) for figures people only read.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for items people open one by one.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Sort the stock list

On a phone the table shows its first column alone, as a list without headings to press. The example puts the units below the name there, and a menu sorts the rows.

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

  GlassTable table({required bool phone}) => GlassTable(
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
          cells: [
            phone
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item),
                      Opacity(
                        opacity: .6,
                        child: Text(
                          '$units units',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ],
                  )
                : Text(item),
            Text('$units'),
          ],
        ),
    ],
  );

  // On a phone the table shows its first column alone, without titles: the
  // units stand under the name there, and a menu sorts the rows.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 600 ||
            GlassDevice.of(context) == GlassDevice.desktop) {
          return SizedBox(height: 220, child: table(phone: false));
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sort by'),
                  GlassMenuPicker<int>(
                    semanticLabel: 'Sort by',
                    value: column ?? 0,
                    options: const [0, 1],
                    labelOf: (index) => index == 0 ? 'Item' : 'Units',
                    onChanged: (index) => sort(index, true),
                  ),
                ],
              ),
            ),
            table(phone: true),
          ],
        );
      },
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

On a phone the table shows its first column alone, with the arrow at the end of the row. The example puts the total below the order there. Your code keeps which rows are open, with `expanded` and `onExpansionChanged`.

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

  // On a phone the table shows its first column alone: the total stands under
  // the order there.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620, maxHeight: 260),
    child: LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth < 600 &&
            GlassDevice.of(context) != GlassDevice.desktop;
        return GlassTable(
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
                cells: [
                  phone
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(id),
                            Opacity(
                              opacity: .6,
                              child: Text(
                                '\$$total',
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        )
                      : Text(id),
                  Text('\$$total'),
                ],
                detail: Text(items),
                expanded: open.contains(id),
                onExpansionChanged: (opens) =>
                    setState(() => opens ? open.add(id) : open.remove(id)),
              ),
          ],
        );
      },
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: OpenOrder()),
  ),
);
```

## Arrange the columns

With the keyboard on a heading, Alt (Option on a Mac) with the left or right arrow moves the column, and Shift with them makes it narrower or wider. Escape puts back what is held. Shift+F10 or the menu key opens the menu with the columns. Where there is no room for all columns the table scrolls sideways. On a phone it shows the first one alone, and there is nothing to arrange.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ArrangeColumns extends StatefulWidget {
  const ArrangeColumns({super.key});

  @override
  State<ArrangeColumns> createState() => _ArrangeColumnsState();
}

class _ArrangeColumnsState extends State<ArrangeColumns> {
  static const files = [
    ('Budget', '12 May', '48 KB', 'Sheet', 'Work'),
    ('Notes of the spring meeting', '3 May', '16 KB', 'Text', 'Work'),
    ('Floor plan', '28 April', '2.1 MB', 'Picture', 'Home'),
  ];

  // Keep it where your app keeps its settings: toJson writes it down.
  var layout = const GlassTableLayout();

  // On a phone the table shows its first column alone: the rest stands under
  // the name there.
  Widget name(String name, String about) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(name),
      Opacity(
        opacity: .6,
        child: Text(about, style: const TextStyle(fontSize: 15)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth < 600 && GlassDevice.of(context) == GlassDevice.mobile;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassTable(
              layout: layout,
              onLayoutChanged: (now) => setState(() => layout = now),
              columns: const [
                GlassTableColumn(
                  id: 'name',
                  label: Text('Name'),
                  minWidth: 120,
                  hideable: false,
                ),
                GlassTableColumn(
                  id: 'changed',
                  label: Text('Changed'),
                  width: 130,
                ),
                GlassTableColumn(id: 'size', label: Text('Size'), width: 100),
                GlassTableColumn(id: 'kind', label: Text('Kind'), width: 110),
                GlassTableColumn(
                  id: 'folder',
                  label: Text('Folder'),
                  width: 110,
                  startsHidden: true,
                ),
              ],
              rows: [
                for (final (file, changed, size, kind, folder) in files)
                  GlassTableRow(
                    cells: [
                      phone ? name(file, '$changed, $size') : Text(file),
                      Text(changed),
                      Text(size),
                      Text(kind),
                      Text(folder),
                    ],
                  ),
              ],
            ),
            if (!phone) ...[
              const SizedBox(height: 16),
              GlassButton(
                onPressed: layout == const GlassTableLayout()
                    ? null
                    : () => setState(() => layout = const GlassTableLayout()),
                child: const Text('Reset columns'),
              ),
            ],
          ],
        );
      },
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ArrangeColumns()),
  ),
);
```

## Parameters

- `columns`: The columns, left to right (right to left on a right-to-left page).
- `rows`: The rows, in the order they show.
- `sortColumnIndex`: The column the rows are sorted by, which shows a chevron; none when null.
- `sortAscending`: Whether the rows go up (the chevron points up) or down.
- `layout`: The widths and the order people gave the columns, and which they hid, as `onLayoutChanged` told them; none at first.
- `onLayoutChanged`: Called with the new layout when someone has changed a column's width or place, or has hidden or shown one.
- `enabled`: Whether titles and rows take taps.
- `background`: Whether it paints its page under the rows, white or black, dark grey with a Mac's sizes (`GlassDevice`).
- `GlassTableColumn`: A column of a `GlassTable`: its title in the header and what a tap on the title does.
- `GlassTableColumn.id`: Its name in a `GlassTableLayout`, for a table with `GlassTable.onLayoutChanged`.
- `GlassTableColumn.width`: The width it has at first.
- `GlassTableColumn.minWidth`: The least and the greatest width.
- `GlassTableColumn.resizable`: Whether people can change its width, in a table with `GlassTable.onLayoutChanged`.
- `GlassTableColumn.movable`: Whether people can move it, in a table with `GlassTable.onLayoutChanged`.
- `GlassTableColumn.hideable`: Whether people can hide it, in a table with `GlassTable.onLayoutChanged`.
- `GlassTableColumn.startsHidden`: Whether it is hidden until somebody shows it: people in the table's menu, or the app with the `withColumn` of the `GlassTable.layout`.
- `GlassTableRow`: A row of a `GlassTable`: a cell for each column.

API: [GlassTable](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTable-class.html)

## Shared behaviour

- **Keyboard and focus.** A heading that sorts is a Tab stop. The rows are one more: Up and Down go from row to row, Home and End to the ends, Space chooses a row, with Shift a run of rows, and Enter opens one.
- **Screen readers.** A heading is read with whether its column is sorted, and which way. A row is read with whether it is chosen.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. Rows grow with larger text.
- **Rows that open.** The right arrow key opens the focused row and the left one closes it, the other way round in right-to-left text. A screen reader hears whether a row is open.
