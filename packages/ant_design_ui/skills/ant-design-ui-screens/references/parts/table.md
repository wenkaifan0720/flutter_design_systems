# Table: `AntTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`AntDataTable`](data-table.md) for rows people sort.
- [`AntDescriptions`](description-list.md) for the facts of one item.
- [`AntListItem`](list-row.md) for items with one or two facts.

## How it is made

`AntTable(…)`

- `required List<AntTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows.
- `AntSize? size`: The size of the cells.
- `bool bordered = false`: Whether there are lines between the columns and around the table.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntSize`: `small`, `middle`, `large`

`AntTableColumn(…)`: A column of an `AntTable`.

- `required Widget title`: The title.
- `bool numeric = false`: Whether it has numbers, which are aligned at the end.
- `double? width`: The width; when null, it depends on the content.

Used with it: [`AntButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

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
```
