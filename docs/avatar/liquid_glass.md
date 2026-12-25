# Avatar in Liquid Glass

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/liquid_glass.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/liquid_glass.md) for a picture of anything else.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Switch reviewers

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});

  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;

  @override
  Widget build(BuildContext context) {
    final (name, initials) = ana ? ('Ana Lee', 'AL') : ('Jo Ray', 'JR');
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassAvatar(initials: initials, size: 48, semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `image`: The photograph.
- `initials`: One to three letters, shown where there is no `image`.
- `color`: The colour whose hue the circle of `initials` takes, soft, with its letters darker (lighter in dark); one picked by the letters when null.
- `size`: How wide it is, in points.
- `presenceColor`: The colour of a dot at its lower end corner, such as green for someone who is here; none when null.
- `onPressed`: Called after a tap, Enter or Space; it is a picture, not a control, when null.
- `semanticLabel`: Who it is, as a screen reader says it; a picture says nothing when null.

API: [GlassAvatar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
