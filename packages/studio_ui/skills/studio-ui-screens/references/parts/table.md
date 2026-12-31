# Table: `StudioTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`StudioDataTable`](data-table.md) for rows people sort.
- [`StudioDescriptionList`](description-list.md) for the facts of one item.
- [`StudioListTile`](list-row.md) for items with one or two facts.

## How it is made

`StudioTable(…)`

- `required List<StudioTableColumn> columns`: The columns, in order.
- `required List<List<String>> rows`: The rows, each with a text for every column.

## Its pieces

`StudioTableColumn(label, …)`: A column of a `StudioTable`.

- `Widget label`: Its name, at the top.
- `bool numeric = false`: Whether it holds numbers, which then stand at the end and have equal width.
- `int flex = 1`: Its share of the width.

Used with it: [`StudioButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioTable(
            columns: const [
              StudioTableColumn(Text('Item')),
              StudioTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
