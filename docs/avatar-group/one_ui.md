# Avatar group in One UI

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/one_ui.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/one_ui.md) when people need the names.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Invite a reviewer

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                OneAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          OneButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const OneApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The avatars.
- `max`: How many avatars show before a `+n`. Null shows them all.
- `size`: The diameter of each avatar.
- `overlap`: How far each avatar covers the next one.
- `semanticLabel`: What a screen reader says for the group, such as "4 people".

API: [OneAvatarGroup](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
