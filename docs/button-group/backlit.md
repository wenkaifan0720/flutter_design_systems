# Button group in Backlit

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/backlit.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/backlit.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/backlit.md) for one main action and its variants.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Adjust zoom

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          BacklitButtonGroupItem(
            icon: const BacklitIcon(BacklitIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          BacklitButtonGroupItem(
            icon: const BacklitIcon(BacklitIcons.add),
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
  const BacklitApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The buttons, in reading order.
- `iconsOnly`: Whether the buttons show only their icons (each heard by its label).
- `expanded`: Whether it fills the width it is given, the buttons sharing it.
- `semanticLabel`: What a screen reader calls the group.

API: [BacklitButtonGroup](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
