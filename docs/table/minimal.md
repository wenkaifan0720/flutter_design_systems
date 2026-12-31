# Table in Minimal

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/minimal.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/minimal.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md) for items with one or two facts.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Compare costs

```dart
import 'package:minimal_ui/minimal_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MinimalTable(
            columns: const [
              MinimalColumn('Item'),
              MinimalColumn('Cost', numeric: true),
            ],
            rows: [
              MinimalTableRow([
                const MinimalCell('Paper'),
                MinimalCell(doubleOrder ? '£8' : '£4'),
              ]),
              MinimalTableRow([
                const MinimalCell('Ink'),
                MinimalCell(doubleOrder ? '£14' : '£7'),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `rows`: The rows.
- `onRowPressed`: Called with the index of the row that is pressed; null for rows that can't be pressed.
- `sortColumn`: The index of the column the rows are sorted by, which gets an arrow.
- `sortAscending`: Whether they are sorted from low to high.
- `onSort`: Called with the index of the column whose label is pressed, and whether to sort from low to high; null for a table that can't be sorted.
- `emptyLabel`: Shown when there are no rows; `MinimalLocalizations.noRows` when null.
- `minWidth`: The least width of the table; where there is less room it scrolls sideways.

API: [MinimalTable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
