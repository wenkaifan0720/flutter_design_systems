# List row: `LedgerRow`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`LedgerSlip`](card.md) for an item with more content and actions of its own.
- [`LedgerSection`](grouped-list.md) for rows that belong under one name.
- [`LedgerRegister`](table.md) for comparing several facts of each item.

## How it is made

`LedgerRow(…)`

- `required Widget title`: The title.
- `Widget? leading`: What is at its start, usually a `LedgerGlyph` or a `LedgerMonogram`.
- `Widget? value`: The value at its end, usually a `LedgerAmount`.
- `Widget? subtitle`: The text below the title.
- `Widget? trailingSubtitle`: The text below the value.
- `bool subtitleMonospace = false`: Whether `subtitle` has the monospace font, as for the number of an account.
- `LedgerTone subtitleTone = LedgerTone.plain`: The colour of `subtitle`.
- `LedgerTone trailingSubtitleTone = LedgerTone.plain`: The colour of `trailingSubtitle`.
- `Widget? tag`: A tag after the title, usually a `LedgerTag`.
- `Widget? trailing`: What is after the value, such as a chevron.
- `VoidCallback? onTap`: Called when pressed; null makes it only text.
- `bool opensInPlace = false`: Whether `onTap` opens something over the page, such as a dialog.
- `bool selected = false`: Whether it is the selected row, such as the one whose page is open beside the list.
- `String? semanticLabel`: The name for a screen reader; null reads the row's text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`LedgerTone`: `plain`, `moneyIn`, `over`, `move`

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
    child: LedgerRow(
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
import 'package:ledger_ui/ledger_ui.dart';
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
                    builder: (context, row) => LedgerRow(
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
