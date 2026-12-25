# Avatar in Terminal

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/terminal.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/terminal.md) for a picture of anything else.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Switch reviewers

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          TermButton(
            label: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const TermApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: The person identified by this avatar.
- `lines`: The height in terminal text lines.

API: [TermAvatar](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
