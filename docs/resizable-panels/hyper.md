# Resizable panels in HyperOS

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/hyper.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hyper.md) for one view at a time.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Resize the panes

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: HyperSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane, at the start or at the top.
- `second`: The second pane.
- `axis`: Whether the panes are side by side or one above the other.
- `fraction`: The first pane's share of the space, when your code keeps it.
- `initialFraction`: The first pane's share at the beginning.
- `onChanged`: Called with the first pane's new share as the divider moves.
- `minFirst`: The smallest size of the first pane, in logical pixels.
- `minSecond`: The smallest size of the second pane, in logical pixels.
- `semanticLabel`: The name of the divider, for a screen reader.
- `style`: The levers for the grip: `accent` colours it while you drag.

API: [HyperSplitView](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
