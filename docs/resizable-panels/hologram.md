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

- `first`: The first area, at the start or at the top.
- `second`: The second area.
- `axis`: Whether they are side by side or one above the other.
- `initialFraction`: The share of the first area at first, when `fraction` is null.
- `minFirst`: The smallest size of the first area.
- `minSecond`: The smallest size of the second area.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `HologramThemeData.splitViewStyle`.

API: [HologramSplitView](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
