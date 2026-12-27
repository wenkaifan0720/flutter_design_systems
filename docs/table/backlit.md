# Table in Backlit

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/backlit.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/backlit.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/backlit.md) for items with one or two facts.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Compare costs

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitTable(
            semanticLabel: 'Costs',
            columns: const [
              BacklitTableColumn(label: Text('Item')),
              BacklitTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // In line with the rows' words.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: BacklitButton(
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
  const BacklitApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `rows`: The rows, a widget for each column.
- `striped`: Whether every other row is tinted.
- `semanticLabel`: What a screen reader calls the table.

API: [BacklitTable](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
