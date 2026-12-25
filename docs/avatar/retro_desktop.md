# Avatar in Retro Desktop

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/retro_desktop.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/retro_desktop.md) for a picture of anything else.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Switch reviewers

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;
  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: RetroDesktopSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopAvatar(ana ? 'AL' : 'JR', name: name),
            const SizedBox(height: 12),
            Text(name),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text('Switch reviewer'),
              onPressed: () => setState(() => ana = !ana),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `initials`: The letters displayed when an image is unavailable.
- `image`: The image to display, with the component's fallback when unavailable.
- `size`: Selects the size of the component.
- `selected`: Whether the part represents the current selection.
- `name`: The name identifying this item.
- `style`: Overrides the component’s themed appearance for this instance.

API: [RetroDesktopAvatar](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
