# Avatar in Minimal

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/minimal.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/minimal.md) for a picture of anything else.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Switch reviewers

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalAvatar(name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: Names the person and supplies the fallback initials where supported.
- `size`: Its diameter.
- `image`: A placeholder picture in place of the initials.
- `photo`: Their photograph, over the initials once it loads.
- `style`: This avatar's style, over components.avatar.

API: [MinimalAvatar](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
