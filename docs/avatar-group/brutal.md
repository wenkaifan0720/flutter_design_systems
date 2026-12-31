# Avatar group in Brutalism

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/brutal.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/brutal.md) when people need the names.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Invite a reviewer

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

void main() => runApp(
  const BrutalApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `avatars`: The avatars.
- `max`: How many are shown.
- `size`: The width and height of each.
- `style`: The style of the square with the number, over `BrutalThemeData.avatarStyle`.

API: [BrutalAvatarGroup](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
