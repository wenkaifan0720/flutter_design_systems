# Avatar group in Art Deco

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/lacquer.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/lacquer.md) when people need the names.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Invite a reviewer

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerAvatarGroup(
            max: 2,
            avatars: [for (final name in names) LacquerAvatar(name: name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `avatars`: The avatars.
- `max`: How many are shown before the rest are counted.
- `size`: The width and height of an avatar.

API: [LacquerAvatarGroup](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
