# Avatar group in Hologram

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/hologram.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md) when people need the names.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Invite a reviewer

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramAvatarGroup(
            max: 2,
            children: [
              for (final name in names)
                HologramAvatar(
                  initials: name.split(' ').map((w) => w[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const HologramApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The avatars, each `size` wide.
- `max`: The most avatars to show; null shows all.
- `overlap`: How far they overlap.
- `size`: The width of each avatar.
- `semanticLabel`: The name of the group for a screen reader; null reads each avatar.

API: [HologramAvatarGroup](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
