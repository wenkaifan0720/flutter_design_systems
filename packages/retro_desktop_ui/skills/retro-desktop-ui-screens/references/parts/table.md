# Table: `RetroDesktopTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`RetroDesktopDataTable`](data-table.md) for rows people sort.
- [`RetroDesktopDescriptionList`](description-list.md) for the facts of one item.
- [`RetroDesktopListTile`](list-row.md) for items with one or two facts.

## How it is made

`RetroDesktopTable(…)`

- `required List<RetroDesktopTableColumn> columns`: The columns.
- `required List<List<String>> rows`: The text of the cells, a list for each row.
- `Widget Function(BuildContext, int, int)? cellBuilder`: Builds a widget for a cell.
- `List<String>? total`: The cells of the last row, such as a total.
- `(String, String)? due`: The amount to pay, larger and below the table: its label and the amount as text.

## Its pieces

`RetroDesktopTableColumn(label, …)`: A column of a `RetroDesktopTable`.

- `String label`: Its label.
- `double? width`: Its width; null takes a share of the space that is left, by `flex`.
- `double flex = 1`: Its share of the space that is left, for one without a `width`.
- `bool figures = false`: Whether its cells are in the font for numbers.
- `bool sorted = false`: Whether the rows are sorted by it.
- `bool end = false`: Whether its cells are aligned at the end, as for amounts.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopTable(
              columns: const [
                RetroDesktopTableColumn('Item'),
                RetroDesktopTableColumn('Cost', figures: true, end: true),
              ],
              rows: [
                ['Paper', doubleOrder ? '£8' : '£4'],
                ['Ink', doubleOrder ? '£14' : '£7'],
              ],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(doubleOrder ? 'One order' : 'Two orders'),
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
            ),
          ],
        ),
      ),
    ),
  );
}
```
