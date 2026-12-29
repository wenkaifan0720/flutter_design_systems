# Avatar group in IBM Carbon

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/carbon.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md) when people need the names.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Invite a reviewer

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonAvatarGroup(
            max: 2,
            avatars: [for (final name in names) CarbonAvatar(name: name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `avatars`: The avatars.
- `max`: How many show before the rest are counted.
- `size`: Each one's side; null: the style's size, else 36.
- `style`: Overrides, over `CarbonThemeData.avatarStyle`, for each avatar (one's own style wins) and the count at the end: their fill, line, outline, shadows, text, padding and size, as `CarbonAvatar.style` reads them; the count's padding round its number (`RawStyle.padding`).

API: [CarbonAvatarGroup](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
