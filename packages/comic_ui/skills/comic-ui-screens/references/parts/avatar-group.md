# Avatar group: `ComicAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`ComicAvatar`](avatar.md) for one person.
- [`ComicListTile`](list-row.md) when people need the names.

## How it is made

`ComicAvatarGroup(members, …)`

- `List<ComicAvatarGroupMember> members`: The people, in order.
- `int max = 4`: How many are shown before the rest are counted.
- `double size = 36`: The width and height of an avatar, unless the style sets them.
- `String? semanticLabel`: The name for a screen reader, instead of those of the avatars.

Has to be true: `max >= 0`; `size > 0`.

## Its pieces

`ComicAvatarGroupMember(initials, …)`: A person in a `ComicAvatarGroup`.

- `String initials`: The initials.
- `ImageProvider<Object>? image`: The picture; null shows the initials.
- `String? name`: The person's name for a screen reader; `initials` when null.

Used with it: [`ComicButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicAvatarGroup(
            [
              const ComicAvatarGroupMember('AL', name: 'Ana Lee'),
              const ComicAvatarGroupMember('JR', name: 'Jo Ray'),
              if (invited) const ComicAvatarGroupMember('KY', name: 'Kim Yu'),
            ],
            max: 2,
            semanticLabel: 'Reviewers',
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
