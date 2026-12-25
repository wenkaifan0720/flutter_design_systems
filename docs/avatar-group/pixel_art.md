# Avatar group in Pixel

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/pixel_art.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/pixel_art.md) when people need the names.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Invite a reviewer

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final (i, name) in names.indexed)
                PixelAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  tone: i,
                  semanticLabel: name,
                ),
            ],
          ),
          const PixelGapY(6),
          Text(names.join(', ')),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const PixelApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The people: PixelAvatars.
- `max`: The most tiles shown before the count.
- `size`: A tile's side, in art pixels.
- `overlap`: How far each tile sits over the one before, in art pixels.
- `semanticLabel`: The group's name, for a screen reader.

API: [PixelAvatarGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
