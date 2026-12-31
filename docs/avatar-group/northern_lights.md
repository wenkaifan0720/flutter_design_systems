# Avatar group in Northern Lights

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/northern_lights.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/northern_lights.md) when people need the names.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Invite a reviewer

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                AuroraAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The pictures, each `size` wide.
- `max`: How many are shown; a last one says how many more there are.
- `size`: The width of each.
- `overlap`: How much of each is covered by the one before it; null is a seventh of `size`.
- `semanticLabel`: The name for a screen reader; null reads each of them.

API: [AuroraAvatarGroup](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
