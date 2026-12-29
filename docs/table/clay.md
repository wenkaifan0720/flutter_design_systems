# Table in Claymorphism

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/clay.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/clay.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/clay.md) for items with one or two facts.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Compare costs

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayTable(
            columns: const [
              ClayTableColumn('Item'),
              ClayTableColumn('Cost', numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `rows`: The rows, a cell's text per column.
- `minColumnWidth`: The narrowest a column may be before the table scrolls.
- `style`: This table's own style, over ClayThemeData.tableStyle: `backgroundColor` the card.

API: [ClayTable](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
