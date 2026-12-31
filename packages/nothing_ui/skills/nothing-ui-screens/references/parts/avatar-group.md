# Avatar group: `NothingAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`NothingAvatar`](avatar.md) for one person.
- [`NothingListTile`](list-row.md) when people need the names.

## How it is made

`NothingAvatarGroup(…)`

- `required List<Widget> children`: The pictures, each `size` wide.
- `int? max`: How many are shown; a last one says how many more there are.
- `double size = 36`: The width of each.
- `double? overlap`: How much of each is covered by the one before it.
- `String? semanticLabel`: The name for a screen reader; null reads each of them.

Has to be true: `max == null || max > 0`; `overlap == null || overlap >= 0 && overlap < size`.

Used with it: [`NothingAvatar`](avatar.md), [`NothingButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});

  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;

  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NothingAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                NothingAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
