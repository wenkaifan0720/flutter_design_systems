# Button group in Windows 95

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/windows_95.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/windows_95.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/windows_95.md) for one main action and its variants.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Adjust zoom

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: Win95ButtonGroup(
          children: [
            Win95Button(
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
              child: Text('Out'),
            ),
            Win95Button(
              onPressed: () => setState(() => zoom += 10),
              child: Text('In'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `children`: The buttons, from the start to the end: `Win95Button`s and `Win95IconButton`s.
- `semanticLabel`: What the buttons are for, for a screen reader.

API: [Win95ButtonGroup](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems Tab goes from button to button. In the others the group is one Tab stop, and the arrow keys do. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button is at the reading start, on the right in right-to-left text.
