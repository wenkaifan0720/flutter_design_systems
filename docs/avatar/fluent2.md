# Avatar in Fluent

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/fluent2.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/fluent2.md) for a picture of anything else.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Switch reviewers

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2Avatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => ana = !ana),
            child: Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: The person's or the group's name, for the initials and for a screen reader.
- `initials`: The letters to show; taken from `name` when null.
- `image`: The picture; when null, or if it can't be loaded, the initials.
- `size`: The width and height.
- `shape`: The shape: a circle for a person, a square for a group or an app.
- `color`: The colour behind the initials.
- `presence`: The person's availability, as a small badge; null shows none.
- `selected`: Whether it has a ring in the brand colour, as for someone who is speaking.
- `onPressed`: Called when pressed; without it the avatar is only a picture.
- `semanticLabel`: The name for a screen reader when it can be pressed; when null, `name` and `presence`.
- `icon`: The icon when there is neither a picture nor a name; a person when null, or several for a square avatar.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Its style, over `Fluent2ThemeData.avatarTheme`.

API: [Fluent2Avatar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Avatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
