# Avatar in Brutalism

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/brutal.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/brutal.md) for a picture of anything else.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Switch reviewers

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: Names the person and supplies the fallback initials where supported.
- `image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `size`: The side.
- `style`: Its style, over BrutalThemeData.avatarStyle.

API: [BrutalAvatar](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
