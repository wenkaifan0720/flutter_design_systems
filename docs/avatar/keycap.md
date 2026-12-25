# Avatar in Keycap

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/keycap.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/keycap.md) for a picture of anything else.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Switch reviewers

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: The person's name: its initials are printed, and a screen reader hears it.
- `size`: Its side.
- `style`: Overrides, over KeycapThemeData.avatarStyle: RawStyle.backgroundColor the tile, RawStyle.foregroundColor the initials.

API: [KeycapAvatar](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
