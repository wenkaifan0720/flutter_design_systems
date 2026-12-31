# Avatar group: `GlassAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`GlassAvatar`](avatar.md) for one person.
- [`GlassListRow`](list-row.md) when people need the names.

## How it is made

`GlassAvatarGroup(…)`

- `required List<Widget> children`: The avatars, usually `GlassAvatar`s, the first at the start.
- `int max = 5`: How many are shown before the rest are counted.
- `double size = 40`: How wide each circle is, in points.
- `String? semanticLabel`: The whole group as a screen reader says it ("Mira, Jon and 3 more"); each avatar, and "+3", when null.
- `Brightness? brightness`: Light or dark; null follows the platform.

Used with it: [`GlassAvatar`](avatar.md), [`GlassButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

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
```
