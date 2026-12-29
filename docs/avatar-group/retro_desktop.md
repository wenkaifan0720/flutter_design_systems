# Avatar group in Retro Desktop

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/retro_desktop.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) when people need the names.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Invite a reviewer

Retro Desktop places every supplied avatar side by side. Adding Kim shows a third avatar.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RetroDesktopAvatarGroup(
            children: [
              const RetroDesktopAvatar('AL', name: 'Ana Lee'),
              const RetroDesktopAvatar('JR', name: 'Jo Ray'),
              if (invited) const RetroDesktopAvatar('KY', name: 'Kim Yu'),
            ],
          ),
          const SizedBox(height: 12),
          Text(invited ? 'Ana Lee, Jo Ray, Kim Yu' : 'Ana Lee, Jo Ray'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The child widgets in reading order.
- `spacing`: Space between adjacent items in logical pixels.

API: [RetroDesktopAvatarGroup](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
