# Count badge: `FrostedBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`FrostedTag`](tag.md) for a word.
- [`FrostedStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`FrostedBadge(count, …)`

- `int count`: The number; null for the dot.
- `Widget? child`: What it is on; null for a badge on its own.
- `String? label`: What a screen reader reads with the child; null reads the number.
- `int max = 99`: The highest number that is written.
- `bool isLabelVisible = true`: Whether it is shown.

Has to be true: `count >= 0`; `max > 0`.

`FrostedBadge.dot(…)`: A badge with a dot. Without `count`, `max`.

Used with it: [`FrostedButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedBadge(unread, label: '$unread unread messages'),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
