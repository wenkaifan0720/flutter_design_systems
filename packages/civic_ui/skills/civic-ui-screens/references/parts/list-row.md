# List row: `CivicListRow`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`CivicSummaryCard`](card.md) for an item with more content and actions of its own.
- [`CivicSummaryCard`](grouped-list.md) for rows that belong under one name.
- [`CivicTable`](table.md) for comparing several facts of each item.

## How it is made

`CivicListRow(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second line under the title.
- `Widget? leading`: Something before the title, such as an icon, an avatar or a checkbox.
- `Widget? trailing`: Something after the title, such as a `CivicTag`.
- `VoidCallback? onTap`: Called when pressed; null makes it no link.
- `bool opensInPlace = false`: Whether `onTap` opens something on this page, such as a dialog.
- `bool showRule = true`: Whether it has a line below it.
- `bool showChevron = true`: Whether a row with `onTap` has an arrow or `endIcon` at its end.
- `Widget? endIcon`: The icon at the end; an arrow when null.
- `bool selected = false`: Whether its page is open beside the list.
- `String? semanticLabel`: The name for a screen reader; all texts of the row when null.
- `String? semanticValue`: A value that a screen reader says after the name, such as "Current step".
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`CivicListGroup(…)`: A card with rows and lines between them.

- `required List<Widget> children`: The rows, usually `CivicListRow`s.
- `Widget? title`: The title above the card.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    child: CivicListRow(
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
import 'package:civic_ui/civic_ui.dart';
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: RawListSelection<String>(
            values: [...messages.keys],
            selected: {sender},
            onChanged: (chosen) => setState(() => sender = chosen.single),
            labelOf: (name) => name,
            child: CivicListGroup(
              children: [
                for (final name in messages.keys)
                  RawListSelectionItem<String>(
                    value: name,
                    builder: (context, row) => CivicListRow(
                      title: Text(name),
                      opensInPlace: true,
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
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: CivicSpacing.s16),
            child: Text(messages[sender]!),
          ),
        ),
      ],
    ),
  );
}
```
