# Table in Ant Design

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/ant.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/ant.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ant.md) for items with one or two facts.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Compare costs

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntTable(
            semanticLabel: 'Costs',
            columns: const [
              AntTableColumn(title: Text('Item')),
              AntTableColumn(title: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `rows`: The rows, each with a cell for every column.
- `size`: How much room the cells leave; the most when null, and on a phone the middle one.
- `bordered`: Whether lines stand between the columns and round it all.
- `semanticLabel`: What a screen reader calls it.

API: [AntTable](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
