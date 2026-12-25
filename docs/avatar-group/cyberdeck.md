# Avatar group in Cyberdeck

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cyberdeck.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md) when people need the names.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Invite a reviewer

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckAvatarGroup(
            avatars: [
              for (final name in names.take(2))
                CyberdeckAvatar(
                  initials: name.split(' ').map((w) => w[0]).join(),
                  semanticLabel: name,
                ),
            ],
            overflowCount: names.length - 2,
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `avatars`: Visible avatars.
- `overflowCount`: Remaining count shown as `+N`.
- `size`: Diameter for the overflow tile.

API: [CyberdeckAvatarGroup](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
