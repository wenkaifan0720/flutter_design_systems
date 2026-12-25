# Count badge: `FrostedBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`FrostedTag`](tag.md) for a word.
- [`FrostedStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`FrostedBadge(count, …)`

- `int count`: The number displayed by the badge.
- `Widget? child`: Supplies the contents of the component.
- `String? label`: The label exposed to a screen reader.
- `int max = 99`: The largest count shown before a plus sign is used.
- `bool isLabelVisible = true`: Whether it shows at all.

`FrostedBadge.dot(…)`: The dot alone on `child`: something new, uncounted. Without `count`, `max`.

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
