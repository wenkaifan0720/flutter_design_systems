# Avatar: `GlassAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`GlassAvatarGroup`](avatar-group.md) for several people.

## How it is made

`GlassAvatar(…)`

- `ImageProvider<Object>? image`: The photograph.
- `String? initials`: One to three letters, shown where there is no `image`.
- `Color? color`: The colour whose hue the circle of `initials` takes, soft, with its letters darker (lighter in dark); one picked by the letters when null.
- `double size = 40`: How wide it is, in points.
- `Color? presenceColor`: The colour of a dot at its lower end corner, such as green for someone who is here; none when null.
- `VoidCallback? onPressed`: Called after a tap, Enter or Space; it is a picture, not a control, when null.
- `String? semanticLabel`: Who it is, as a screen reader says it; a picture says nothing when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`GlassButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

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
```
