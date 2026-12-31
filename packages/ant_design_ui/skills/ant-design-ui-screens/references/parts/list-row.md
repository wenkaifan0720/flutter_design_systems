# List row: `AntListItem`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`AntCard`](card.md) for an item with more content and actions of its own.
- [`AntList`](grouped-list.md) for rows that belong under one name.
- [`AntTable`](table.md) for comparing several facts of each item.

## How it is made

`AntListItem(…)`

- `required Widget title`: The title.
- `Widget? description`: A second line below the title.
- `Widget? leading`: What is before the text, such as an icon, a picture or a checkbox.
- `Widget? extra`: What is at the end, such as a short text, a switch or a button.
- `bool? arrow`: Whether it has an arrow at the end, for a row that opens a page.
- `VoidCallback? onPressed`: Called when pressed; null for a row that only shows something.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool isSelected = false`: Whether it is the item shown beside the list.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; the texts when null.
- `FocusNode? focusNode`: The focus node of a row that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});
  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: AntListItem(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core/ui_core.dart';

class ReadBeside extends StatefulWidget {
  const ReadBeside({super.key});
  @override
  State<ReadBeside> createState() => _ReadBesideState();
}

class _ReadBesideState extends State<ReadBeside> {
  static const messages = {
    'Ada': 'The route has changed.',
    'Ben': 'Lunch at one?',
    'Mia': 'The photos are ready.',
  };
  String sender = 'Ada';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: RawListSelection<String>(
            values: [...messages.keys],
            selected: {sender},
            onChanged: (chosen) => setState(() => sender = chosen.single),
            labelOf: (name) => name,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final name in messages.keys)
                  RawListSelectionItem<String>(
                    value: name,
                    builder: (context, row) => AntListItem(
                      title: Text(name),
                      isSelected: row.selected,
                      onPressed: row.press,
                      focusNode: row.focusNode,
                      arrow: false,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(child: Text(messages[sender]!)),
      ],
    ),
  );
}
```
