# Avatar in Material 3 Expressive

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material_expressive.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material_expressive.md) for a picture of anything else.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Switch reviewers

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: Names the person and supplies the fallback initials where supported.
- `image`: Their photo, as Image.image takes it; the initials show while it loads and when it fails.
- `icon`: An icon in place of the initials (an entity, an unknown person).
- `size`: The avatar's size.
- `tone`: Selects the colour treatment for the avatar.
- `shape`: A library shape mask in place of the circle (a hero moment).
- `style`: Stateful visual overrides before the avatar theme.

API: [ExpressiveAvatar](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
