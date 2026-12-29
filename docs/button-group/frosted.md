# Button group in Frosted Glass

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/frosted.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/frosted.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/frosted.md) for one main action and its variants.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Adjust zoom

```dart
import 'package:frosted_ui/frosted_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      FrostedButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          FrostedButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          FrostedButtonGroupItem(
            label: Text('In'),
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: Zoom commands in reading order.
- `semanticLabel`: Names the group for assistive technology.

API: [FrostedButtonGroup](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
