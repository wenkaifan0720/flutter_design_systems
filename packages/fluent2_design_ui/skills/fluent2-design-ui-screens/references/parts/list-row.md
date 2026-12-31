# List row: `Fluent2ListItem`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`Fluent2Card`](card.md) for an item with more content and actions of its own.
- [`Fluent2ListSection`](grouped-list.md) for rows that belong under one name.
- [`Fluent2Table`](table.md) for comparing several facts of each item.

## How it is made

`Fluent2ListItem(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A smaller line under the title.
- `Widget? leading`: Shown at the start, such as an avatar.
- `Widget? icon`: An icon at the start; not used with a `leading`.
- `Widget? value`: A short grey text at the end, before `trailing`, such as "12 MB".
- `Widget? trailing`: Shown at the end, such as a tag or a switch.
- `bool chevron = false`: Whether there is an arrow at the end, for a row that opens a page.
- `Widget? action`: A button at the end that is pressed on its own, such as one for a menu.
- `VoidCallback? onTap`: Called when the row is pressed; not used with `checked`.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool selected = false`: Whether it is the row whose content the page shows.
- `bool? checked`: Whether the row is checked; null shows no check box.
- `ValueChanged<bool>? onChanged`: Called with the new value of `checked` when the row is pressed; null disables a row that has one.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; when null, the title and the subtitle.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    child: Fluent2ListItem(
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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
                    builder: (context, row) => Fluent2ListItem(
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
