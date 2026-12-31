# Avatar group: `NeumorphicAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`NeumorphicAvatar`](avatar.md) for one person.
- [`NeumorphicListTile`](list-row.md) when people need the names.

## How it is made

`NeumorphicAvatarGroup(faces, …)`

- `List<NeumorphicFace> faces`: The people, in order.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int most = 4`: The most avatars that it shows.
- `int? total`: How many people there are, if that is more than in `faces`.
- `double size = 36`: The width and height of an avatar.
- `String? semanticLabel`: The name for a screen reader; null reads the names of the people.
- `VoidCallback? onPressed`: Called when it is pressed, such as to show all people; null for a group that can't be pressed.

Has to be true: `most >= 0`; `size > 0`.

## Its pieces

`NeumorphicFace(initials, …)`: A person in a `NeumorphicAvatarGroup`.

- `String initials`: The initials, shown without an image or if it can't be loaded.
- `String? name`: The name for a screen reader; null reads the initials.
- `ImageProvider<Object>? image`: The picture; null shows the initials.

Used with it: [`NeumorphicButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAvatarGroup(
            [
              const NeumorphicFace('AL', name: 'Ana Lee'),
              const NeumorphicFace('JR', name: 'Jo Ray'),
              if (invited) const NeumorphicFace('KY', name: 'Kim Yu'),
            ],
            most: 2,
            semanticLabel: 'Reviewers',
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
