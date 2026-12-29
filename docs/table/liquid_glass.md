# Table in Liquid Glass

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/liquid_glass.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/liquid_glass.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for items with one or two facts.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Compare costs

On a phone the table shows its first column alone, as a list without titles. This example puts the cost under the name there.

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
        final phone = box.maxWidth < 600 && !GlassSizes.isDesktopOf(context);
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
- `background`: Whether it paints its page, white or black, under the rows.
- `GlassTableColumn`: A column’s title.
- `GlassTableRow`: A row’s cells, one a column.

API: [GlassTable](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
