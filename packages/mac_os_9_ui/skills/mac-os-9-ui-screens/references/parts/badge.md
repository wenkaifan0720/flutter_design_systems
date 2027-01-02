# Count badge: `MacOs9Badge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`MacOs9Tag`](tag.md) for a word.
- [`MacOs9Stat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`MacOs9Badge(text, …)`

- `String text`: The number.
- `String? semanticLabel`: What a screen reader says in place of `text`.

Used with it: [`MacOs9Button`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 8),
        MacOs9Badge('$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        MacOs9Button(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
