# Avatar in Material (Flutter)

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material.md) for a picture of anything else.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Switch reviewers

```dart
import 'package:material_ui/material_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(child: Text(ana ? 'AL' : 'JR')),
        const SizedBox(height: 12),
        Text(ana ? 'Ana Lee' : 'Jo Ray'),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() => ana = !ana),
          child: const Text('Switch reviewer'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: SwitchReviewer())),
  ),
);
```

## Parameters

- `child`: The content, usually initials in a Text.
- `backgroundImage`: A photo that fills the circle.
- `backgroundColor`: The circle's fill.
- `foregroundColor`: The colour of the initials.
- `radius`: The circle's radius.

API: [CircleAvatar](https://pub.dev/documentation/material_ui/latest/material_ui/CircleAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
