# Avatar in Cyberdeck

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cyberdeck.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cyberdeck.md) for a picture of anything else.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Switch reviewers

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CyberdeckAvatar(
            initials: name.split(' ').map((w) => w[0]).join(),
            semanticLabel: name,
          ),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `initials`: Short 1–2 letter initials.
- `child`: Optional custom image or icon child.
- `size`: Outer square size.
- `semanticLabel`: Screen-reader label.
- `style`: Overrides, over `CyberdeckThemeData.tagStyle`.

API: [CyberdeckAvatar](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
