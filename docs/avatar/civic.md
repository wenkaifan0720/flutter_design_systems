# Avatar in Civic

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/civic.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/civic.md) for a picture of anything else.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Switch reviewers

```dart
import 'package:civic_ui/civic_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  String reviewer = 'Ana Lee';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      CivicAvatar(name: reviewer, size: 48),
      Text(reviewer),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(
          () => reviewer = reviewer == 'Ana Lee' ? 'Jo Ray' : 'Ana Lee',
        ),
        child: const Text('Switch reviewer'),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: The person’s name; their initials show for a picture and a screen reader reads it.
- `image`: Their picture, where there is one.
- `size`: The avatar’s width and height.

API: [CivicAvatar](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
