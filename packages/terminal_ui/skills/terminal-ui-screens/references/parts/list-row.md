# List row: `TermListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`TermPane`](card.md) for an item with more content and actions of its own.
- [`TermPane`](grouped-list.md) for rows that belong under one name.
- [`TermTable`](table.md) for comparing several facts of each item.

## How it is made

`TermListTile(…)`

- `Widget? leading`: What is at its start, such as a mark or a `TermAvatar`.
- `required Widget title`: The title.
- `Widget? subtitle`: The second text, beside or below the title.
- `Widget? trailing`: What is at its end, such as a time or a number.
- `VoidCallback? onTap`: Called when pressed; null makes the row only text.
- `bool selected = false`: Whether it is selected.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null reads the row's text.
- `int? titleCols`: The width in cells of `leading` and `title` where `subtitle` is beside them; null takes three fifths of the row.
- `bool? stacked`: Whether `subtitle` is always below `title`; null puts it there only in a row narrower than `besideCols`.
- `bool option = false`: Whether it is an option in a list that a field opens, which shows a mouse over it more clearly.
- `Widget? action`: A button after the end, such as one that opens a menu.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
    child: TermListTile(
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
import 'package:terminal_ui/terminal_ui.dart';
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
                    builder: (context, row) => TermListTile(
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
