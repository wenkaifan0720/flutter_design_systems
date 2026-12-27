# Table in HyperOS

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/hyper.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hyper.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md) for items with one or two facts.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Compare costs

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperTable(
            semanticLabel: 'Costs',
            columns: const [
              HyperTableColumn(label: Text('Item')),
              HyperTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: HyperButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns. Each `HyperTableColumn` has a label.
- `rows`: The rows, with one widget for each column.
- `striped`: Whether every second row has a background of its own.
- `semanticLabel`: The name of the table, for a screen reader.
- `style`: The text style and the padding of the cells.

API: [HyperTable](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
