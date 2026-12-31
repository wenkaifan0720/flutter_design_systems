# List row: `WeListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`WeCard`](card.md) for an item with more content and actions of its own.
- [`WeListGroup`](grouped-list.md) for rows that belong under one name.
- [`WeTable`](table.md) for comparing several facts of each item.

## How it is made

`WeListTile(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: What is before the title, such as an icon or a picture.
- `Widget? trailing`: What is after the title.
- `VoidCallback? onTap`: Called when the row is pressed; null for one that can't be.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool showChevron = false`: Whether it has an arrow at its end, for a row that opens a page.
- `bool selected = false`: Whether it is selected.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`WeListTile.toggle(…)`: A row with a switch. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `trailing`, `onLongPress`, `showChevron`, `selected`, `enabled`.

Used with it: [`WeListGroup`](grouped-list.md).

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeListGroup(
      children: [
        WeListTile(
          title: const Text('Route change'),
          subtitle: Text(read ? 'Read' : 'Unread'),
          onTap: () => setState(() => read = !read),
        ),
      ],
    ),
  );
}
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

```dart
import 'package:ui_core/ui_core.dart';
import 'package:we_design_ui/we_design_ui.dart';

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
                    builder: (context, row) => WeListTile(
                      title: Text(name),
                      selected: row.selected,
                      onTap: row.press,
                      focusNode: row.focusNode,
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
