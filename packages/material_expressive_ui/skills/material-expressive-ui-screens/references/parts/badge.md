# Count badge: `ExpressiveBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`ExpressiveTag`](tag.md) for a word.
- [`ExpressiveStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`ExpressiveBadge(…)`

- `Widget? label`: The label; null for a dot.
- `String? semanticLabel`: What a screen reader reads, such as "3 new messages"; when null, the label.
- `Widget? child`: What the badge is on; null shows the badge alone.

`ExpressiveBadge.count(…)`: A badge with the number `count`. Also takes `int count`, `int max = defaultMax`. Without `label`. Has to be true: `count >= 0`.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveBadge.count(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        ExpressiveOutlinedButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
