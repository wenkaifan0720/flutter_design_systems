# Count badge: `NothingBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`NothingTag`](tag.md) for a word.
- [`NothingStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`NothingBadge(…)`

- `String? label`: The number, as text; null shows a dot.
- `Widget? child`: What it is at the corner of; null shows the badge alone.
- `NothingTone tone = NothingTone.neutral`: What it means; it decides the colour.
- `bool active = false`: Whether it has the accent colour, for something new or something that is running.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.

a tone has a colour of its own.

## Its pieces

`NothingTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`NothingButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        NothingButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
