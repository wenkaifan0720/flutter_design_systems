# Table: `GlassTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`GlassDescriptionList`](description-list.md) for the facts of one item.
- [`GlassListRow`](list-row.md) for items with one or two facts.

## How it is made

`GlassTable(…)`

- `required List<GlassTableColumn> columns`: The columns, left to right (right to left on a right-to-left page).
- `required List<GlassTableRow> rows`: The rows, in the order they show.
- `int? sortColumnIndex`: The column the rows are sorted by, which shows a chevron; none when null.
- `bool sortAscending = true`: Whether the rows go up (the chevron points up) or down.
- `Set<LocalKey>? selected`: The keys of the chosen rows; null where the rows say it themselves (`GlassTableRow.selected`).
- `ValueChanged<Set<LocalKey>>? onSelectionChanged`: Called with the keys of the rows chosen by a click or a key.
- `bool multipleSelection = false`: Whether several rows can be chosen.
- `GlassTableLayout layout = const GlassTableLayout()`: The widths and the order people gave the columns, and which they hid, as `onLayoutChanged` told them; none at first.
- `ValueChanged<GlassTableLayout>? onLayoutChanged`: Called with the new layout when someone has changed a column's width or place, or has hidden or shown one.
- `bool enabled = true`: Whether titles and rows take taps.
- `bool? background`: Whether it paints its page under the rows, white or black, dark grey with a Mac's sizes (`GlassDevice`).
- `ScrollController? controller`: Scrolls the rows from outside.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `sortColumnIndex == null || sortColumnIndex < columns.length`.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassTableColumn(…)`: A column of a `GlassTable`: its title in the header and what a tap on the title does.

- `String? id`: Its name in a `GlassTableLayout`, for a table with `GlassTable.onLayoutChanged`.
- `required Widget label`: The title, usually a `Text`; in the accent colour, semibold.
- `GlassTableSort? onSort`: Called when the title is tapped: with this column's index and true, or the other way round when the table is already sorted by it.
- `double? width`: The width it has at first.
- `double minWidth = 40`: The least and the greatest width.
- `double maxWidth = double.infinity`: See `minWidth`.
- `bool resizable = true`: Whether people can change its width, in a table with `GlassTable.onLayoutChanged`.
- `bool movable = true`: Whether people can move it, in a table with `GlassTable.onLayoutChanged`.
- `bool hideable = true`: Whether people can hide it, in a table with `GlassTable.onLayoutChanged`.
- `bool startsHidden = false`: Whether it is hidden until somebody shows it: people in the table's menu, or the app with the `withColumn` of the `GlassTable.layout`.

Has to be true: `minWidth >= 0 && minWidth <= maxWidth`.

`GlassTableRow(…)`: A row of a `GlassTable`: a cell for each column.

- `required List<Widget> cells`: One widget a column, usually `Text`s; the first in the ink, the others in grey, each on one line.
- `bool selected = false`: Whether the row is chosen: on an accent capsule, or grey where only the first column shows.
- `ValueChanged<bool>? onSelectChanged`: Called with the new state when the row is tapped, pressed with Enter or Space, or reached by an arrow key; null when it can't be chosen.
- `VoidCallback? onActivate`: Opens what the row stands for: called by Return and a double click, and by a click where the row can't be chosen.
- `Widget? detail`: What is inside the row, anything at all: it shows under it over the table's width while the row is `expanded`.
- `bool expanded = false`: Whether the row is open.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when the row's arrow is pressed, or the arrow key that opens or closes it, and in a row that can't be chosen when the row is; null when it doesn't open, and then it has no arrow.

Used with it: [`GlassButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  // On a phone the table shows its first column alone: the cost stands under
  // the name there.
  GlassTableRow row(String item, String cost, {required bool phone}) =>
      GlassTableRow(
        cells: [
          phone
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item),
                    Opacity(
                      opacity: .6,
                      child: Text(cost, style: const TextStyle(fontSize: 15)),
                    ),
                  ],
                )
              : Text(item),
          Text(cost),
        ],
      );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth < 600 &&
            GlassDevice.of(context) != GlassDevice.desktop;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassTable(
              columns: const [
                GlassTableColumn(label: Text('Item')),
                GlassTableColumn(label: Text('Cost')),
              ],
              rows: [
                row('Paper', doubleOrder ? '£8' : '£4', phone: phone),
                row('Ink', doubleOrder ? '£14' : '£7', phone: phone),
              ],
            ),
            const SizedBox(height: 12),
            GlassButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ],
        );
      },
    ),
  );
}
```
