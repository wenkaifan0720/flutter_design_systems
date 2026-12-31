# List row: `ApplianceListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`AppliancePanel`](card.md) for an item with more content and actions of its own.
- [`ApplianceListGroup`](grouped-list.md) for rows that belong under one name.
- [`ApplianceTable`](table.md) for comparing several facts of each item.

## How it is made

`ApplianceListTile(…)`

- `required Widget title`: The title: a `Text` or any widget.
- `Widget? subtitle`: A second line under the title.
- `Widget? leading`: A widget at the start: an icon or an `ApplianceAvatar`.
- `Widget? trailing`: A widget at the end: a `Text` for a value, an `ApplianceTag`, or a control, as an `ApplianceSwitch`.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that can't be pressed.
- `bool selected = false`: Whether the row is the current one, which stays down.
- `bool? showChevron`: Whether an arrow shows at the end; null shows it when the row has an `onTap` and no `trailing`.
- `bool isDestructiveAction = false`: Whether the action destroys something; the row is then in the danger colour.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader, in place of the text.
- `FocusNode? focusNode`: The focus node; null creates one.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

```dart
import 'package:appliance_ui/appliance_ui.dart';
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
                    builder: (context, row) => ApplianceListTile(
                      title: Text(name),
                      selected: row.selected,
                      onTap: row.press,
                      focusNode: row.focusNode,
                      showChevron: false,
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
