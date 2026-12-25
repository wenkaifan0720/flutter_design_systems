# Avatar group in Neumorphism

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/neumorphism.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/neumorphism.md) when people need the names.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Invite a reviewer

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAvatarGroup(
            [
              const NeumorphicFace('AL', name: 'Ana Lee'),
              const NeumorphicFace('JR', name: 'Jo Ray'),
              if (invited) const NeumorphicFace('KY', name: 'Kim Yu'),
            ],
            most: 2,
            semanticLabel: 'Reviewers',
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `faces`: The people, in display order.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Whether the control takes focus when it first appears.
- `most`: The maximum number of individual avatars displayed.
- `total`: The complete count when only some portraits have been loaded.
- `size`: The diameter of each avatar in logical pixels.
- `semanticLabel`: The text identifying this item or control.
- `onPressed`: Opens the people behind the group. Null shows the group without a press.
- `style`: Overrides the component’s themed appearance for this instance.

API: [NeumorphicAvatarGroup](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
