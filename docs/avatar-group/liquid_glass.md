# Avatar group in Liquid Glass

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/liquid_glass.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) when people need the names.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Invite a reviewer

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassAvatarGroup(
            max: 2,
            children: [
              for (final name in names)
                GlassAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const GlassApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The avatars, usually `GlassAvatar`s, the first at the start.
- `max`: How many are shown before the rest are counted.
- `size`: How wide each circle is, in points.
- `semanticLabel`: The whole group as a screen reader says it ("Mira, Jon and 3 more"); each avatar, and "+3", when null.

API: [GlassAvatarGroup](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
