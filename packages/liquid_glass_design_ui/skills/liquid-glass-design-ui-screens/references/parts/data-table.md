# Data table: `GlassTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`GlassListRow`](list-row.md) for items people open one by one.

## How it is made

With the constructors and parameters on the page [Table](table.md): it is the same component.

## Sort the stock list

Sort by Units to put the smallest number first, then sort once more to turn the order round. Choose a row, or go to the next page for the last one.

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
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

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
```

## Arrange the columns

Drag the line after a heading to make its column wider or narrower, or click it twice to fit the column to its words. Drag a heading to move its column. With a finger, drag the grip after a heading, and hold a heading before you move it. To hide a column or show one, click the headings with the right button and choose it in the menu; on an iPad the three dots after the headings open it. Reset columns brings back the first layout.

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
```
