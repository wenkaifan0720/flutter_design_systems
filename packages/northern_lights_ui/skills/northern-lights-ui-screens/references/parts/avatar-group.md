# Avatar group: `AuroraAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`AuroraAvatar`](avatar.md) for one person.
- [`AuroraListTile`](list-row.md) when people need the names.

## How it is made

`AuroraAvatarGroup(…)`

- `required List<Widget> children`: The pictures, each `size` wide.
- `int? max`: How many are shown; a last one says how many more there are.
- `double size = 36`: The width of each.
- `double? overlap`: How much of each is covered by the one before it; null is a seventh of `size`.
- `String? semanticLabel`: The name for a screen reader; null reads each of them.

Has to be true: `max == null || max > 0`; `overlap == null || overlap >= 0 && overlap < size`.

Used with it: [`AuroraAvatar`](avatar.md), [`AuroraButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                AuroraAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
