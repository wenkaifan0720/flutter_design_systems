# Table in Liquid Glass

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/liquid_glass.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/liquid_glass.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for items with one or two facts.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Compare costs

On a phone the table shows its first column alone, as a list without headings. The example puts the cost below the name there.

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

void main() => runApp(
  const GlassApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, left to right (right to left on a right-to-left page).
- `rows`: The rows, in the order they show.
- `sortColumnIndex`: The column the rows are sorted by, which shows a chevron; none when null.
- `sortAscending`: Whether the rows go up (the chevron points up) or down.
- `background`: Whether it paints its page under the rows, white or black, dark grey with a Mac's sizes (`GlassDevice`).
- `GlassTableColumn`: A column of a `GlassTable`: its title in the header and what a tap on the title does.
- `GlassTableRow`: A row of a `GlassTable`: a cell for each column.

API: [GlassTable](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column is at the reading start. With larger text its words wrap, or the table scrolls sideways.
