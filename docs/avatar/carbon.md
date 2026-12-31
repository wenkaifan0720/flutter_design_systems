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

- `name`: The person's name, which a screen reader reads.
- `image`: The picture; null shows the initials.
- `size`: Its width and height; null uses the style's size, or 32.
- `style`: Its style, over `CarbonThemeData.avatarStyle`.

API: [CarbonAvatar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
