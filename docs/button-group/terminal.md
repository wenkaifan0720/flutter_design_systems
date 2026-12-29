# Button group in Terminal

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/terminal.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/terminal.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/terminal.md) for one main action and its variants.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Adjust zoom

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButtonGroup(
        semanticLabel: 'Zoom',
        children: [
          TermButton(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          TermButton(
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
  const TermApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `children`: Zoom commands in reading order.
- `semanticLabel`: Names the group for assistive technology.

API: [TermButtonGroup](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the group. In some design systems the arrow keys then go from button to button, in others Tab does. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button stands at the reading start, on the right in right-to-left text.
