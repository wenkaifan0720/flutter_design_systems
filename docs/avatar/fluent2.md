# Avatar in Fluent 2

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/fluent2.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/fluent2.md) for a picture of anything else.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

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

- `name`: Names the person and supplies the fallback initials where supported.
- `initials`: Sets the letters shown when a photo is unavailable.
- `image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `size`: The side, in pixels (Fluent's 16, 20, 24, 28, 32, 36, 40, 48, 56, 64, 72, 96, 120 or 128).
- `shape`: Chooses the outline of the component.
- `color`: Overrides the component’s colour.
- `presence`: Adds a presence indicator to the avatar.
- `selected`: The brand ring of a person who is active (speaking, sharing).
- `onPressed`: Handles activation when the component is interactive.
- `semanticLabel`: Supplies the accessible name for the avatar or its action.
- `icon`: Supplies the component’s icon.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.
- `style`: Overrides the component’s themed appearance for this instance.

API: [Fluent2Avatar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Avatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
