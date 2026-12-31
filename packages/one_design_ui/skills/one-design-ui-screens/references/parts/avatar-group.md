# Avatar group: `OneAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`OneAvatar`](avatar.md) for one person.
- [`OneListTile`](list-row.md) when people need the names.

## How it is made

`OneAvatarGroup(…)`

- `required List<Widget> children`: The avatars, each `size` wide.
- `int? max`: How many are shown; a last one says how many more there are.
- `double size = 36`: The width of each.
- `double? overlap`: How much of each is covered by the one before it.
- `String? semanticLabel`: The name for a screen reader; null reads each of them.

Has to be true: `max == null || max > 0`; `overlap == null || overlap >= 0 && overlap < size`.

Used with it: [`OneAvatar`](avatar.md), [`OneButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                OneAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          OneButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
