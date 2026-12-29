# Button group in Nothing OS

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/nothing.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/nothing.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/nothing.md) for one main action and its variants.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Adjust zoom

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          NothingButtonGroupItem(
            icon: const NothingIcon(NothingIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          NothingButtonGroupItem(
            icon: const NothingIcon(NothingIcons.add),
            label: 'Zoom in',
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
  const NothingApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The buttons, in reading order.
- `iconsOnly`: Whether to show only the icons. A screen reader still reads the labels.
- `expand`: Whether the buttons share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.

API: [NothingButtonGroup](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
