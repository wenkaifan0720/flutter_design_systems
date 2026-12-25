# Avatar group: `FrostedAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`FrostedAvatar`](avatar.md) for one person.
- [`FrostedListTile`](list-row.md) when people need the names.

## How it is made

`FrostedAvatarGroup(names, …)`

- `List<String> names`: The people in display order.
- `double size = FrostedChromeMetrics.avatarStack`: Each circle's outer size, its ring of background included.
- `int max = 4`: The maximum number of people shown before the overflow count.
- `int? total`: The total number of people represented by the group.

Used with it: [`FrostedButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the look fits a third reviewer, then remove Kim.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedAvatarGroup(names, max: 2),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
