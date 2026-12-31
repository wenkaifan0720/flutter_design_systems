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

- `members`: The people, in order.
- `max`: How many are shown before the rest are counted.
- `size`: The width and height of an avatar, unless the style sets them.
- `semanticLabel`: The name for a screen reader, instead of those of the avatars.

API: [ComicAvatarGroup](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
