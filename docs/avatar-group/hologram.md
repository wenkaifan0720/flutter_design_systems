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

- `children`: The avatars.
- `max`: The most shown; the rest are counted.
- `overlap`: How far each overlaps the one before.
- `size`: Each avatar's diameter.
- `semanticLabel`: What a screen reader hears for the group; null reads each avatar.

API: [HologramAvatarGroup](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
