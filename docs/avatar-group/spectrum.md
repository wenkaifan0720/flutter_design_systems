# Avatar group in Adobe Spectrum

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/spectrum.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/spectrum.md) when people need the names.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Invite a reviewer

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                SpectrumAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The avatars.
- `max`: How many avatars show before a `+n`. Null shows them all.
- `size`: The diameter of each avatar.
- `semanticLabel`: What a screen reader says for the group, such as "4 people".

API: [SpectrumAvatarGroup](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
