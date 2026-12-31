# Avatar group: `BrutalAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`BrutalAvatar`](avatar.md) for one person.
- [`BrutalListTile`](list-row.md) when people need the names.

## How it is made

`BrutalAvatarGroup(…)`

- `required List<BrutalAvatar> avatars`: The avatars.
- `int max = 4`: How many are shown.
- `double size = 40`: The width and height of each.

Has to be true: `max > 0`.

Used with it: [`BrutalAvatar`](avatar.md), [`BrutalButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalAvatarGroup(
            max: 2,
            avatars: [for (final name in names) BrutalAvatar(name: name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
