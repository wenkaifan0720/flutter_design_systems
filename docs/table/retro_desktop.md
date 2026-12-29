# Table in Retro Desktop

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/retro_desktop.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/retro_desktop.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) for items with one or two facts.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Compare costs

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `style`: The enclosing frame's shape, rim, fill and spacing over its component theme.
- `columns`: The columns displayed in order.
- `rows`: The rows displayed in order.
- `total`: The total value displayed after the items.
- `due`: Shows the formatted amount due below a double rule.

API: [RetroDesktopTable](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTable-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column stands at the reading start. With larger text its words wrap, or the table scrolls sideways.
