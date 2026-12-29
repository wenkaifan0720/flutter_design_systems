# Button group in Retro Desktop

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/retro_desktop.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/retro_desktop.md) for one main action and its variants.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Adjust zoom

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopButtonGroup(
          semanticLabel: 'Zoom',
          items: [
            RetroDesktopButtonGroupItem(
              label: 'Out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            RetroDesktopButtonGroupItem(
              label: 'In',
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Zoom: $zoom%'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `items`: Zoom commands in reading order.
- `semanticLabel`: Names the group for assistive technology.

API: [RetroDesktopButtonGroup](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
