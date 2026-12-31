# Avatar group: `WeAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`WeAvatar`](avatar.md) for one person.
- [`WeListTile`](list-row.md) when people need the names.

## How it is made

`WeAvatarGroup(…)`

- `required List<Widget> children`: The avatars.
- `int? max`: The most that are shown.
- `double size = 36`: The width and height of an avatar.
- `double? overlap`: How much of each avatar is under the one before it.
- `String? semanticLabel`: Who they are, for a screen reader; when null, it reads the name of each.

Has to be true: `max == null || max > 0`; `overlap == null || overlap >= 0 && overlap < size`.

Used with it: [`WeAvatar`](avatar.md), [`WeButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                WeAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
