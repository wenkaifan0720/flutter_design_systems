# Button group in Streamline

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/streamline.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/streamline.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/streamline.md) for one main action and its variants.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Adjust zoom

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          StreamlineButtonGroupItem(
            icon: const StreamlineIcon(StreamlineIcons.minus),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          StreamlineButtonGroupItem(
            icon: const StreamlineIcon(StreamlineIcons.plus),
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
  const StreamlineApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: The keys, in reading order, set side by side in one bezel.
- `iconsOnly`: Whether the keys show only their icons (each heard by its label).
- `expanded`: Whether it fills the width it is given, the keys sharing it.
- `semanticLabel`: What a screen reader calls the group.

API: [StreamlineButtonGroup](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
