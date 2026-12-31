# Table: `AuroraTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`AuroraDataTable`](data-table.md) for rows people sort.
- [`AuroraDescriptionList`](description-list.md) for the facts of one item.
- [`AuroraListTile`](list-row.md) for items with one or two facts.

## How it is made

`AuroraTable(…)`

- `required List<AuroraTableColumn> columns`: The columns in their order.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `bool striped = false`: Whether every second row has a grey background, in place of lines.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AuroraTableColumn(…)`: A column of an `AuroraTable`.

- `required Widget label`: The title.
- `bool numeric = false`: Whether it has numbers, which are aligned at the end.
- `double flex = 1`: Its share of the width that is left when each column has what its text needs.

Has to be true: `flex > 0`.

Used with it: [`AuroraButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraTable(
            semanticLabel: 'Costs',
            columns: const [
              AuroraTableColumn(label: Text('Item')),
              AuroraTableColumn(label: Text('Cost'), numeric: true),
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
            child: AuroraButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
