# Avatar group in Material 3 Expressive

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material_expressive.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md) when people need the names.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Invite a reviewer

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveAvatarGroup(
            max: 2,
            members: [
              for (final name in names) ExpressiveAvatarGroupMember(name),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `members`: The members, in order; the first at the start.
- `total`: Sets the total number of people, including those without a visible avatar.
- `max`: How many avatars show before the count.
- `size`: The avatars' size.
- `semanticLabel`: What a screen reader says for the pile.
- `style`: Stateful visual overrides for every avatar and the remaining count.

API: [ExpressiveAvatarGroup](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
