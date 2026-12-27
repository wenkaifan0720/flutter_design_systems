# Avatar in HyperOS

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hyper.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hyper.md) for a picture of anything else.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Switch reviewers

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const HyperApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `initials`: Up to three characters: two initials, or a count such as `+12`.
- `size`: The diameter of the avatar.
- `semanticLabel`: The person's name, for a screen reader.
- `image`: A picture to show instead of the initials.
- `active`: Whether the person is active now. An active avatar has a green dot.
- `style`: The levers for this avatar: `corners: 0` makes it square. `backgroundColor` and `foregroundColor` are the colours of the circle and the letters.

API: [HyperAvatar](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
