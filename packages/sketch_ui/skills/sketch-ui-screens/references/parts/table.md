# Table: `SketchTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`SketchDataTable`](data-table.md) for rows people sort.
- [`SketchDescriptionList`](description-list.md) for the facts of one item.
- [`SketchListTile`](list-row.md) for items with one or two facts.

## How it is made

`SketchTable(…)`

- `required List<SketchTableColumn> columns`: The columns, in order.
- `required List<List<String>> rows`: The rows, each with a text for every column.
- `double minWidth = 320`: The smallest width of the table.
- `Widget Function(BuildContext, int, int)? cellBuilder`: Builds the content of a cell in place of its text; null shows the text.

## Its pieces

`SketchTableColumn(label, …)`: A column of a `SketchTable`.

- `String label`: Its heading.
- `int flex = 1`: Its share of the width.
- `bool numeric = false`: Whether it holds numbers, which are then at the end of the column.

Used with it: [`SketchButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchTable(
            columns: const [
              SketchTableColumn('Item'),
              SketchTableColumn('Cost', numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
