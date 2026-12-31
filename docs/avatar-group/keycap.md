# Avatar group in Keycap

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/keycap.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/keycap.md) when people need the names.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Invite a reviewer

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapAvatarGroup(names: names, max: 2),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `max`: How many avatars show at most.
- `size`: The width and height of an avatar.
- `names`: The names of the people, in order.

API: [KeycapAvatarGroup](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
