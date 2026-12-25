# Avatar group in Comic

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/comic.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/comic.md) when people need the names.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Invite a reviewer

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

void main() => runApp(
  const ComicApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `members`: People in reading order.
- `max`: Maximum visible avatars before the remaining count.
- `size`: Preferred frame size. Custom marks and the avatar theme may enlarge it.
- `semanticLabel`: Overrides the joined names or initials.

API: [ComicAvatarGroup](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
