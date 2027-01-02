# Avatar group: `MacOs9AvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`MacOs9Avatar`](avatar.md) for one person.
- [`MacOs9ListTile`](list-row.md) when people need the names.

## How it is made

`MacOs9AvatarGroup(…)`

- `required List<MacOs9Avatar> children`: The people, all of one `MacOs9Avatar.size`.
- `int? max`: How many of them are shown; a box after them says how many more there are.
- `String? semanticLabel`: What a screen reader says instead of one person after another.

Has to be true: `max == null || max > 0`.

Used with it: [`MacOs9Avatar`](avatar.md), [`MacOs9Button`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9AvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                MacOs9Avatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
