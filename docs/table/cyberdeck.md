# Table in Cyberpunk

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cyberdeck.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/cyberdeck.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md) for items with one or two facts.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Compare costs

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckTable(
            columns: const [Text('Item'), Text('Cost')],
            rows: [
              [Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The titles of the columns.
- `rows`: The rows, each with a cell for every column.
- `style`: Its style, over `CyberdeckThemeData.tableStyle` and `CyberdeckThemeData.cardStyle`.

API: [CyberdeckTable](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
