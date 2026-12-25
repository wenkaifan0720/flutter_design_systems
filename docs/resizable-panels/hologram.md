# Resizable panels in Hologram

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/hologram.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hologram.md) for one view at a time.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Resize the panes

The divider is a tab stop: the arrow keys move it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: HologramSplitView(
        semanticLabel: 'Pane divider',
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane.
- `second`: The second pane.
- `axis`: Which way the panes lie.
- `initialFraction`: The first pane's share at first, when it keeps it.
- `minFirst`: The least the first pane is.
- `minSecond`: The least the second pane is.
- `semanticLabel`: What a screen reader calls the divider.
- `style`: Overrides, over `HologramThemeData.splitViewStyle`.

API: [HologramSplitView](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
