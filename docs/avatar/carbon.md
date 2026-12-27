# Avatar in IBM Carbon

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/carbon.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/carbon.md) for a picture of anything else.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Switch reviewers

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: Whose it is.
- `image`: Their picture; null shows their initials.
- `size`: Its side; null: the style's size, else 32.
- `style`: Overrides, over `CarbonThemeData.avatarStyle`: its background (`RawStyle.backgroundColor`), a frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (square unless `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners` give another; the picture is cut to it), `RawStyle.shadows`, the initials' text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the padding round the picture (`RawStyle.padding`) and its size.

API: [CarbonAvatar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
