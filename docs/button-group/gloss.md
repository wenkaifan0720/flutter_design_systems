# Button group in Gloss

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/gloss.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/gloss.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/gloss.md) for one main action and its variants.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Adjust zoom

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButtonGroup(
        items: [
          GlossButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          GlossButtonGroupItem(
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
  const GlossApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: Zoom commands in reading order.

API: [GlossButtonGroup](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
