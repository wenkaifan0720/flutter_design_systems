# Table in WeUI

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/weui.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/weui.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/weui.md) for items with one or two facts.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Compare costs

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        children: [
          WeListGroup(
            children: [
              WeTable(
                semanticLabel: 'Costs',
                columns: const [
                  WeTableColumn(label: Text('Item')),
                  WeTableColumn(label: Text('Cost'), numeric: true),
                ],
                rows: [
                  [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
                  [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, in reading order.
- `rows`: The rows, from the top, each with a cell for every column.
- `semanticLabel`: What a screen reader calls it.

API: [WeTable](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
