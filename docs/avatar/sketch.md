# Avatar in Sketch

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/sketch.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/sketch.md) for a picture of anything else.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Switch reviewers

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const SketchApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: Whose it is.
- `image`: Their picture; null shows their initials.
- `size`: Its side.

API: [SketchAvatar](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
