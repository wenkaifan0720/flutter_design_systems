# Count badge: `ComicBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`ComicTag`](tag.md) for a word.
- [`ComicStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`ComicBadge(count, …)`

- `int count`: The number.
- `String? semanticLabel`: What a screen reader reads; the count when null.

Has to be true: `count >= 0`.

Used with it: [`ComicButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        const SizedBox(height: 12),
        ComicBadge(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
