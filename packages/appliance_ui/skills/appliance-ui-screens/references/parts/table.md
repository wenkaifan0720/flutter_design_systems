# Table: `ApplianceTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`ApplianceDataTable`](data-table.md) for rows people sort.
- [`ApplianceDescriptionList`](description-list.md) for the facts of one item.
- [`ApplianceListTile`](list-row.md) for items with one or two facts.

## How it is made

`ApplianceTable(…)`

- `required List<ApplianceTableColumn> columns`: The columns, in order.
- `required List<List<String>> rows`: The rows, each with a text for every column.
- `Widget Function(BuildContext, int, int)? cellBuilder`: Builds the content of a cell in place of its text; null shows the text.

## Its pieces

`ApplianceTableColumn(label, …)`: A column of an `ApplianceTable`.

- `Widget label`: The heading: a `Text`, shown in capitals, or any widget.
- `bool numeric = false`: Whether it holds numbers, which stand at the end and line up.
- `int flex = 1`: Its share of the width.

Used with it: [`ApplianceButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceTable(
            columns: const [
              ApplianceTableColumn(Text('Item')),
              ApplianceTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
