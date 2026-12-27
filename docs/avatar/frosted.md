# Avatar in Frosted Glass

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/frosted.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/frosted.md) for a picture of anything else.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Switch reviewers

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedAvatar(ana ? 'AL' : 'JR', name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => ana = !ana),
            child: Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `initials`: The letters displayed when an image is unavailable.
- `image`: The image to show when available.
- `size`: Sets the avatar’s size.
- `name`: The person identified by this avatar.

API: [FrostedAvatar](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
